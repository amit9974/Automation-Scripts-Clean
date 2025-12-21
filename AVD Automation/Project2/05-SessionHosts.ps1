param (
    [string]$rgName        = "AVD-RG",
    [string]$location      = "CentralIndia",
    [string]$hostPoolName  = "AVD-HostPool",
    [string]$sessionVMName = "AVD-Session",
    [string]$sessionSize   = "Standard_D8as_v5",
    [int]$sessionCount     = 2,
    [string]$domainName    = "explorecloudbuzz.online",
    [PSCredential]$domainCred = (Get-Credential -Message "Enter domain admin credentials")
)

$vnet = Get-AzVirtualNetwork -Name "AVD-VNET" -ResourceGroupName $rgName

for ($i=1; $i -le $sessionCount; $i++) {
    Write-Host "Deploying session host $i..."

    New-AzVM `
        -ResourceGroupName $rgName `
        -Location $location `
        -Name "$sessionVMName-$i" `
        -Size $sessionSize `
        -VirtualNetworkName "AVD-VNET" `
        -SubnetName "SessionSubnet" `
        -Image "MicrosoftWindowsDesktop:windows11:win11-23h2-avd:latest" `
        -Credential $domainCred
}

$script = @"
Add-Computer -DomainName "$domainName" -Credential (New-Object PSCredential('$($domainCred.UserName)', (ConvertTo-SecureString '$($domainCred.GetNetworkCredential().Password)' -AsPlainText -Force))) -Restart
"@

Set-AzVMExtension `
 -ResourceGroupName $rgName `
 -VMName "$sessionVMName-$i" `
 -Name "ADJoin" `
 -Publisher "Microsoft.Compute" `
 -ExtensionType "CustomScriptExtension" `
 -TypeHandlerVersion "1.10" `
 -Settings @{ "commandToExecute" = "powershell -command $script" }


$token = New-AzWvdRegistrationInfo `
            -HostPoolName $hostPoolName `
            -ResourceGroupName $rgName `
            -ExpirationTime (Get-Date).AddHours(24)

Add-AzWvdSessionHost `
    -HostPoolName $hostPoolName `
    -ResourceGroupName $rgName `
    -Name "$sessionVMName-$i.$domainName" `
    -SessionHostResourceId "/subscriptions/$subscriptionId/resourceGroups/$rgName/providers/Microsoft.Compute/virtualMachines/$sessionVMName-$i"

Write-Host "✅ Session hosts deployed."
