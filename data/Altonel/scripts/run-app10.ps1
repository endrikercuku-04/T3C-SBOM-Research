param([string]$Root = (Join-Path $env:USERPROFILE 'T3C-Research'), [switch]$NoPause)
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/dheeraj3choudhary/docker-project-flask-blog-sqlite-volumes.git'
$src = Join-Path $Root 'app10'
$out = Join-Path $Root 'results\app10'
$img = 't3c-app10:study'
$utf = New-Object System.Text.UTF8Encoding($false)
if (Test-Path $out) { if (@(Get-ChildItem $out -Force).Count -gt 0) { throw "Results already exist at $out. Rename that folder before a fresh run; existing evidence is not overwritten." } }
New-Item -ItemType Directory -Force $Root,$out | Out-Null
$log = Join-Path $out 'commands.log'
$script:step = 0
$logs = Join-Path $out 'logs'
New-Item -ItemType Directory -Force $logs | Out-Null
$env:BUILDKIT_PROGRESS = 'plain'
$env:NO_COLOR = '1'
function Say-Command([string]$exe,[string[]]$arguments,[string]$file='') {
    $tokens = @($arguments | ForEach-Object { if ($_ -match '[\s$''"`&;|<>]') { "'" + ($_ -replace "'","''") + "'" } else { $_ } })
    $cmd = $exe + ' ' + ($tokens -join ' ')
    if ($file) { $cmd += " > '$out\$file'" }
    Write-Host "`nPS> " -NoNewline
    Write-Host $exe -ForegroundColor Yellow -NoNewline
    foreach ($token in $tokens) {
        $color = if ($token.StartsWith('-')) {'Cyan'} elseif ($token.StartsWith("'")) {'Green'} else {'Gray'}
        Write-Host " $token" -ForegroundColor $color -NoNewline
    }
    if ($file) { Write-Host " > '$out\$file'" -ForegroundColor Green -NoNewline }
    Write-Host ''
    [IO.File]::AppendAllText($log, ((Get-Date -Format o) + '  ' + $cmd + [Environment]::NewLine),$utf)
}
function Native([string]$exe,[string[]]$arguments,[string]$file='') {
    Say-Command $exe $arguments $file
    $script:step++
    $stem = Join-Path $logs ('{0:D3}-{1}' -f $script:step,$exe)
    $ErrorActionPreference = 'Continue'
    $lines = @(& $exe @arguments 2> "$stem.stderr.log")
    $code = $LASTEXITCODE
    $dest = if ($file) { Join-Path $out $file } else { "$stem.stdout.log" }
    [IO.File]::WriteAllLines($dest,[string[]]$lines,$utf)
    if ($code -ne 0) {
        Get-Content "$stem.stderr.log" -Tail 30
        $lines | Select-Object -Last 30 | Write-Output
        throw "$exe failed (exit $code). Logs: $stem"
    }
    if (!$file -and $arguments[0] -notin @('build','pull','clone','save') -and !($arguments -match 'ghcr.io/cyclonedx/cdxgen:')) { $lines | Write-Output }
}
function D([string[]]$a) { Native 'docker' $a }
function Save-D([string]$file,[string[]]$a) { Native 'docker' $a $file }
function Shot([string]$name) {
    if (!$NoPause) { Read-Host "Screenshot: $name (Enter)" | Out-Null }
}
function Norm([string]$n) { ($n.ToLowerInvariant() -replace '[-_.]+','-') }
function Metric([string]$file,[string]$scope,[string[]]$truth,[string[]]$found) {
    $tp = @($truth | Where-Object { $_ -cin $found }).Count
    $fp = @($found | Where-Object { $_ -cnotin $truth }).Count
    $fn = $truth.Count - $tp
    $p = if ($tp+$fp) { [math]::Round(100*$tp/($tp+$fp),2) } else { 'NA' }
    $rec = [math]::Round(100*$tp/$truth.Count,2)
    $f1 = [math]::Round(100*(2*$tp)/(2*$tp+$fp+$fn),2)
    [pscustomobject]@{SBOM=$file;Scope=$scope;TP=$tp;FP_scope=$fp;FN=$fn;Precision=$p;Recall=$rec;F1=$f1}
}
function Python-Truth([string]$file) {
    @(Get-Content (Join-Path $out $file) | ForEach-Object { if ($_ -match '^(.+?)==(.+)$') { "$(Norm $Matches[1])@$($Matches[2])" } else { throw "Unexpected pip freeze record: $_" } } | Sort-Object -Unique)
}
function Components($j,[string]$kind) {
    @($j.components | Where-Object { $_ -and $_.purl -like "pkg:$kind/*" -and $_.name -and $_.version } | ForEach-Object { if ($kind -eq 'pypi') { "$(Norm $_.name)@$($_.version)" } else { "$($_.name)@$($_.version)" } } | Sort-Object -Unique)
}
function Vulns([string]$path) { $j = Get-Content $path -Raw | ConvertFrom-Json; @($j.Results | ForEach-Object { $_.Vulnerabilities } | Where-Object { $_ -and $_.VulnerabilityID }) }
$container = 't3c-app10-web'
$started = $false
$transcript = $false
try {
    Start-Transcript -Path (Join-Path $out 'session.log') | Out-Null; $transcript = $true
    D @('version')
    if (!(Test-Path $src)) { Native 'git' @('-c','core.autocrlf=false','clone',$repo,$src) }
    Set-Location $src
    Native 'git' @('remote','get-url','origin') 'repository.txt'
    if ((Get-Content (Join-Path $out 'repository.txt') -Raw).Trim().TrimEnd('/') -notin @($repo,($repo -replace '\.git$',''))) { throw 'app10 origin does not match selected repository' }
    Native 'git' @('status','--porcelain') 'source-status.txt'
    if ((Get-Content (Join-Path $out 'source-status.txt') -Raw)) { throw 'Source has local changes; use a clean clone.' }
    Native 'git' @('rev-parse','HEAD') 'commit.txt'
    Get-Content (Join-Path $out 'commit.txt')
    Write-Host 'PS> Get-Content requirements.txt' -ForegroundColor Yellow
    Get-Content requirements.txt
    # Upstream installs requirements at container startup. Bake them into a study image
    # so source/image comparisons use the actual installed packages. No source changes.
    $study = @'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt
COPY app.py .
COPY templates ./templates
RUN mkdir -p /data
EXPOSE 5000
CMD ["python", "-c", "from app import app, init_db; init_db(); app.run(host='0.0.0.0', port=5000, debug=False)"]
'@
    [IO.File]::WriteAllText((Join-Path $out 'Dockerfile.study'),$study,$utf)
    Write-Host 'PS> Get-Content Dockerfile.study' -ForegroundColor Yellow
    Get-Content (Join-Path $out 'Dockerfile.study')
    D @('pull','python:3.11-slim')
    Save-D 'base-image-inspect.json' @('image','inspect','python:3.11-slim')
    D @('build','--progress=plain','-f',(Join-Path $out 'Dockerfile.study'),'-t',$img,'.')
    D @('run','-d','--name',$container,'-p','127.0.0.1:8010:5000','-v','t3c-app10-data:/data',$img)
    $started = $true
    $ready = $false
    Write-Host 'PS> Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8010/' -ForegroundColor Yellow
    for ($i=0; $i -lt 30; $i++) { try { $resp = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8010/' -TimeoutSec 10; if ($resp.StatusCode -eq 200) { $ready=$true; break } } catch { Start-Sleep -Seconds 2 } }
    if (!$ready) { D @('logs','--tail','80',$container); throw 'HTTP smoke test failed' }
    [IO.File]::WriteAllText((Join-Path $out 'http-smoke-test.html'),[string]$resp.Content,$utf)
    Write-Output "HTTP $($resp.StatusCode)"
    Save-D 'database-smoke-test.txt' @('exec',$container,'python','-c',"import sqlite3; c=sqlite3.connect('file:/data/blog.db?mode=ro',uri=True); print(c.execute('SELECT COUNT(*) FROM posts').fetchone())")
    Get-Content (Join-Path $out 'database-smoke-test.txt')
    D @('ps','--filter',"name=$container")
    Start-Process 'http://127.0.0.1:8010/'
    Shot 'App10_01_Deployment.png'

    $exec = @('exec',$container)
    Save-D 'ground-truth-python.txt' ($exec+@('python','-m','pip','freeze'))
    Save-D 'ground-truth-python-all.txt' ($exec+@('python','-m','pip','freeze','--all'))
    Save-D 'ground-truth-os.tsv' ($exec+@('dpkg-query','-W','-f=${Package}\t${Version}\t${db:Status-Status}\n'))
    Save-D 'os-release.txt' ($exec+@('cat','/etc/os-release'))
    Save-D 'image-inspect.json' @('image','inspect',$img)
    $py = @(Python-Truth 'ground-truth-python.txt'); $pyAll = @(Python-Truth 'ground-truth-python-all.txt')
    $os = @(Get-Content (Join-Path $out 'ground-truth-os.tsv') | ForEach-Object { $parts = $_ -split "`t",3; if ($parts.Count -ne 3) { throw "Malformed dpkg record: $_" }; if ($parts[2] -eq 'installed') { "$($parts[0])@$($parts[1])" } } | Sort-Object -Unique)
    if (!$py.Count -or !$os.Count) { throw 'Ground truth empty' }
    [IO.File]::WriteAllLines((Join-Path $out 'ground-truth-os.txt'),[string[]]$os,$utf)
    Write-Host "PS> Get-Content '$out\ground-truth-python.txt'" -ForegroundColor Yellow
    Get-Content (Join-Path $out 'ground-truth-python.txt')
    [pscustomobject]@{Python=$py.Count;PythonAll=$pyAll.Count;Debian=$os.Count} | Format-Table -AutoSize
    Shot 'App10_02_GroundTruth.png'

    $sy='anchore/syft:v1.55.0'; $tr='aquasec/trivy:0.76.2'; $cd='ghcr.io/cyclonedx/cdxgen:13.2.0'
    $sock=@('-v','/var/run/docker.sock:/var/run/docker.sock'); $mount=@('-v',"${src}:/src:ro"); $om=@('-v',"${out}:/output"); $cache=@('-v','trivy-cache:/root/.cache/trivy')
    foreach ($fmt in @('cyclonedx','spdx')) {
        Save-D "syft-source-$fmt.json" (@('run','--rm')+$mount+@($sy,'dir:/src','-o',"$fmt-json"))
        Save-D "syft-image-$fmt.json" (@('run','--rm')+$sock+@($sy,"docker:$img",'-o',"$fmt-json"))
        $tf=if($fmt -eq 'spdx'){'spdx-json'}else{'cyclonedx'}
        Save-D "trivy-source-$fmt.json" (@('run','--rm')+$mount+$cache+@($tr,'fs','--format',$tf,'/src'))
        Save-D "trivy-image-$fmt.json" (@('run','--rm')+$sock+$cache+@($tr,'image','--format',$tf,$img))
    }
    D (@('run','--rm')+$mount+$om+@($cd,'-t','python','-o','/output/cdxgen-source-cyclonedx.json','/src'))
    D @('save','-o',(Join-Path $out 'app10-image.tar'),$img)
    D (@('run','--rm')+$om+@($cd,'-t','docker','-o','/output/cdxgen-image-cyclonedx.json','/output/app10-image.tar'))
    $files = @(Get-ChildItem $out -Filter '*-cyclonedx.json' | Sort-Object Name)
    if ($files.Count -ne 6) { throw 'Expected 6 CycloneDX SBOMs' }
    foreach($file in $files) { $j=Get-Content $file.FullName -Raw | ConvertFrom-Json; if($j.bomFormat -ne 'CycloneDX'){throw "Invalid SBOM $($file.Name)"}; Write-Host "$($file.Name): $(@($j.components | Where-Object {$_}).Count) components" }
    $spdx = @(Get-ChildItem $out -Filter '*-spdx.json')
    if ($spdx.Count -ne 4) { throw 'Expected 4 SPDX files' }
    foreach ($file in $spdx) { $j=Get-Content $file.FullName -Raw | ConvertFrom-Json; if (!$j.spdxVersion) {throw "Invalid SPDX $($file.Name)"} }
    Get-ChildItem $out -Filter '*-cyclonedx.json' | Select-Object Name,Length | Format-Table -AutoSize
    $spdx | Select-Object Name,Length | Format-Table -AutoSize
    Shot 'App10_03_SBOM.png'

    $metrics = @(); $extras = @(); $expanded = @()
    foreach ($file in $files) {
        $j = Get-Content $file.FullName -Raw | ConvertFrom-Json
        $p = @(Components $j 'pypi')
        $metrics += Metric $file.Name 'Python' $py $p
        foreach ($x in @($p | Where-Object {$_ -cnotin $py})) { $label=if($x -cin $pyAll){'Verified packaging tool outside primary scope'}else{'Unverified scope extra'}; $extras += [pscustomobject]@{SBOM=$file.Name;Scope='Python';Component=$x;Status=$label} }
        foreach ($x in @($py | Where-Object {$_ -cnotin $p})) { $extras += [pscustomobject]@{SBOM=$file.Name;Scope='Python';Component=$x;Status='Missing exact match'} }
        if ($file.Name -like '*-image-*') {
            $a = @(Components $j 'deb')
            $metrics += Metric $file.Name 'Debian' $os $a
            $expanded += Metric $file.Name 'Python-all' $pyAll $p
            foreach ($x in @($a | Where-Object {$_ -cnotin $os})) { $extras += [pscustomobject]@{SBOM=$file.Name;Scope='Debian';Component=$x;Status='Unverified scope extra'} }
            foreach ($x in @($os | Where-Object {$_ -cnotin $a})) { $extras += [pscustomobject]@{SBOM=$file.Name;Scope='Debian';Component=$x;Status='Missing exact match'} }
        }
    }
    $metrics | Export-Csv (Join-Path $out 'accuracy-metrics.csv') -NoTypeInformation
    $expanded | Export-Csv (Join-Path $out 'accuracy-python-all.csv') -NoTypeInformation
    $extras | Export-Csv (Join-Path $out 'component-differences.csv') -NoTypeInformation
    Write-Host "PS> Import-Csv '$out\accuracy-metrics.csv' | Format-Table -AutoSize" -ForegroundColor Yellow
    Import-Csv (Join-Path $out 'accuracy-metrics.csv') | Format-Table -AutoSize
    Shot 'App10_04_Accuracy.png'

    Save-D 'trivy-direct-vulnerabilities.json' (@('run','--rm')+$sock+$cache+@($tr,'image','--scanners','vuln','--severity','HIGH,CRITICAL','--format','json',$img))
    foreach ($file in $files) { Save-D ($file.BaseName+'-vulnerabilities.json') (@('run','--rm')+$om+$cache+@($tr,'sbom','--skip-db-update','--severity','HIGH,CRITICAL','--format','json',('/output/'+$file.Name))) }
    $base=@(Vulns (Join-Path $out 'trivy-direct-vulnerabilities.json') | ForEach-Object {$_.VulnerabilityID} | Sort-Object -Unique)
    $vm = foreach($file in Get-ChildItem $out -Filter '*-vulnerabilities.json' | Sort-Object Name) {
        $v=@(Vulns $file.FullName); $ids=@($v|ForEach-Object {$_.VulnerabilityID}|Sort-Object -Unique); $match=@($base | Where-Object {$_ -cin $ids}).Count
        [pscustomobject]@{Scan=$file.Name;Findings=$v.Count;High=@($v|Where-Object Severity -eq 'HIGH').Count;Critical=@($v|Where-Object Severity -eq 'CRITICAL').Count;UniqueIDs=$ids.Count;Matched=$match;Recall=if($base.Count){[math]::Round(100*$match/$base.Count,2)}else{'NA'}}
    }
    $vm | Export-Csv (Join-Path $out 'vulnerability-metrics.csv') -NoTypeInformation
    Write-Host "PS> Import-Csv '$out\vulnerability-metrics.csv' | Format-Table -AutoSize" -ForegroundColor Yellow
    Import-Csv (Join-Path $out 'vulnerability-metrics.csv') | Format-Table -AutoSize
    Shot 'App10_05_Vulnerabilities.png'
} finally {
    if ($started) { try { D @('stop',$container) } catch { Write-Warning "Could not stop app10: $_" } }
    if ($transcript) { Stop-Transcript | Out-Null }
}
