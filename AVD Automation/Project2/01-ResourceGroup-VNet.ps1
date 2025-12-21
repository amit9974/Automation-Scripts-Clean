
param (
    [string]$rgName        = "AVD-RG",
    [string]$location      = "Central India",
    [string]$vnetName      = "AVD-VNET",
    [string]$vnetAddress   = "10.10.0.0/16",
    [string]$subnetDC      = "DomainSubnet",
    [string]$subnetDCAddr  = "10.10.1.0/24",
    [string]$subnetAVD     = "AVDSubnet",
    [string]$subnetAVDAddr = "10.10.2.0/24",
    [string]$environment   = "Prod",
    [string]$project       = "AVD"
)

Write-Host "Creating Resource Group..."
$rg = Get-AzResourceGroup -Name $rgName -ErrorAction SilentlyContinue
if (-not $rg) {
    $rg = New-AzResourceGroup -Name $rgName -Location $location -Tag @{Environment=$environment; Project=$project}
}

Write-Host "Creating VNet and Subnets..."
$vnet = Get-AzVirtualNetwork -Name $vnetName -ResourceGroupName $rgName -ErrorAction SilentlyContinue
if (-not $vnet) {
    $vnet = New-AzVirtualNetwork -Name $vnetName -ResourceGroupName $rgName -Location $location -AddressPrefix $vnetAddress -Tag @{Environment=$environment; Project=$project}
    Add-AzVirtualNetworkSubnetConfig -Name $subnetDC -AddressPrefix $subnetDCAddr -VirtualNetwork $vnet
    Add-AzVirtualNetworkSubnetConfig -Name $subnetAVD -AddressPrefix $subnetAVDAddr -VirtualNetwork $vnet
    $vnet | Set-AzVirtualNetwork
}

# Create NSGs for DC & AVD Subnet
$nsgDC  = New-AzNetworkSecurityGroup -ResourceGroupName $rgName -Location $location -Name "$subnetDC-NSG" -Tag @{Environment=$environment; Project=$project}
$nsgAVD = New-AzNetworkSecurityGroup -ResourceGroupName $rgName -Location $location -Name "$subnetAVD-NSG" -Tag @{Environment=$environment; Project=$project}

# Example: Allow RDP & AD ports for DC
$rules = @(
    New-AzNetworkSecurityRuleConfig -Name "Allow-RDP" -Protocol "Tcp" -Direction "Inbound" -Priority 100 -SourceAddressPrefix "*" -SourcePortRange "*" -DestinationPortRange 3389 -Access Allow,
    New-AzNetworkSecurityRuleConfig -Name "Allow-AD" -Protocol "Tcp" -Direction "Inbound" -Priority 110 -SourceAddressPrefix "*" -SourcePortRange "*" -DestinationPortRange "389,636,3268,3269" -Access Allow
)
$nsgDC.SecurityRules += $rules
$nsgDC | Set-AzNetworkSecurityGroup

# Associate NSGs with subnets
Set-AzVirtualNetworkSubnetConfig -VirtualNetwork $vnet -Name $subnetDC -AddressPrefix $subnetDCAddr -NetworkSecurityGroup $nsgDC
Set-AzVirtualNetworkSubnetConfig -VirtualNetwork $vnet -Name $subnetAVD -AddressPrefix $subnetAVDAddr -NetworkSecurityGroup $nsgAVD
$vnet | Set-AzVirtualNetwork

Write-Host "✅ Resource Group, VNet, Subnets & NSGs created."
