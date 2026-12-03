param(
    [Parameter(Mandatory)][Alias('Profile')][ValidateSet('starter','professional','enterprise')][string] $DeploymentProfile,
    [Parameter(Mandatory)][ValidatePattern('^[0-9]{12}$')][string] $AccountId
)
& "$PSScriptRoot/change.ps1" -Mode destroy -DeploymentProfile $DeploymentProfile -AccountId $AccountId
