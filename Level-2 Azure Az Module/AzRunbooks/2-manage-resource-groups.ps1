
<#-------------------Static Script for the create new Resource Group----------------------- #>
<#----------------------------------------------------------------------------------------- #>

<#To run this below command need to have Automation Account#>
# $az_login = Get-AzAutomationRunbook -ResourceGroupName "<YourResourceGroupName>" `
#     -AutomationAccountName "<YourAutomationAccountName>" `
#     -Name '1-login-to-azure'


<#-------------------Get All Resource Group Name----------------------- #>
$all_rg_group = Get-AzResourceGroup -Name 'NetworkWatcherRG' -Location 'eastus'
$all_rg_group


<#-------------------Get All Information----------------------- #>
Get-AzContext


<#-------------------Create a static resource group----------------------- #>
$rg = 'AzAutomation'
$location = "EastUS"


<#-------------------Create New Resource Group----------------------- #>
$resource_group = New-AzResourceGroup -Name $rg -Location $location
Write-Output "New Resource Group: '$($resource_group.ResourceGroupName)' has been created!"


<#-------------------Delete Resource Group with Confirmation----------------------- #>
$confirm = Read-Host "Are you sure you want to delete resource group '$($all_rg_group.ResourceGroupName)'? (Y/N)"
if ($confirm -eq "Y") {
    Remove-AzResourceGroup -Name $all_rg_group.ResourceGroupName -Force
    Write-Output "Resource group '$($all_rg_group.ResourceGroupName)' has been deleted."
} else {
    Write-Output "Deletion cancelled."
}

<#-------------------Dynamic Script for the create new Resource Group----------------------- #>
$rgName = Read-Host "Enter the name of the Resource Group"
$location = Read-Host "Enter the Azure region (e.g., EastUS, WestEurope)"

if ($rgName -and $location) {
    # Create the Resource Group
    $new_rg = New-AzResourceGroup -Name $rgName -Location $location
    Write-Output "✅ Resource Group '$($new_rg.ResourceGroupName)' created successfully."
# # Output confirmation
# Write-Output "✅ Resource Group '$($new_rg.ResourceGroupName)' created successfully in '$($new_rg.Location)'"
} else {
    Write-Output "❌ Failed to create Resource Group."
}


$all_rg = Get-AzResourceGroup
foreach ($rgs in $all_rg) {
    $rgName = $rgs.ResourceGroupName
    Write-Output "Deleting resource group: $rgName"
    Remove-AzResourceGroup -Name $rgName -Force
}
