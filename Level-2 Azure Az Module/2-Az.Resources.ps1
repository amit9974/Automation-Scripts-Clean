<#-------------------Static Script for the create new Resource Group----------------------- #>
<#----------------------------------------------------------------------------------------- #>

<#To run this below command need to have Automation Account#>
# $az_login = Get-AzAutomationRunbook -ResourceGroupName "<YourResourceGroupName>" `
#     -AutomationAccountName "<YourAutomationAccountName>" `
#     -Name '1-login-to-azure'


<#-------------------Get All Resource Group Name----------------------- #>
$all_rg_group = Get-AzResourceGroup | Select-Object ResourceGroupName, Location
if ($all_rg_group) {
    $all_rg_group.ResourceGroupName
}
else {
    Write-Host "No Resource Group Found"
}

<#-------------------Get All Information----------------------- #>
Get-AzContext


<#-------------------Create a static resource group----------------------- #>
$rg = 'AVD-RG'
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

<# Deleting the resource group#>
$all_rg = Get-AzResourceGroup
foreach ($rgs in $all_rg) {
    $rgName = $rgs.ResourceGroupName
    Write-Output "Deleting resource group: $rgName"
    Remove-AzResourceGroup -Name $rgName -Force
}


# ✅ Top 10 Real-Time Use Cases of Az.Resources Module

#1️⃣ Create a Resource Group (Most Common in AVD)
#Real Use Case: Before creating an AVD Host Pool, Storage Account, or VNet, you must create a Resource Group.
New-AzResourceGroup -Name "RG-AVD-Prod" -Location "EastUS"

#2️⃣ Get All Resource Groups
#Real Use Case: AVD Engineer checks if infra is deployed in correct resource groups.
Get-AzResourceGroup

#3️⃣ Delete a Resource Group
#Real Use Case: Used in lab cleanup, dev refresh, or deleting old AVD test environments.
Remove-AzResourceGroup -Name "RG-AVD-Test" -Force

#4️⃣ List All Azure Resources in a Subscription
#Real Use Case: For audits, cost optimization, and validating AVD environment.
Get-AzResource


#5️⃣ Filter Resources by Resource Type
#Real Use Case: Quickly find all AVD session hosts, NICs, or disks.
#Example: Find all NICs
Get-AzResource -ResourceType "Microsoft.Network/networkInterfaces"

#Example: Find all AVD Hostpools
Get-AzResource -ResourceType "Microsoft.DesktopVirtualization/hostPools"

#6️⃣ Move Resource to Another Resource Group
#Real Use Case: Company decided to move AVD session hosts to a new RG without recreating them.
Move-AzResource -DestinationResourceGroupName "RG-AVD-New" -ResourceId "/subscriptions/xxxx/resourceGroups/RG-Old/providers/Microsoft.Compute/virtualMachines/AVD-VM01"

#7️⃣ Tagging Resources
#Real Use Case: AVD cost reporting requires tags on session hosts, file shares, host pools, and storage.

# Add tag:
Set-AzResource -ResourceId $id -Tag @{Environment="Production"} -Force

# Get tags:
(Get-AzResource -Name "AVD-VM01").Tags


#8️⃣ Update or Modify Any Azure Resource (Universal Automation)
#Real Use Case: Update the SKU of a Public IP, change settings of a Workspace, or modify host pool metadata.
# Example: Update resource properties:
Set-AzResource -ResourceId $id -Properties @{FriendlyName="Prod-Hostpool"} -Force


#9️⃣ Export Resource Template (ARM)
#Real Use Case: You need to take backup of AVD Host Pool, create infra template, or clone environments.
Export-AzResourceGroup -ResourceGroupName "RG-AVD-Prod" -Path "C:\Templates\AVD.json"


#🔟 Deploy ARM/Bicep Templates
#Real Use Case: AVD deployment is automated using Bicep/ARM templates.
New-AzResourceGroupDeployment `
  -Name "AVDDeployment" `
  -ResourceGroupName "RG-AVD-Prod" `
  -TemplateFile "avd.bicep"


#⭐ BONUS: Additional Real-Time Use Cases
#1️⃣ Check resource locks (prevent accidental deletion)
Get-AzResourceLock

#2️⃣ Create a Lock
New-AzResourceLock -LockName "Protect-AVD" -LockLevel CanNotDelete -ResourceGroupName "RG-AVD-Prod"


#3️⃣ Validate if a resource exists before deployment
Get-AzResource -Name "AVD-HostPool-01" -ErrorAction SilentlyContinue


#4️⃣ Get Resource Providers
#Ensures AVD provider is registered:
Get-AzResourceProvider -ProviderNamespace Microsoft.DesktopVirtualization

#Register if needed:
Register-AzResourceProvider -ProviderNamespace Microsoft.DesktopVirtualization

