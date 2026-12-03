param(
    [Parameter(Mandatory)][ValidateSet('deploy','destroy')][string] $Mode,
    [Parameter(Mandatory)][ValidateSet('starter','professional','enterprise')][string] $DeploymentProfile,
    [Parameter(Mandatory)][ValidatePattern('^[0-9]{12}$')][string] $AccountId
)
$ErrorActionPreference = 'Stop'
Get-Command terraform, aws, python | Out-Null
Set-Location (Join-Path (Split-Path $PSScriptRoot -Parent) 'terraform/environments')
function Invoke-Terraform([string[]] $Arguments) {
    & terraform @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Terraform failed ($LASTEXITCODE): $($Arguments[0])" }
}
$backend = "$DeploymentProfile/backend.hcl"
$tfvars = "$DeploymentProfile/foundation.tfvars"
$env:TF_DATA_DIR = Join-Path (Get-Location) ".terraform-$DeploymentProfile"
if (!(Test-Path -LiteralPath $backend -PathType Leaf) -or !(Test-Path -LiteralPath $tfvars -PathType Leaf)) {
    throw "Create $backend and $tfvars from the supplied examples."
}
$key = Get-Content -LiteralPath $backend | Where-Object { $_ -match '^\s*key\s*=' }
if ($key -notmatch "^\s*key\s*=\s*`"foundation/$DeploymentProfile/terraform.tfstate`"\s*$") {
    throw "Backend key must match the selected profile."
}
$identity = aws sts get-caller-identity --output json --no-cli-pager
if ($LASTEXITCODE -ne 0) { throw 'AWS identity verification failed.' }
$identity = $identity | ConvertFrom-Json
if ($identity.Account -ne $AccountId) { throw 'AWS account does not match the requested account.' }
Write-Information "[$(Get-Date -Format o)] $Mode $DeploymentProfile as $($identity.Arn)" -InformationAction Continue
$directory = New-Item -ItemType Directory -Path (Join-Path (Get-Location) ".terraform-$DeploymentProfile-plan-$([guid]::NewGuid())")
$plan = Join-Path $directory.FullName 'change.tfplan'
try {
    Invoke-Terraform @('init','-reconfigure','-input=false','-lockfile=readonly',"-backend-config=$backend")
    Invoke-Terraform @('validate')
    $arguments = @('plan','-input=false','-lock-timeout=5m',"-var-file=$tfvars","-out=$plan")
    if ($Mode -eq 'destroy') { $arguments += '-destroy' }
    Invoke-Terraform $arguments
    terraform show -json $plan | python "$PSScriptRoot/check_plan.py" $DeploymentProfile $AccountId $Mode
    if ($LASTEXITCODE -ne 0) { throw 'Plan safety checks failed.' }
    $confirmation = "$($Mode.ToUpperInvariant()) $DeploymentProfile $AccountId"
    if ((Read-Host "Review the plan above. Type $confirmation") -cne $confirmation) { throw 'Change declined.' }
    Invoke-Terraform @('apply','-input=false','-lock-timeout=5m',$plan)
} finally {
    if (Test-Path -LiteralPath $plan) { Remove-Item -LiteralPath $plan }
    Remove-Item -LiteralPath $directory.FullName
}
