param (
    [string]$rgName        = "AVD-RG",
    [string]$hostPoolName  = "AVD-HostPool"
)

Connect-AzAccount
Get-AzContext
$extGroup = Get-AzADGroup -DisplayName "AVD-External"
if ($extGroup -eq $null) { throw "AVD-External group not found!" }

Write-Host "Resource Group:" -rgName "AVD-TEST_RG"

Import-Module Az.DesktopVirtualization

$appgroup = Get-AzWvdApplicationGroup -HostPoolName $hostPoolName -ResourceGroupName $rgName | Where-Object {$_.ApplicationGroupType -eq "Desktop"}

$extGroup = Get-AzADGroup -DisplayName "AVD-External"
$intGroup = Get-AzADGroup -DisplayName "AVD-Internal"

New-AzRoleAssignment -ObjectId $extGroup.Id -RoleDefinitionName "Desktop Virtualization User" -Scope $appgroup.Id
New-AzRoleAssignment -ObjectId $intGroup.Id -RoleDefinitionName "Desktop Virtualization User" -Scope $appgroup.Id

Write-Host "✅ RBAC assignments completed."
