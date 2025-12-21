# Master script to deploy full AVD environment

Write-Host "===== Starting AVD Deployment ====="

# Step 1: Resource Group, VNet & Subnets
.\01-ResourceGroup-VNet.ps1

# Step 2: Domain Controller Deployment & AD DS
.\02-DC-Deployment.ps1

# Step 3: Storage Account + FSLogix Share
.\03-Storage-FSLogix.ps1

# Step 4: AVD Host Pool & Workspace
.\04-AVD-HostPool.ps1

# Step 5: Deploy Session Hosts
.\05-SessionHosts.ps1

# Step 6: RBAC Assignments for AVD Users
.\06-RBAC-Assignments.ps1

Write-Host "===== AVD Deployment Completed Successfully ====="
