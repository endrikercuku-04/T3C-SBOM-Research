param([string]$Root = (Join-Path $env:USERPROFILE 'T3C-Research'), [switch]$NoPause)
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/caarmen/fastapi-postgres-docker-example.git'
$src = Join-Path $Root 'app8'
$out = Join-Path $Root 'results\app8'
$img = 't3c-app8:study'
$utf = New-Object System.Text.UTF8Encoding($false)
if (Test-Path $out) { if (@(Get-ChildItem $out -Force).Count -gt 0) { throw "Results already exist at $out. Rename that folder before a fresh run; existing evidence is not overwritten." } }
New-Item -ItemType Directory -Force $Root,$out | Out-Null
$log = Join-Path $out 'commands.log'
$script:stage = New-Object 'System.Collections.Generic.List[string]'
function Say-Command([string]$exe,[string[]]$arguments) {
    $cmd = $exe + ' ' + (($arguments | ForEach-Object { if ($_ -match '[\s$''"`&;|<>]') { "'" + ($_ -replace "'","''") + "'" } else { $_ } }) -join ' ')
    Write-Host "`nPS> $cmd" -ForegroundColor Yellow
    [IO.File]::AppendAllText($log, ((Get-Date -Format o) + '  ' + $cmd + [Environment]::NewLine),$utf)
    $script:stage.Add($cmd)
}
function Native([string]$exe,[string[]]$arguments,[string]$file='') {
    Say-Command $exe $arguments
    $ErrorActionPreference = 'Continue'
    if ($file) {
        $lines = @(& $exe @arguments)
        $code = $LASTEXITCODE
        [IO.File]::WriteAllLines((Join-Path $out $file),[string[]]$lines,$utf)
        Write-Host "Saved: $file (exit $code)"
    } else { & $exe @arguments; $code = $LASTEXITCODE }
    if ($code -ne 0) { throw "$exe failed (exit $code). See $log" }
}
function D([string[]]$a) { Native 'docker' $a }
function Save-D([string]$file,[string[]]$a) { Native 'docker' $a $file }
function Section([string]$title) { $script:stage.Clear(); Write-Host "`n========== $title ==========" -ForegroundColor Cyan }
function Shot([string]$name) {
    Write-Host "`nSCREENSHOT: $name" -ForegroundColor Green
    if (!$NoPause) { Read-Host 'Take screenshot now, then press Enter' | Out-Null }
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
$compose = @('compose','-p','t3c-app8','-f',(Join-Path $out 'compose.study.yml'))
$started = $false
$transcript = $false
try {
    Start-Transcript -Path (Join-Path $out 'session.log') | Out-Null; $transcript = $true
    Section '1. SOURCE AND DEPLOYMENT'
    D @('version')
    D @('compose','version')
    if (!(Test-Path $src)) { Native 'git' @('-c','core.autocrlf=false','clone',$repo,$src) }
    Set-Location $src
    Native 'git' @('remote','get-url','origin') 'repository.txt'
    if ((Get-Content (Join-Path $out 'repository.txt') -Raw).Trim().TrimEnd('/') -notin @($repo,($repo -replace '\.git$',''))) { throw 'app8 origin does not match selected repository' }
    Native 'git' @('status','--porcelain') 'source-status.txt'
    if ((Get-Content (Join-Path $out 'source-status.txt') -Raw)) { throw 'Source has local changes; use a clean clone.' }
    Native 'git' @('rev-parse','HEAD') 'commit.txt'
    Write-Host "Commit: $(Get-Content (Join-Path $out 'commit.txt'))"
    Write-Host 'PS> Get-Content requirements.txt' -ForegroundColor Yellow
    Get-Content requirements.txt
    D @('build','-t',$img,'.')
    # The upstream image copies app files into /app; PYTHONPATH=/ allows app.main
    # to resolve there without the upstream host source bind mount. DB is private.
    @'
services:
  db:
    image: postgres:15.2
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: app8_lab_only
      POSTGRES_DB: app
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres -d app"]
      interval: 3s
      timeout: 3s
      retries: 30
    volumes:
      - app8data:/var/lib/postgresql/data
  server:
    image: t3c-app8:study
    environment:
      PYTHONPATH: /
      POSTGRES_SERVER: db
      POSTGRES_PORT: "5432"
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: app8_lab_only
      POSTGRES_DB: app
    command: ["python", "-m", "uvicorn", "app.main:server", "--host", "0.0.0.0", "--port", "8000"]
    ports:
      - "127.0.0.1:8008:8000"
    depends_on:
      db:
        condition: service_healthy
volumes:
  app8data:
'@ | Set-Content -Encoding ASCII (Join-Path $out 'compose.study.yml')
    $started = $true
    D ($compose + @('up','-d','--no-build'))
    $ready = $false
    Write-Host 'PS> Invoke-WebRequest -UseBasicParsing -Uri http://127.0.0.1:8008/ -TimeoutSec 10' -ForegroundColor Yellow
    for ($i=0; $i -lt 30; $i++) { try { $resp = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8008/' -TimeoutSec 10; if ($resp.StatusCode -eq 200) { $ready=$true; break } } catch { Start-Sleep -Seconds 2 } }
    if (!$ready) { D ($compose+@('logs','--tail','80','server','db')); throw 'HTTP smoke test failed' }
    [IO.File]::WriteAllText((Join-Path $out 'http-smoke-test.json'),[string]$resp.Content,$utf)
    Write-Host "HTTP $($resp.StatusCode) - root endpoint response: $($resp.Content)"
    Save-D 'database-smoke-test.txt' ($compose+@('exec','-T','db','psql','-U','postgres','-d','app','-c','SELECT COUNT(*) FROM greetings;'))
    Get-Content (Join-Path $out 'database-smoke-test.txt')
    D ($compose+@('ps'))
    Start-Process 'http://127.0.0.1:8008/docs'
    Shot 'App8_01_Deployment.png (terminal, and Swagger if useful)'

    Section '2. GROUND TRUTH'
    $exec = $compose+@('exec','-T','server')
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
    Write-Host "Python: $($py.Count); Python including packaging tools: $($pyAll.Count); Debian: $($os.Count)"
    Shot 'App8_02_GroundTruth.png'

    Section '3. SBOM GENERATION'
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
    D @('save','-o',(Join-Path $out 'app8-image.tar'),$img)
    D (@('run','--rm')+$om+@($cd,'-t','docker','-o','/output/cdxgen-image-cyclonedx.json','/output/app8-image.tar'))
    $files = @(Get-ChildItem $out -Filter '*-cyclonedx.json' | Sort-Object Name)
    if ($files.Count -ne 6) { throw 'Expected 6 CycloneDX SBOMs' }
    foreach($file in $files) { $j=Get-Content $file.FullName -Raw | ConvertFrom-Json; if($j.bomFormat -ne 'CycloneDX'){throw "Invalid SBOM $($file.Name)"}; Write-Host "$($file.Name): $(@($j.components | Where-Object {$_}).Count) components" }
    $spdx = @(Get-ChildItem $out -Filter '*-spdx.json')
    if ($spdx.Count -ne 4) { throw 'Expected 4 SPDX files' }
    foreach ($file in $spdx) { $j=Get-Content $file.FullName -Raw | ConvertFrom-Json; if (!$j.spdxVersion) {throw "Invalid SPDX $($file.Name)"} }
    Write-Host "`nExecuted SBOM commands (recap):" -ForegroundColor Cyan
    $script:stage | ForEach-Object { Write-Host $_ -ForegroundColor Yellow }
    Get-ChildItem $out -Filter '*-cyclonedx.json' | Select-Object Name,Length | Format-Table -AutoSize
    Write-Host "SPDX files: $($spdx.Count)"
    Shot 'App8_03_SBOM.png'

    Section '4. ACCURACY'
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
    Write-Host 'FP_scope = outside verified scope; NA = precision undefined (no predictions).'
    Shot 'App8_04_Accuracy.png'

    Section '5. VULNERABILITY SCANS'
    Save-D 'trivy-direct-vulnerabilities.json' (@('run','--rm')+$sock+$cache+@($tr,'image','--scanners','vuln','--severity','HIGH,CRITICAL','--format','json',$img))
    foreach ($file in $files) { Save-D ($file.BaseName+'-vulnerabilities.json') (@('run','--rm')+$om+$cache+@($tr,'sbom','--skip-db-update','--severity','HIGH,CRITICAL','--format','json',('/output/'+$file.Name))) }
    $base=@(Vulns (Join-Path $out 'trivy-direct-vulnerabilities.json') | ForEach-Object {$_.VulnerabilityID} | Sort-Object -Unique)
    $vm = foreach($file in Get-ChildItem $out -Filter '*-vulnerabilities.json' | Sort-Object Name) {
        $v=@(Vulns $file.FullName); $ids=@($v|ForEach-Object {$_.VulnerabilityID}|Sort-Object -Unique); $match=@($base | Where-Object {$_ -cin $ids}).Count
        [pscustomobject]@{Scan=$file.Name;Findings=$v.Count;High=@($v|Where-Object Severity -eq 'HIGH').Count;Critical=@($v|Where-Object Severity -eq 'CRITICAL').Count;UniqueIDs=$ids.Count;Matched=$match;Recall=if($base.Count){[math]::Round(100*$match/$base.Count,2)}else{'NA'}}
    }
    $vm | Export-Csv (Join-Path $out 'vulnerability-metrics.csv') -NoTypeInformation
    Write-Host "`nExecuted vulnerability commands (recap):" -ForegroundColor Cyan
    $script:stage | ForEach-Object { Write-Host $_ -ForegroundColor Yellow }
    Import-Csv (Join-Path $out 'vulnerability-metrics.csv') | Format-Table -AutoSize
    Shot 'App8_05_Vulnerabilities.png'
    Write-Host "`nExperiment finished. Results: $out" -ForegroundColor Green
} finally {
    if ($started) { try { D ($compose+@('stop')) } catch { Write-Warning "Could not stop app8: $_" } }
    if ($transcript) { Stop-Transcript | Out-Null }
}
