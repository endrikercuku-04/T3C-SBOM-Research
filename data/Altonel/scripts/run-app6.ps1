$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$src = Join-Path $root 'app6'
$original = Join-Path $root 'results\app6'
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$out = Join-Path $root "replication\app6-$stamp"

New-Item -ItemType Directory -Force $out | Out-Null

$sy = 'anchore/syft:v1.55.0'
$tr = 'aquasec/trivy:0.76.2'
$cd = 'ghcr.io/cyclonedx/cdxgen:13.2.0'
$image = 't3c-app6:study'

$mount = @('-v',"${src}:/src:ro")
$om = @('-v',"${out}:/output")
$sock = @('-v','/var/run/docker.sock:/var/run/docker.sock')
$cache = @('-v','trivy-cache:/root/.cache/trivy')
$utf = New-Object System.Text.UTF8Encoding($false)

function D([string[]]$a) {
    & docker @a
    if ($LASTEXITCODE -ne 0) {
        throw "Docker failed: $a"
    }
}

function Save-Docker($name,[string[]]$a) {
    Write-Host "Generating $name"
    $lines = & docker @a
    if ($LASTEXITCODE -ne 0) {
        throw "Failed: $name"
    }
    [IO.File]::WriteAllLines(
        (Join-Path $out $name),
        [string[]]$lines,
        $utf
    )
}

# Verify source and image

$commit = git -C $src rev-parse HEAD

if ($commit -ne '273f676331c0583852e214c2bf0c846ff72eb523') {
    throw 'Unexpected Git commit'
}

$commit | Set-Content "$out\commit.txt"

if (!(Select-String -Path "$src\requirements.txt" -Pattern '^email-validator==2.2.0$')) {
    throw 'Required dependency patch missing'
}

Save-Docker 'image-inspect.json' @('image','inspect',$image)

$inspect = Get-Content "$out\image-inspect.json" -Raw | ConvertFrom-Json

if ($inspect.Id -ne 'sha256:b88011c4239675b0db52bdbc6f7ebe3151287fa1f3937ae43ba41c0664e01af4') {
    throw 'Unexpected Docker image'
}

Copy-Item "$original\dependency-fix.patch" $out

# Runtime ground truth

Save-Docker 'ground-truth-python.txt' @(
    'run','--rm','--network','none',
    '--entrypoint','/opt/venv/bin/python',
    $image,'-m','pip','freeze'
)

Save-Docker 'ground-truth-python-all.txt' @(
    'run','--rm','--network','none',
    '--entrypoint','/opt/venv/bin/python',
    $image,'-m','pip','freeze','--all'
)

Save-Docker 'ground-truth-os.txt' @(
    'run','--rm','--network','none',
    '--entrypoint','dpkg-query',
    $image,'-W'
)

Save-Docker 'os-release.txt' @(
    'run','--rm','--network','none',
    '--entrypoint','cat',
    $image,'/etc/os-release'
)

# Syft and Trivy SBOMs

foreach ($fmt in @('cyclonedx','spdx')) {

    Save-Docker "syft-source-$fmt.json" (
        @('run','--rm')+$mount+
        @($sy,'dir:/src','-o',"$fmt-json")
    )

    Save-Docker "syft-image-$fmt.json" (
        @('run','--rm')+$sock+
        @($sy,"docker:$image",'-o',"$fmt-json")
    )

    $tf = if ($fmt -eq 'spdx') {
        'spdx-json'
    } else {
        'cyclonedx'
    }

    Save-Docker "trivy-source-$fmt.json" (
        @('run','--rm')+$mount+$cache+
        @($tr,'fs','--format',$tf,'/src')
    )

    Save-Docker "trivy-image-$fmt.json" (
        @('run','--rm')+$sock+$cache+
        @($tr,'image','--format',$tf,$image)
    )
}

# cdxgen SBOMs

D @('save','-o',"$out\app6-image.tar",$image)

foreach ($fmt in @('cyclonedx','spdx')) {

    D (@('run','--rm','-v',"${src}:/app:ro")+
        $om+@($cd,'-t','python',
        '--format',$fmt,
        '-o',"/output/cdxgen-source-$fmt.json",
        '/app'))

    D (@('run','--rm')+$om+
        @($cd,'-t','docker',
        '--format',$fmt,
        '-o',"/output/cdxgen-image-$fmt.json",
        '/output/app6-image.tar'))
}

# Direct vulnerability scan

Save-Docker 'trivy-direct-vulnerabilities.json' (
    @('run','--rm')+$sock+$cache+
    @($tr,'image','--scanners','vuln',
    '--severity','HIGH,CRITICAL',
    '--format','json',$image)
)

# SBOM-based vulnerability scans

foreach ($file in Get-ChildItem "$out\*-cyclonedx.json") {

    Save-Docker ($file.BaseName+'-vulnerabilities.json') (
        @('run','--rm')+$om+$cache+
        @($tr,'sbom','--skip-db-update',
        '--severity','HIGH,CRITICAL',
        '--format','json',
        ('/output/'+$file.Name))
    )
}

# Verify generated JSON files

foreach ($file in Get-ChildItem "$out\*.json") {
    Get-Content $file.FullName -Raw -Encoding UTF8 |
        ConvertFrom-Json | Out-Null
}

Write-Host "CycloneDX: $(@(Get-ChildItem "$out\*-cyclonedx.json").Count)"
Write-Host "SPDX: $(@(Get-ChildItem "$out\*-spdx.json").Count)"
Write-Host "Completed: $out"
