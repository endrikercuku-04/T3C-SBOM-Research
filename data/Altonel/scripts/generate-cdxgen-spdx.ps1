$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$cd = 'ghcr.io/cyclonedx/cdxgen:13.2.0'

function Check-Spdx($file) {
    $j = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json

    if (!$j.spdxVersion -and
        !($j.'@graph' | Where-Object {
            $_.type -eq 'SpdxDocument'
        })) {
        throw "Invalid SPDX: $file"
    }
}

foreach ($n in 6..10) {
    $src = Join-Path $root "app$n"
    $out = Join-Path $root "results\app$n"

    $mount = "${src}:/src:ro"
    $target = '/src'

    if ($n -eq 6) {
        $mount = "${src}:/app:ro"
        $target = '/app'
    }

    if ($n -eq 7) {
        $target = '/src/app'
    }

    Write-Host "App$n - SOURCE SPDX"

    $file = Join-Path $out 'cdxgen-source-spdx.json'

    if (!(Test-Path $file)) {
        docker run --rm --pull never `
            -v $mount `
            -v "${out}:/output" `
            $cd -t python --format spdx `
            -o /output/cdxgen-source-spdx.json $target

        if ($LASTEXITCODE -ne 0) {
            throw "App$n source failed"
        }
    }

    Check-Spdx $file

    Write-Host "App$n - IMAGE SPDX"

    $file = Join-Path $out 'cdxgen-image-spdx.json'

    if (!(Test-Path $file)) {
        docker run --rm --pull never `
            -v "${out}:/output" `
            $cd -t docker --format spdx `
            -o /output/cdxgen-image-spdx.json `
            "/output/app$n-image.tar"

        if ($LASTEXITCODE -ne 0) {
            throw "App$n image failed"
        }
    }

    Check-Spdx $file

    Write-Host "App$n completed" -ForegroundColor Green
}
