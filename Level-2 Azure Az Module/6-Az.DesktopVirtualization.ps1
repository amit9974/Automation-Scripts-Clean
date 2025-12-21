<#
Here are the 10 MOST IMPORTANT and REAL-TIME USE CASES of the Az.DesktopVirtualization module 
— these are EXACT day-to-day tasks done by Azure Virtual Desktop (AVD) Engineers in production environments.

This is gold-level knowledge for interviews + real-life operations + automation scripts.

TOP 10 REAL-TIME USE CASES of Az.DesktopVirtualization
#>

#1️⃣ Create a New AVD Host Pool
#Real-Time Use Case: Deploy new host pool for a project (e.g., Developers / SysAdmins).
New-AzWvdHostPool `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "HP-Prod" `
  -Location "EastUS" `
  -HostPoolType "Pooled" `
  -LoadBalancerType "BreadthFirst" `
  -MaxSessionLimit 20


#2️⃣ Create a New Application Group (Desktop / RemoteApp)
#Real-Time Use Case: Publish full desktop or specific apps.
New-AzWvdApplicationGroup `
  -ResourceGroupName "RG-AVD-Prod" `
  -HostPoolName "HP-Prod" `
  -Name "AG-Desktop" `
  -ApplicationGroupType "Desktop"


#3️⃣ Create or Update AVD Workspace
#Real-Time Use Case: Workspace grouping for end-user experience.
New-AzWvdWorkspace `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "WS-Prod" `
  -Location "EastUS"


#4️⃣ Register Application Group to Workspace
# Real-Time Use Case: Make published apps visible to users.
New-AzWvdWorkspaceAssociation `
  -ResourceGroupName "RG-AVD-Prod" `
  -WorkspaceName "WS-Prod" `
  -ApplicationGroupName "AG-Desktop"


#5️⃣ Assign Users to Application Group
# Real-Time Use Case: Grant access to AVD Desktop/App for AD/Entra users.
Add-AzWvdAppGroupUser `
  -ResourceGroupName "RG-AVD-Prod" `
  -ApplicationGroupName "AG-Desktop" `
  -UserPrincipalName "user1@domain.com"


#6️⃣ List All AVD Host Pools / Application Groups / Workspaces
# Real-Time Use Case: Inventory, auditing, troubleshooting.

# Get host pools:
Get-AzWvdHostPool

#Get app groups:
Get-AzWvdApplicationGroup

#Get workspaces:
Get-AzWvdWorkspace


#7️⃣ Add New Session Host to Host Pool (VM Registration Token)
#Real-Time Use Case: Automatically join new VMs during scaling.

# Generate token: Then use token during VM deployment.
New-AzWvdRegistrationInfo `
  -ResourceGroupName "RG-AVD-Prod" `
  -HostPoolName "HP-Prod" `
  -ExpirationTime (Get-Date).AddHours(4)

#8️⃣ Remove User From Application Group
#Real-Time Use Case: Revoking access when employee leaves or moves team.
Remove-AzWvdAppGroupUser `
  -ResourceGroupName "RG-AVD-Prod" `
  -ApplicationGroupName "AG-Desktop" `
  -UserPrincipalName "user1@domain.com"

#9️⃣ Enable or Disable AVD Host Pool (Maintenance Mode)
# Real-Time Use Case: During patching, upgrades, image updates.

# Disable:
Update-AzWvdSessionHost `
  -HostPoolName "HP-Prod" `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "AVD-VM01.domain.com" `
  -AllowNewSession $false

#Enable:
Update-AzWvdSessionHost `
-HostPoolName "HP-Prod" `
-ResourceGroupName "RG-AVD-Prod" `
-Name "AVD-VM01.domain.com" `
-AllowNewSession $true

#🔟 Get List of Active User Sessions on a Host
#Real-Time Use Case: Troubleshooting performance / logging off hung sessions.
Get-AzWvdUserSession `
  -HostPoolName "HP-Prod" `
  -ResourceGroupName "RG-AVD-Prod"

#Log off a specific session:
Remove-AzWvdUserSession `
  -HostPoolName "HP-Prod" `
  -ResourceGroupName "RG-AVD-Prod" `
  -SessionHostName "AVD-VM01.domain.com" `
  -Id 1


#⭐ BONUS: Advanced & Real Enterprise Examples
#1️⃣ Create RemoteApp in an Application Group
New-AzWvdApplication `
  -ResourceGroupName "RG-AVD-Prod" `
  -ApplicationGroupName "AG-RemoteApps" `
  -Name "Notepad" `
  -FilePath "C:\Windows\system32\notepad.exe"


#2️⃣ Monitor Host Pool Load Balancing & Capacity
(Get-AzWvdHostPool -Name "HP-Prod").MaxSessionLimit


#3️⃣ Delete Host Pool / Workspace / App Group
Remove-AzWvdHostPool -Name "HP-Test" -ResourceGroupName "RG-AVD-Test" -Force



















