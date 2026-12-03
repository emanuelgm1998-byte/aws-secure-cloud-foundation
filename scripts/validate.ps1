$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$env:AWS_EC2_METADATA_DISABLED = 'true'
$env:CHECKPOINT_DISABLE = '1'
function Invoke-Check([string[]] $Arguments) {
    & terraform @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Terraform failed ($LASTEXITCODE): $($Arguments -join ' ')" }
}
Invoke-Check @('fmt','-check','-recursive','terraform')
foreach ($root in @('bootstrap','environments')) {
    Invoke-Check @("-chdir=terraform/$root",'init','-backend=false','-input=false','-lockfile=readonly')
    Invoke-Check @("-chdir=terraform/$root",'validate','-no-color')
    Invoke-Check @("-chdir=terraform/$root",'test','-no-color')
}
python scripts/check_repo.py
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
