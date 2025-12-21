# ----------------------------------------------------------
# POWERED AZURE AUTOMATION SCRIPT 
# Creates:
# Resource Group
# VNet + Subnet
# NSG
# Public IP
# NIC
# Windows Server 2019 VM
# ----------------------------------------------------------

# -------------------------------
# SERVICE PRINCIPAL LOGIN
# -------------------------------
$envFile = ".env"

if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match "^\s*$" -or $_ -match "^\s*#") { return }
        $key, $value = $_ -split "=", 2
        Set-Item -Path "env:$key" -Value $value
    }
}

$ClientId     = $env:AZURE_CLIENT_ID
$tenant_id     = $env:AZURE_TENANT_ID
$ClientSecret = $env:AZURE_CLIENT_SECRET
$subscription_id = "4632f4ee-298b-4e34-a8a6-98ba37108929"

$securePassword = ConvertTo-SecureString $clientSecret -AsPlainText -Force
$cred = New-Object System.Management.Automation.PSCredential ($clientId, $securePassword)

Write-Output "Logging in to Azure..."
Connect-AzAccount -ServicePrincipal -Credential $cred -Tenant $tenant_id -Subscription $subscription_id
Write-Output "✅ Logged in successfully!"

# -------------------------------
# VARIABLES
# -------------------------------
$rgName      = "AzAutomationRG"
$location    = "eastus"
$vNetName    = "AzAutomation-vNet"
$subnetName  = "AzAutomation-Subnet"
$addressPrefix = "192.168.0.0/16"
$subnetPrefix  = "192.168.0.0/25"

$publicIPName = "PublicIP-Automation"
$nsgName      = "NSG-Automation"
$nicName      = "NIC-Automation"
$vmName       = "VM1-AzAuto"
$vmSize       = "Standard_B2s"
$adminUser    = "azureadmin"



# -------------------------------
# CREATE RESOURCE GROUP
# -------------------------------
Write-Output "Creating Resource Group..."
$newRG = New-AzResourceGroup -Name $rgName -Location $location -ErrorAction SilentlyContinue
if ($newRG){
    Write-Output "✅ Resource Group '$($rgName)' already exists!"
}
else {
    "Resource Group Created Succesfully.."
}

# -------------------------------
# CREATE VNET + SUBNET
# -------------------------------
Write-Output "Creating Virtual Network..."

$vnet = New-AzVirtualNetwork `
    -Name $vNetName `
    -ResourceGroupName $rgName `
    -Location $location `
    -AddressPrefix $addressPrefix

Add-AzVirtualNetworkSubnetConfig `
    -Name $subnetName `
    -VirtualNetwork $vnet `
    -AddressPrefix $subnetPrefix

$vnet | Set-AzVirtualNetwork

# Re-fetch VNet (required)
$vnet = Get-AzVirtualNetwork -Name $vNetName -ResourceGroupName $rgName

Write-Output "✅ VNet + Subnet created."

# -------------------------------
# CREATE PUBLIC IP
# -------------------------------
Write-Output "Creating Public IP..."

$publicIP = New-AzPublicIpAddress `
    -Name $publicIPName `
    -ResourceGroupName $rgName `
    -Location $location `
    -AllocationMethod Static `
    -Sku Standard

Write-Output "✅ Public IP created."

# -------------------------------
# CREATE NSG
# -------------------------------
Write-Output "Creating NSG..."

$nsgRuleRDP = New-AzNetworkSecurityRuleConfig -Name "AllowRDP" `
    -Protocol Tcp -Direction Inbound -Priority 1000 `
    -SourceAddressPrefix "*" -SourcePortRange "*" `
    -DestinationAddressPrefix "*" -DestinationPortRange 3389 `
    -Access Allow

$nsg = New-AzNetworkSecurityGroup `
    -ResourceGroupName $rgName `
    -Location $location `
    -Name $nsgName `
    -SecurityRules $nsgRuleRDP

Write-Output "✅ NSG created."

# -------------------------------
# CREATE NIC
# -------------------------------
Write-Output "Creating Network Interface..."

$nic = New-AzNetworkInterface `
    -Name $nicName `
    -ResourceGroupName $rgName `
    -Location $location `
    -SubnetId $vnet.Subnets[0].Id `
    -PublicIpAddressId $publicIP.Id `
    -NetworkSecurityGroupId $nsg.Id

Write-Output "✅ NIC created."

# -------------------------------
# CREATE VM CONFIGURATION
# -------------------------------
Write-Output "Preparing VM configuration..."
$adminPass = Read-Host "Enter a VM password" -AsSecureString

$vmConfig = New-AzVMConfig -VMName $vmName -VMSize $vmSize

$vmConfig = Set-AzVMOperatingSystem `
    -VM $vmConfig `
    -Windows `
    -ComputerName $vmName `
    -Credential (New-Object System.Management.Automation.PSCredential ($adminUser, $adminPass)) `
    -ProvisionVMAgent `
    -EnableAutoUpdate

$vmConfig = Set-AzVMSourceImage `
    -VM $vmConfig `
    -PublisherName "MicrosoftWindowsServer" `
    -Offer "WindowsServer" `
    -Skus "2019-Datacenter" `
    -Version "latest"

$vmConfig = Add-AzVMNetworkInterface -VM $vmConfig -Id $nic.Id

Write-Output "✅ VM configuration ready."

# -------------------------------
# DEPLOY VM
# -------------------------------
Write-Output "Creating Virtual Machine..."

try {
    New-AzVM `
    -ResourceGroupName $rgName `
    -Location $location `
    -VM $vmConfig

    Write-Output "🎉✅ VM deployment completed successfully!"
}
catch {
    Write-Host "Failed to create the Virtual Machine '$($_)' "
}



