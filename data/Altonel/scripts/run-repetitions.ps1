$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

$sy = 'anchore/syft:v1.55.0'
$tr = 'aquasec/trivy:0.76.2'
$cd = 'ghcr.io/cyclonedx/cdxgen:13.2.0'

$utf = New-Object System.Text.UTF8Encoding($false)
$sock = @('-v','/var/run/docker.sock:/var/run/docker.sock')
$cache = @('-v','trivy-cache:/root/.cache/trivy')

function Run-Scan($file,[string[]]$a) {
    if (Test-Path $file) {
        $j = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($j.bomFormat -ne 'CycloneDX') {
            throw "Invalid existing SBOM: $file"
        }
        return
    }

    $lines = & docker @a

    if ($LASTEXITCODE -ne 0) {
        throw "Scan failed: $file"
    }

    [IO.File]::WriteAllLines($file,[string[]]$lines,$utf)

    $j = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json

    if ($j.bomFormat -ne 'CycloneDX') {
        throw "Invalid SBOM: $file"
    }
}

foreach ($n in 6..10) {

    $src = Join-Path $root "app$n"
    $original = Join-Path $root "results\app$n"
    $image = "t3c-app${n}:study"

    $mount = @('-v',"${src}:/src:ro")
    $archive = @('-v',"${original}:/images:ro")

    $cdmount = $mount
    $target = '/src'

    if ($n -eq 6) {
        $cdmount = @('-v',"${src}:/app:ro")
        $target = '/app'
    }

    if ($n -eq 7) {
        $target = '/src/app'
    }

    foreach ($r in 1..3) {

        $out = Join-Path $root "repetitions\app$n\run$r"
        New-Item -ItemType Directory -Force $out | Out-Null
        $om = @('-v',"${out}:/output")

        Write-Host "`nApp$n - Run $r"

        Run-Scan "$out\syft-source-cyclonedx.json" (
            @('run','--rm')+$mount+
            @($sy,'dir:/src','-o','cyclonedx-json')
        )

        Run-Scan "$out\syft-image-cyclonedx.json" (
            @('run','--rm')+$sock+
            @($sy,"docker:$image",'-o','cyclonedx-json')
        )

        Run-Scan "$out\trivy-source-cyclonedx.json" (
            @('run','--rm')+$mount+$cache+
            @($tr,'fs','--skip-db-update',
            '--format','cyclonedx','/src')
        )

        Run-Scan "$out\trivy-image-cyclonedx.json" (
            @('run','--rm')+$sock+$cache+
            @($tr,'image','--skip-db-update',
            '--format','cyclonedx',$image)
        )

        if (!(Test-Path "$out\cdxgen-source-cyclonedx.json")) {

            & docker run --rm @cdmount @om $cd `
                -t python --format cyclonedx `
                -o /output/cdxgen-source-cyclonedx.json $target

            if ($LASTEXITCODE -ne 0) {
                throw "cdxgen source failed"
            }
        }

        if (!(Test-Path "$out\cdxgen-image-cyclonedx.json")) {

            & docker run --rm @archive @om $cd `
                -t docker --format cyclonedx `
                -o /output/cdxgen-image-cyclonedx.json `
                "/images/app$n-image.tar"

            if ($LASTEXITCODE -ne 0) {
                throw "cdxgen image failed"
            }
        }

        $files = @(Get-ChildItem "$out\*-cyclonedx.json")

        foreach ($file in $files) {
            $j = Get-Content $file.FullName -Raw -Encoding UTF8 |
                ConvertFrom-Json

            if ($j.bomFormat -ne 'CycloneDX') {
                throw "Invalid SBOM: $file"
            }
        }

        if ($files.Count -ne 6) {
            throw "Missing SBOM files"
        }

        Write-Host "App$n Run $r completed: 6/6" -ForegroundColor Green
    }
}

Write-Host "`nAll repetitions completed"
Write-Host "Total SBOMs: $(@(Get-ChildItem "$root\repetitions" -Recurse -Filter '*-cyclonedx.json').Count)"
