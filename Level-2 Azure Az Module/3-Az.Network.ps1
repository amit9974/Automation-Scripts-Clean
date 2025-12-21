<#VNet, subnet, NSG#>

# Step 1
# --------- VARIABLES ---------
$rgName = "AVG_RG"
$location = "EastUS"

$vnetName = "vnet-avd-prod"
$vnetAddress = "10.10.0.0/16"

$subnetName = "sn-avd-sessionhosts"
$subnetPrefix = "10.10.1.0/24"

$nsgName = "nsg-avd-sessionhosts"


# Step 2
# Validate the Resource group
$rg = Get-AzResourceGroup -Name $rgName -ErrorAction SilentlyContinue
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
# Write-Host "Creating New Subnet & vNet..."
# try {
#     $nsbnet = New-AzVirtualNetworkSubnetConfig `
#             -Name $subnetName `
#             -AddressPrefix $subnetPrefix
#     Write-Host "Subnet '$($subnetName)' created succesfully..."        
#     Set-AzNetworkSecurityGroup -NetworkSecurityGroup $nsg

#     $vNetnew = New-AzVirtualNetwork `
#             -Name $vnetName `
#             -ResourceGroupName $rgName `
#             -Location $location `
#             -AddressPrefix $vnetAddress `
#             -Subnet $nsbnet
#     Write-Host "New vNet '$($vNetnew.Name)' created succesfully..."     
# }
# catch {
#     Write-Host "Failed to create Virtual Network '$($_)'"
# }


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














<#==============================================================================================#>
<#==============================================================================================#>
<#==============================================================================================#>

# TOP 10 Real-Time Use Cases of Az.Network Module

#1️⃣ Create a Virtual Network (VNet)
#Real Use Case:Before creating AVD session hosts, you must create a VNet for domain join + FSLogix + storage access.
New-AzVirtualNetwork `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "vnet-avd-prod" `
  -Location "EastUS" `
  -AddressPrefix "10.10.0.0/16"


#2️⃣ Create a Subnet
# Real Use Case: Dedicated subnet for AVD Session Hosts, Domain Controllers, Azure Firewall, etc.
Add-AzVirtualNetworkSubnetConfig `
  -Name "sn-avd-sh" `
  -AddressPrefix "10.10.1.0/24" `
  -VirtualNetwork $vnet


#3️⃣ Create a Network Security Group (NSG)
#Real Use Case: Secure AVD session hosts by enforcing inbound/outbound rules.
New-AzNetworkSecurityGroup `
  -ResourceGroupName "RG-AVD-Prod" `
  -Location "EastUS" `
  -Name "nsg-avd-sessionhosts"


#4️⃣ Create NSG Rules
#Real Use Case: Allow AVD session hosts to communicate with Azure AD DS, DNS, and Storage.
#Example: Allow RDP only from Azure Bastion or Admin IP:
$nsg = Get-AzNetworkSecurityGroup -Name "nsg-avd-sessionhosts" -ResourceGroupName "RG-AVD-Prod"

Add-AzNetworkSecurityRuleConfig `
  -NetworkSecurityGroup $nsg `
  -Name "Allow-RDP" `
  -Protocol "Tcp" `
  -Direction Inbound `
  -Priority 200 `
  -SourceAddressPrefix "10.10.0.0/16" `
  -DestinationPortRange "3389" `
  -Access "Allow"

$nsg | Set-AzNetworkSecurityGroup


#5️⃣ Attach NSG to Subnet
#Real Use Case: AVD session hosts must be protected by proper NSG security.
Set-AzVirtualNetworkSubnetConfig `
  -VirtualNetwork $vnet `
  -Name "sn-avd-sh" `
  -AddressPrefix "10.10.1.0/24" `
  -NetworkSecurityGroup $nsg

$vnet | Set-AzVirtualNetwork


#6️⃣ Create a Public IP Address
# Real Use Case: Needed for Application Gateway, Azure Firewall, Load Balancer, Bastion, etc.
New-AzPublicIpAddress `
  -Name "pip-avd-fw" `
  -ResourceGroupName "RG-AVD-Prod" `
  -Location "EastUS" `
  -AllocationMethod Static `
  -Sku Standard


#7️⃣ Create a Network Interface Card (NIC)
#Real Use Case: Required when manually creating VMs or automating AVD Session Hosts.
New-AzNetworkInterface `
  -Name "nic-avd-01" `
  -ResourceGroupName "RG-AVD-Prod" `
  -Location "EastUS" `
  -SubnetId $subnet.Id


#8️⃣ Get Public IP of a VM
#Real Use Case: Admin wants to check bastion or LB public IP.
Get-AzPublicIpAddress -ResourceGroupName "RG-AVD-Prod"


#9️⃣ Create a Route Table
#Real Use Case: Force AVD session hosts to route traffic through Azure Firewall or NVA.
New-AzRouteTable `
  -Name "rt-avd" `
  -ResourceGroupName "RG-AVD-Prod" `
  -Location "EastUS"

# Add route:
Add-AzRouteConfig `
  -RouteTable $rt `
  -Name "DefaultRoute" `
  -AddressPrefix "0.0.0.0/0" `
  -NextHopType "VirtualAppliance" `
  -NextHopIpAddress "10.10.0.4"

$rt | Set-AzRouteTable


#🔟 Check Effective Security Rules
#Real Use Case: Troubleshooting AVD connectivity (FSLogix, storage, domain join).
#This is used when user can't login → FSLogix profile not loading → NSG blocking storage port 445.
Get-AzEffectiveNetworkSecurityGroup -NetworkInterfaceName "nic-avd-01" -ResourceGroupName "RG-AVD-Prod"


#⭐ BONUS ADVANCED USE CASES (Real AVD Issues)

#11. Diagnose VNet
#Use when AVD hosts cannot join the domain or FSLogix fails.
Test-AzNetworkConnectivity -ResourceGroupName "RG-AVD-Prod" -TargetResourceId "/subscriptions/.../storageAccounts/yourstorage"


#12. Check IP Address Availability
Test-AzPrivateIPAddressAvailability `
  -IPAddress "10.10.1.20" `
  -VirtualNetworkName "vnet-avd-prod" `
  -ResourceGroupName "RG-AVD-Prod"


#13. Peering Between VNets
#AVD across regions needs peering.
Add-AzVirtualNetworkPeering `
  -Name "peer-avd-eastus-westus" `
  -VirtualNetwork $vnet1 `
  -RemoteVirtualNetworkId $vnet2.Id
