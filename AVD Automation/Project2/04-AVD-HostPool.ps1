param (
    [string]$rgName        = "AVD-RG",
    [string]$location      = "Central India",
    [string]$hostPoolName  = "AVD-HostPool",
    [string]$workspaceName = "AVD-Workspace"
)

Install-Module -Name Az.DesktopVirtualization -Force

Write-Host "Creating Host Pool..."
$hostPool = New-AzDesktopVirtualizationHostPool -ResourceGroupName $rgName -Name $hostPoolName -Location $location -HostPoolType Pooled -LoadBalancerType DepthFirst -MaxSessionLimit 20 -PreferredAppGroupType Desktop


Write-Host "Creating Workspace..."
$workspace = New-AzWvdWorkspace -Name $workspaceName -ResourceGroupName $rgName -Location $location

New-AzWvdWorkspaceAssociation -ResourceGroupName $rgName -HostPoolName $hostPoolName -WorkspaceName $workspaceName

Write-Host "✅ Host Pool and Workspace created."
