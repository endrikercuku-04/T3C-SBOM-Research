$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Set-Location (Join-Path $root 'app7')
$out = Join-Path $root 'results\app7'
New-Item -ItemType Directory -Force $out | Out-Null
$src = (Get-Location).Path
$utf = New-Object System.Text.UTF8Encoding($false)
function Save-Docker($name, [string[]]$a) {
  Write-Host "Running $name"
  $lines = & docker @a
  if ($LASTEXITCODE -ne 0) { throw "Docker failed: $name" }
  [IO.File]::WriteAllLines((Join-Path $out $name), [string[]]$lines, $utf)
}
function D([string[]]$a) { & docker @a; if ($LASTEXITCODE -ne 0) { throw "Docker failed: $a" } }
function Shot($name) { Read-Host "SCREENSHOT REQUIRED: $name -- press Enter afterwards" | Out-Null }
@'
services:
  web:
    image: t3c-app7:study
    ports: !override
      - "127.0.0.1:8007:8000"
    volumes: !reset []
    command: python manage.py runserver 0.0.0.0:8000
'@ | Set-Content -Encoding ASCII docker-compose.override.yml
$c = @('compose','-p','t3c-app7')
D ($c + @('up','-d','--no-build'))
$ready=$false
for($i=0;$i -lt 30;$i++){ & docker @c exec -T db pg_isready -U hello_django -d hello_django_dev; if($LASTEXITCODE -eq 0){$ready=$true;break}; Start-Sleep 2 }
if(!$ready){throw 'Database not ready'}
D ($c + @('exec','-T','web','python','manage.py','migrate'))
Save-Docker 'tests.txt' ($c + @('exec','-T','web','python','manage.py','test'))
D ($c + @('ps'))
$r=Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8007/; Write-Host "HTTP $($r.StatusCode)"
Start-Process 'http://127.0.0.1:8007/'
Shot 'App7_01_Deployment.png'
Save-Docker 'ground-truth-python.txt' ($c + @('exec','-T','web','python','-m','pip','freeze'))
Save-Docker 'ground-truth-python-all.txt' ($c + @('exec','-T','web','python','-m','pip','freeze','--all'))
Save-Docker 'ground-truth-os.txt' ($c + @('exec','-T','web','apk','info','-v'))
Save-Docker 'os-release.txt' ($c + @('exec','-T','web','cat','/etc/os-release'))
Save-Docker 'image-inspect.json' @('image','inspect','t3c-app7:study')
Write-Host "Python: $(@(Get-Content "$out\ground-truth-python.txt").Count); Alpine: $(@(Get-Content "$out\ground-truth-os.txt").Count)"
Shot 'App7_02_GroundTruth.png'
$sock=@('-v','/var/run/docker.sock:/var/run/docker.sock'); $mount=@('-v',"${src}:/src:ro"); $om=@('-v',"${out}:/output"); $cache=@('-v','trivy-cache:/root/.cache/trivy')
$sy='anchore/syft:v1.55.0'; $tr='aquasec/trivy:0.76.2'; $cd='ghcr.io/cyclonedx/cdxgen:13.2.0'
foreach($fmt in @('cyclonedx','spdx')){
 Save-Docker "syft-source-$fmt.json" (@('run','--rm')+$mount+@($sy,'dir:/src','-o',"$fmt-json"))
 Save-Docker "syft-image-$fmt.json" (@('run','--rm')+$sock+@($sy,'docker:t3c-app7:study','-o',"$fmt-json"))
 $tf=if($fmt -eq 'spdx'){'spdx-json'}else{'cyclonedx'}
 Save-Docker "trivy-source-$fmt.json" (@('run','--rm')+$mount+$cache+@($tr,'fs','--format',$tf,'/src'))
 Save-Docker "trivy-image-$fmt.json" (@('run','--rm')+$sock+$cache+@($tr,'image','--format',$tf,'t3c-app7:study'))
}
D (@('run','--rm')+$mount+$om+@($cd,'-t','python','-o','/output/cdxgen-source-cyclonedx.json','/src/app'))
D @('save','-o',"$out\app7-image.tar",'t3c-app7:study')
D (@('run','--rm')+$om+@($cd,'-t','docker','-o','/output/cdxgen-image-cyclonedx.json','/output/app7-image.tar'))
Get-ChildItem $out\*-cyclonedx.json | ForEach-Object { $j=Get-Content $_.FullName -Raw | ConvertFrom-Json; if(!$j.bomFormat){throw "Invalid SBOM: $_"}; Write-Host "$($_.Name): $(@($j.components).Count) components" }
Shot 'App7_03_SBOM.png'
function Norm($n){ return ($n.ToLowerInvariant() -replace '[-_.]+','-') }
$py=@(Get-Content "$out\ground-truth-python.txt" | ForEach-Object {if($_ -match '^(.+?)==(.+)$'){ "$(Norm $Matches[1])@$($Matches[2])" } } | Sort-Object -Unique)
$os=@(Get-Content "$out\ground-truth-os.txt" | ForEach-Object {if($_ -match '^(.+?)-([0-9][^-]*.*-r[0-9]+)$'){ "$($Matches[1])@$($Matches[2])" } } | Sort-Object -Unique)
if(!$py.Count -or !$os.Count){throw 'Ground truth parsing failed'}
function Metric($file,$scope,$truth,$found){$tp=@($truth|Where-Object{$_ -cin $found}).Count;$fp=@($found|Where-Object{$_ -cnotin $truth}).Count;$fn=$truth.Count-$tp;$p=if($tp+$fp){$tp/($tp+$fp)}else{0};$r=$tp/$truth.Count;$f=if($p+$r){2*$p*$r/($p+$r)}else{0};[pscustomobject]@{SBOM=$file;Scope=$scope;TP=$tp;FP_scope=$fp;FN=$fn;Precision=[math]::Round(100*$p,2);Recall=[math]::Round(100*$r,2);F1=[math]::Round(100*$f,2)}}
$metrics=foreach($file in Get-ChildItem $out\*-cyclonedx.json){$j=Get-Content $file.FullName -Raw|ConvertFrom-Json; $p=@($j.components|Where-Object{$_.purl -like 'pkg:pypi/*'}|ForEach-Object{"$(Norm $_.name)@$($_.version)"}|Sort-Object -Unique); Metric $file.Name 'Python' $py $p; if($file.Name -like '*-image-*'){$a=@($j.components|Where-Object{$_.purl -like 'pkg:apk/*'}|ForEach-Object{"$($_.name)@$($_.version)"}|Sort-Object -Unique); Metric $file.Name 'Alpine' $os $a}}
$metrics|Export-Csv "$out\accuracy-metrics.csv" -NoTypeInformation; $metrics|Format-Table -AutoSize
Shot 'App7_04_Accuracy.png'
Save-Docker 'trivy-direct-vulnerabilities.json' (@('run','--rm')+$sock+$cache+@($tr,'image','--scanners','vuln','--severity','HIGH,CRITICAL','--format','json','t3c-app7:study'))
foreach($file in Get-ChildItem $out\*-cyclonedx.json){Save-Docker ($file.BaseName+'-vulnerabilities.json') (@('run','--rm')+$om+$cache+@($tr,'sbom','--skip-db-update','--severity','HIGH,CRITICAL','--format','json',('/output/'+$file.Name)))}
function Vulns($path){$j=Get-Content $path -Raw|ConvertFrom-Json; @($j.Results|ForEach-Object{$_.Vulnerabilities}|Where-Object{$_ -and $_.VulnerabilityID})}
$base=@(Vulns "$out\trivy-direct-vulnerabilities.json"|ForEach-Object{$_.VulnerabilityID}|Sort-Object -Unique)
$vm=foreach($file in Get-ChildItem $out\*-vulnerabilities.json){$v=@(Vulns $file.FullName);$ids=@($v|ForEach-Object{$_.VulnerabilityID}|Sort-Object -Unique);$match=@($base|Where-Object{$_ -cin $ids}).Count;[pscustomobject]@{Scan=$file.Name;Findings=$v.Count;High=@($v|Where-Object Severity -eq 'HIGH').Count;Critical=@($v|Where-Object Severity -eq 'CRITICAL').Count;UniqueIDs=$ids.Count;Matched=$match;Recall=if($base.Count){[math]::Round(100*$match/$base.Count,2)}else{'NA'}}}
$vm|Export-Csv "$out\vulnerability-metrics.csv" -NoTypeInformation; $vm|Format-Table -AutoSize
Shot 'App7_05_Vulnerabilities.png'
D ($c + @('stop'))
Write-Host "Finished. Results: $out. Scope extras require manual verification."
