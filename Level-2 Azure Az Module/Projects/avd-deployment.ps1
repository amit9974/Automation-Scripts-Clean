<#⭐ The BIG IDEA (Very Important)

Az.DesktopVirtualization module DOES NOT create session hosts.
It only creates Host Pool + Workspace + App Group + Tokens.

👉 Session hosts are created using Az.Compute (New-AzVM).
👉 Domain join + AVD join happens through extensions:

1️⃣ JsonADDomainExtension
– Joins the VM to the Active Directory Domain
(For AD DS or Hybrid AD)

2️⃣ AVD Agent / RegistrationInfo
– Connects the VM to the Host Pool using registration token
This is how every enterprise automates AVD VM deployment.

✔ VM Extension
JsonADDomainExtension → for on-prem AD
OR
AADLoginForWindows → for Entra Join

✔ & AVD Registration Token
Used to register the VM to the Host Pool.

#>

#STEP 1 — Create AVD Host Pool
$rg = "RG-AVD-Prod"
$location = "EastUS"
$hostPoolName = "HP-Prod"

New-AzWvdHostPool `
  -ResourceGroupName $rg `
  -Name $hostPoolName `
  -Location $location `
  -HostPoolType "Pooled" `
  -LoadBalancerType "BreadthFirst" `
  -MaxSessionLimit 20


#STEP 2 — Generate Registration Token
#This token will be used by session hosts to join host pool.
$token = New-AzWvdRegistrationInfo `
  -ResourceGroupName $rg `
  -HostPoolName $hostPoolName `
  -ExpirationTime (Get-Date).AddHours(4)

#Get token string:
$registrationToken = $token.Token


#STEP 3 — Create 2 Session Host VMs & Join Domain

# 👉 Here is where domain join actually happens
# 👉 VM is created using Az.Compute (New-AzVM)
# 👉 Domain join is done via JsonADDomainExtension

#Variables
$vnetName = "vnet-avd"
$subnetName = "sn-avd-sessionhosts"
$domainName = "abclife.com"
$ouPath = "OU=AVD,DC=abclife,DC=com"     # optional
$domainUser = "abclife\\avdjoin"         # must have domain join rights
$domainPassword = "Password123!" | ConvertTo-SecureString -AsPlainText -Force
$cred = New-Object System.Management.Automation.PSCredential ($domainUser, $domainPassword)

#Create VM 1
New-AzVm `
  -ResourceGroupName $rg `
  -Name "AVD-VM01" `
  -Location $location `
  -VirtualNetworkName $vnetName `
  -SubnetName $subnetName `
  -Credential (Get-Credential) `
  -Image "Win2022Datacenter" `
  -Size "Standard_D2s_v3"

#Install Domain Join Extension
Set-AzVMExtension `
  -ResourceGroupName $rg `
  -VMName "AVD-VM01" `
  -Name "joindomain" `
  -Publisher "Microsoft.Compute" `
  -ExtensionType "JsonADDomainExtension" `
  -TypeHandlerVersion "1.3" `
  -SettingString "{'Name':'$domainName','OUPath':'$ouPath','User':'$domainUser','Restart':'true'}" `
  -ProtectedSettingString "{'Password':'$domainPassword'}"

#Install AVD Agent + Register to Host Pool
Set-AzVMExtension `
  -ResourceGroupName $rg `
  -VMName "AVD-VM01" `
  -Name "avdagent" `
  -Publisher "Microsoft.Compute" `
  -ExtensionType "CustomScriptExtension" `
  -TypeHandlerVersion "1.10" `
  -SettingString "{'commandToExecute':'powershell.exe -command \"Invoke-WebRequest -Uri https://aka.ms/avdagent -OutFile C:\\avd.msi; Start-Process msiexec.exe `
  -ArgumentList /i,C:\\avd.msi,/quiet,/qn,/norestart,REGISTRATIONTOKEN=$registrationToken -Wait\"'}"

#Create VM 2 (Same Steps) Just change VM name.
# New-AzVm -ResourceGroupName $rg -Name "AVD-VM02" ...


#Then run Domain Join Extension + AVD Agent Extension with "AVD-VM02"
Set-AzVMExtension `
  -ResourceGroupName $rg `
  -VMName "AVD-VM02" `
  -Name "joindomain" `
  -Publisher "Microsoft.Compute" `
  -ExtensionType "JsonADDomainExtension" `
  -TypeHandlerVersion "1.3" `
  -SettingString "{'Name':'$domainName','OUPath':'$ouPath','User':'$domainUser','Restart':'true'}" `
  -ProtectedSettingString "{'Password':'$domainPassword'}"