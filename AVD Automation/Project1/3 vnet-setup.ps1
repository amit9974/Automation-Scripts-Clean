#=============================#
#Step3: Setup Virtual Network
#=============================#

<#VNet, subnet, NSG#>

# Step 1
# --------- VARIABLES ---------
$rgName = "AVD-RG"
$location = "EastUS"
$vnetName = "vnet-avd-prod"
$vnetAddress = "10.10.0.0/16"
$subnetName = "sn-avd-sessionhosts"
$subnetPrefix = "10.10.1.0/24"
$nsgName = "nsg-avd-sessionhosts"


# Step 2
# Validate the Resource group
$rg = Get-AzResourceGroup -Name $rgName -Location $location -ErrorAction SilentlyContinue
if (!$rg) {
    Write-Host "Resource Group not found. Creating..."
    New-AzResourceGroup -Name $rgName -Location $location
}
else {
    Write-Host "Resource Group found. Proceeding..."
}

# Step 3
# -------- CREATE NSG --------
$nsg = New-AzNetworkSecurityGroup `
        -Name $nsgName `
        -ResourceGroupName $rgName `
        -Location $location

Write-Host "NSG created: $nsgName"


# Step 4
# Add AVD Required NSG Rules
# Allow HTTPS
$nsg | Add-AzNetworkSecurityRuleConfig -Name "Allow-HTTPS" `
        -Description "Allow Outbound HTTPS" `
        -Access Allow `
        -Protocol Tcp `
        -Direction Outbound `
        -Priority 100 `
        -SourceAddressPrefix "*" `
        -SourcePortRange "*" `
        -DestinationAddressPrefix "*" `
        -DestinationPortRange 443

# Allow DNS
$nsg | Add-AzNetworkSecurityRuleConfig -Name "Allow-DNS" `
        -Description "Allow DNS" `
        -Access Allow `
        -Protocol Udp `
        -Direction Outbound `
        -Priority 110 `
        -SourceAddressPrefix "*" `
        -SourcePortRange "*" `
        -DestinationAddressPrefix "*" `
        -DestinationPortRange 53

# Allow AVD Service Tag
$nsg | Add-AzNetworkSecurityRuleConfig `
    -Name "Allow-AVD" `
    -Description "AVD outbound" `
    -Access Allow `
    -Protocol Tcp `
    -Direction Outbound `
    -Priority 120 `
    -SourceAddressPrefix "*" `
    -SourcePortRange "*" `
    -DestinationAddressPrefix "WindowsVirtualDesktop" `
    -DestinationPortRange "*"

# Allow Azure AD
$nsg | Add-AzNetworkSecurityRuleConfig `
    -Name "Allow-AAD" `
    -Description "Azure AD outbound" `
    -Access Allow `
    -Protocol Tcp `
    -Direction Outbound `
    -Priority 130 `
    -SourceAddressPrefix "*" `
    -SourcePortRange "*" `
    -DestinationAddressPrefix "AzureActiveDirectory" `
    -DestinationPortRange "*"

# Apply NSG updates
$nsg | Set-AzNetworkSecurityGroup

# Step 5 --- CREATE SUBNET CONFIG (not actual subnet yet) ----
$subnet = New-AzVirtualNetworkSubnetConfig `
            -Name $subnetName `
            -AddressPrefix $subnetPrefix `
            -NetworkSecurityGroup $nsg

Write-Host "Subnet config created."

# -------- CREATE VNET WITH SUBNET INSIDE --------
$vnet = New-AzVirtualNetwork `
        -Name $vnetName `
        -ResourceGroupName $rgName `
        -Location $location `
        -AddressPrefix $vnetAddress `
        -Subnet $subnet

Write-Host "VNet created successfully: $vnet.vnetName"