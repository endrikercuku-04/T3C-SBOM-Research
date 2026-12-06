
$ErrorActionPreference = "Stop"

$root = "$HOME\T3C-Repeated-Experiments"
$app = "$root\App5"
$source = "$app\Source-Clean"

$image = "sha256:" + (docker image inspect sbom-demo-5-app:latest --format '{{.Id}}').Replace("sha256:", "")
$trivy = docker image inspect aquasec/trivy:0.76.2 --format '{{.Id}}'
$cdxgen = docker image inspect ghcr.io/cyclonedx/cdxgen:latest --format '{{.Id}}'

$metrics = @(Import-Csv "$app\execution-metrics.csv")

function Invoke-Scan {
    param($Tool, $Scope, $Run, $Output, [scriptblock]$Command)



    $existing = $script:metrics | Where-Object {
        $_.Run -eq $Run -and
        $_.Tool -eq $Tool -and
        $_.Scope -eq $Scope
    }

    if ($existing -and (Test-Path $Output)) {
        Write-Host "Already completed: $Tool $Scope Run $Run" -ForegroundColor Green
        return
    }

    Write-Host "Run $Run - $Tool - $Scope" -ForegroundColor Cyan

    $timer = [System.Diagnostics.Stopwatch]::StartNew()

    & $Command

    if ($LASTEXITCODE -ne 0) {
        throw "Scan failed: $Tool $Scope Run $Run"
    }

    $timer.Stop()

    if (!(Test-Path $Output)) {
        throw "Missing output: $Output"
    }

    $json = Get-Content $Output -Raw | ConvertFrom-Json

    if ($json.bomFormat -ne "CycloneDX") {
        throw "Invalid CycloneDX output: $Output"
    }

    $script:metrics += [PSCustomObject]@{
        Application = "App5"
        Run = $Run
        Tool = $Tool
        Scope = $Scope
        Components = @($json.components | Where-Object { $_ -ne $null }).Count
        Seconds = [math]::Round($timer.Elapsed.TotalSeconds, 2)
        File = $Output
    }

    $script:metrics | Export-Csv "$app\execution-metrics.csv" -NoTypeInformation

    Write-Host "Completed successfully" -ForegroundColor Green
}

foreach ($run in 1..3) {

    $out = "$app\Run-$run"

    Invoke-Scan "Syft" "Source" $run "$out\syft-source-cdx.json" {
        syft "dir:$source" -o "cyclonedx-json=$out\syft-source-cdx.json"
    }

    Invoke-Scan "Syft" "Image" $run "$out\syft-image-cdx.json" {
        syft "docker:$image" -o "cyclonedx-json=$out\syft-image-cdx.json"
    }

    Invoke-Scan "Trivy" "Source" $run "$out\trivy-source-cdx.json" {
        docker run --rm --pull never --network none `
            -v "${source}:/src:ro" `
            -v "${out}:/out" `
            -v sbom-maven-cache:/root/.m2:ro $trivy fs --offline-scan --timeout 30m --format cyclonedx `
            --output /out/trivy-source-cdx.json /src
    }

    Invoke-Scan "Trivy" "Image" $run "$out\trivy-image-cdx.json" {
        docker run --rm --pull never `
            -v "${app}:/input:ro" `
            -v "${out}:/out" `
            $trivy image --timeout 15m --input /input/app5-image.tar `
            --format cyclonedx `
            --output /out/trivy-image-cdx.json
    }

    Invoke-Scan "cdxgen" "Source" $run "$out\cdxgen-source-cdx.json" {
        docker run --rm --pull never `
            -v "${source}:/app:ro" `
            -v "${out}:/out" `
            $cdxgen -t java -o /out/cdxgen-source-cdx.json /app
    }

    Invoke-Scan "cdxgen" "Image" $run "$out\cdxgen-image-cdx.json" {
        docker run --rm --pull never `
            -v "${app}:/input:ro" `
            -v "${out}:/out" `
            $cdxgen -t docker -o /out/cdxgen-image-cdx.json /input/app5-image.tar
    }
}

Write-Host "App5 repeated SBOM experiments completed!" -ForegroundColor Green






