

#1️⃣ Create a Virtual Machine (AVD Session Host / Server / Test VM)
#Real Use Case: AVD automation to deploy new session hosts.

# ================================
# EXISTING AZURE DETAILS (CHANGE HERE)
# ================================
$rgName      = "AVD-RG"
$location    = "eastus"
$vnetName    = "vnet-avd-prod"
$subnetName  = "sn-avd-sessionhosts"

# ================================
# VM DETAILS
# ================================
$vmName      = "DC01"
$vmSize      = "Standard_B2s"
$adminUser   = "azureadmin"
$adminPass   = ConvertTo-SecureString "P@ssw0rd@123" -AsPlainText -Force

# ================================
# DOMAIN DETAILS
# ================================
$domainName = "avdsolution.com"



#Step2
$vnet = Get-AzVirtualNetwork `
    -Name $vnetName `
    -ResourceGroupName $rgName

$subnet = Get-AzVirtualNetworkSubnetConfig `
    -Name $subnetName `
    -VirtualNetwork $vnet

    
#Step3
$publicIp = New-AzPublicIpAddress `
    -Name "$vmName-PIP" `
    -ResourceGroupName $rgName `
    -Location $location `
    -AllocationMethod Dynamic

$nic = New-AzNetworkInterface `
    -Name "$vmName-NIC" `
    -ResourceGroupName $rgName `
    -Location $location `
    -SubnetId $subnet.Id `
    -PublicIpAddressId $publicIp.Id


#Step4: Create Windows Server 2016 VM
$cred = New-Object System.Management.Automation.PSCredential ($adminUser, $adminPass)

$vmConfig = New-AzVMConfig -VMName $vmName -VMSize $vmSize

$vmConfig = Set-AzVMOperatingSystem `
    -VM $vmConfig `
    -Windows `
    -ComputerName $vmName `
    -Credential $cred `
    -ProvisionVMAgent `
    -EnableAutoUpdate

$vmConfig = Set-AzVMSourceImage `
    -VM $vmConfig `
    -PublisherName "MicrosoftWindowsServer" `
    -Offer "WindowsServer" `
    -Skus "2016-Datacenter" `
    -Version "latest"

$vmConfig = Add-AzVMNetworkInterface `
    -VM $vmConfig `
    -Id $nic.Id

New-AzVM `
    -ResourceGroupName $rgName `
    -Location $location `
    -VM $vmConfig


#ACTIVE DIRECTORY SETUP (Automatic)
#STEP 5: Install AD DS Role
Invoke-AzVMRunCommand `
    -ResourceGroupName $rgName `
    -VMName $vmName `
    -CommandId "RunPowerShellScript" `
    -ScriptString @"
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
"@


#STEP 6: Promote VM to Domain Controller
Invoke-AzVMRunCommand `
    -ResourceGroupName $rgName `
    -VMName $vmName `
    -CommandId "RunPowerShellScript" `
    -ScriptString @"
Install-ADDSForest `
    -DomainName "$domainName" `
    -DomainNetbiosName "AVDSOLUTION" `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "P@ssw0rd@123" -AsPlainText -Force) `
    -Force
"@






