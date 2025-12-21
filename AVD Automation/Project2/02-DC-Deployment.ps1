param (
    [string]$rgName      = "AVD-RG",
    [string]$location    = "CentralIndia",
    [string]$dcName      = "DC01",
    [string]$dcSize      = "Standard_D2s_v3",
    [string]$domainName  = "explorecloudbuzz.online",
    [string]$subnetDC    = "DomainSubnet"
)

# Enter domain admin credentials securely
$domainCred = Get-Credential -Message "Enter domain admin credentials"

Write-Host "Creating Domain Controller VM..."
$dcVM = New-AzVm -ResourceGroupName $rgName `
                  -Name $dcName `
                  -Location $location `
                  -VirtualNetworkName "AVD-VNET" `
                  -SubnetName $subnetDC `
                  -PublicIpAddressName "$dcName-pip" `
                  -Size $dcSize `
                  -Credential $domainCred `
                  -Image "MicrosoftWindowsServer:WindowsServer:2022-Datacenter:latest"

Write-Host "Promoting VM to Domain Controller via Custom Script Extension..."

# Define the password securely for AD DS SafeMode
$securePassword = $domainCred.Password

$script = @"
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName '$domainName' -SafeModeAdministratorPassword (ConvertTo-SecureString '$($securePassword)' -AsPlainText -Force) -Force
"@

Set-AzVMRunCommand -ResourceGroupName $rgName `
  -VMName $dcName `
  -SourceScript $script


Write-Host "✅ Domain Controller deployment completed."

