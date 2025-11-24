# ============================
# Role-Based VM Provisioning Script
# ============================


# ============================
# Input Parameters
# ============================
param (
    [Parameter(Mandatory)]
    [string]$userObjectId,

    [Parameter(Mandatory)]
    [ValidateSet("Specialist", "Senior Specialist", "Technical Specialist")]
    [string]$userRole,

    [Parameter(Mandatory)]
    [string]$vmName,

    [Parameter(Mandatory)]
    [string]$resourceGroupName,

    [Parameter(Mandatory)]
    [string]$location
)


if (-not (Get-AzResourceGroup -Name $resourceGroupName -ErrorAction SilentlyContinue)) {
    throw "❌ Resource group '$resourceGroupName' does not exist."
}

try {
    $neWRG = Read-Host "Enter New Resource Group Name"
    $neWRGLocation = Read-Host "Enter New Resource Group Location"
    
    if ([string]::IsNullOrWhiteSpace($neWRG) -or [string]::IsNullOrWhiteSpace($neWRGLocation)) {
        throw "❌ Resource Group name or location cannot be empty."
    }

    $RGNew = New-AzResourceGroup -Name  $neWRG -Location $neWRGLocation -ErrorAction Stop
    Write-Host "The Resource Group: '$($RGNew.ResourceGroupName)' created succesfully..."
}

catch {
    Write-Error "Error while creating new RG"
}

if (-not (Get-AzVirtualNetwork -Name "MyVNet" -ResourceGroupName $resourceGroupName -ErrorAction SilentlyContinue)) {
    throw "❌ Virtual network 'MyVNet' does not exist in resource group '$resourceGroupName'."
}

# ============================
# Authenticate with Azure
# ============================
# Local testing credentials (use secure storage in production)
$ClientId     = $env:AZURE_CLIENT_ID
$tenant_id     = $env:AZURE_TENANT_ID
$ClientSecret = $env:AZURE_CLIENT_SECRET
$subscription_id = "4632f4ee-298b-4e34-a8a6-98ba37108929"

$secureClientSecret = ConvertTo-SecureString $clientSecret -AsPlainText -Force
$spCred = New-Object System.Management.Automation.PSCredential ($clientId, $secureClientSecret)

Connect-AzAccount -ServicePrincipal `
    -Credential $spCred `
    -Tenant $tenant_id `
    -Subscription $subscription_id


# New-AzResourceGroup -Name "AzResourceGroupPS" -Location "East US"

$subnetConfig = New-AzVirtualNetworkSubnetConfig -Name "default" -AddressPrefix "10.0.0.0/24"
New-AzVirtualNetwork -Name "MyVNet" `
    -ResourceGroupName "AzResourceGroupPS" `
    -Location "East US" `
    -AddressPrefix "10.0.0.0/16" `
    -Subnet $subnetConfig

$vnet = Get-AzVirtualNetwork -Name "MyVNet" -ResourceGroupName $resourceGroupName
if ($vnet -and $vnet.Subnets.Count -gt 0) {
    $subnetId = $vnet.Subnets[0].Id
} else {
    throw "❌ Subnet not found in VNet 'MyVNet'. Ensure the VNet and subnet exist."
}


# ============================
# VM Configuration
# ============================
$vmAdminPassword = ConvertTo-SecureString 'h*j1K16b418' -AsPlainText -Force
$vmCred = New-Object System.Management.Automation.PSCredential ("vmadminuser", $vmAdminPassword)

$vmConfig = New-AzVMConfig -VMName $vmName -VMSize "Standard_B2s"
$vmConfig = Set-AzVMOperatingSystem -VM $vmConfig -Windows -ComputerName $vmName `
    -Credential $vmCred -ProvisionVMAgent -EnableAutoUpdate
$vmConfig = Set-AzVMSourceImage -VM $vmConfig -PublisherName "MicrosoftWindowsServer" `
    -Offer "WindowsServer" -Skus "2022-Datacenter" -Version "latest"

# Create NIC and attach to VM
$subnetId = (Get-AzVirtualNetwork -Name "MyVNet" -ResourceGroupName $resourceGroupName).Subnets[0].Id

$nic = New-AzNetworkInterface -Name "$vmName-nic" `
    -ResourceGroupName $resourceGroupName `
    -Location $location `
    -SubnetId $subnetId

$vmConfig = Add-AzVMNetworkInterface -VM $vmConfig -Id $nic.Id


# ============================
# Create the VM
# ============================
New-AzVM -ResourceGroupName $resourceGroupName -Location $location -VM $vmConfig

# ============================
# RBAC Role Assignment
# ============================
switch ($userRole) {
    "Specialist" {
        $roleName = "Reader"
    }
    "Senior Specialist" {
        $roleName = "Reader"
        # Optional: Add Contributor role at resource group level
        New-AzRoleAssignment -ObjectId $userObjectId -RoleDefinitionName "Contributor" `
            -Scope "/subscriptions/$subscription_id/resourceGroups/$resourceGroupName" -Force
    }
    "Technical Specialist" {
        $roleName = "Contributor"
    }
}

# Assign primary role to VM scope
$scope = "/subscriptions/$subscription_id/resourceGroups/$resourceGroupName/providers/Microsoft.Compute/virtualMachines/$vmName"
New-AzRoleAssignment -ObjectId $userObjectId -RoleDefinitionName $roleName -Scope $scope

Write-Output "✅ VM '$vmName' provisioned and '$roleName' role assigned to user ID '$userObjectId'."

