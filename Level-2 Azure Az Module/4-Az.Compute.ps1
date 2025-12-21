<#TOP 10 REAL-TIME USE CASES OF Az.Compute MODULE#>
#1️⃣ Create a Virtual Machine (AVD Session Host / Server / Test VM)
#Real Use Case: AVD automation to deploy new session hosts.
New-AzVM `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "AVD-VM01" `
  -Location "EastUS" `
  -VirtualNetworkName "vnet-avd" `
  -SubnetName "sn-avd-sh" `
  -Image "Win2022Datacenter"

#2️⃣ Start a VM (Autoscaling / Automation)
#Real Use Case: AVD Host Pool autoscaling script starts Session Hosts in the morning.
Start-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM01"


#3️⃣ Stop/Deallocate a VM (Cost Saving)
#Real Use Case: Used nightly to save cost in non-production environments.
Stop-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM01" -Force


#4️⃣ Restart a VM (Fix FSLogix / AVD login issues)
#Real Use Case: User unable to login → FSLogix stuck → restart fixes issues.
Restart-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM01"


#5️⃣ Get VM Information (Troubleshooting & Inventory)
#Real Use Case: Check OS, size, power state, NIC, disks.
Get-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM01"


#6️⃣ Resize a VM (Performance Issue Fix)
#Real Use Case: AVD session hosts slow → upgrade VM size.
$vm = Get-AzVM -Name "AVD-VM01" -ResourceGroupName "RG-AVD-Prod"
$vm.HardwareProfile.VmSize = "Standard_D4s_v5"
Update-AzVM -VM $vm -ResourceGroupName "RG-AVD-Prod"


#7️⃣ Create / Attach Managed Disk
#Real Use Case: Add extra disk for logs, FSLogix caches, application data.
New-AzDisk -ResourceGroupName "RG-AVD-Prod" -DiskName "disk-avd01" -DiskSizeGB 128 -Location "EastUS"


#Attach disk:
$vm = Get-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM01"
Add-AzVMDataDisk -VM $vm -Name "disk-avd01" -CreateOption Attach -Lun 1 -ManagedDiskId $disk.Id
Update-AzVM -VM $vm -ResourceGroupName "RG-AVD-Prod"


#8️⃣ Capture VM Image (Golden Image for AVD Host Pool)
#Real Use Case: Used to create custom AVD images.
Set-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-Golden" -Generalized
Save-AzVMImage -ResourceGroupName "RG-AVD-Prod" -VMName "AVD-Golden" -DestinationContainerName "images"


#9️⃣ Create VM Scale Set (AVD Scaling Automation)
#Real Use Case: AVD uses host pool scaling plans → internally uses VMSS.
New-AzVmss `
  -ResourceGroupName "RG-AVD-Prod" `
  -VMScaleSetName "avd-scale-set" `
  -VirtualNetworkName "vnet-avd" `
  -SubnetName "sn-avd-sh"


#🔟 Check VM Boot Diagnostics (Troubleshooting)
#Real Use Case: AVD host stuck at boot screen → investigate screenshot.
Get-AzVMBootDiagnosticsData `
  -ResourceGroupName "RG-AVD-Prod" `
  -Name "AVD-VM01" `
  -Windows


#⭐ BONUS — REAL AVD-SPECIFIC USE CASES (Very Important)

#1️⃣ Check Power State of All AVD Hosts
#Used in scaling & health monitoring.
Get-AzVM -ResourceGroupName "RG-AVD-Prod" | Select-Object Name, PowerState

#2️⃣ Delete a VM (AVD Autoscaling Cleanup)
Remove-AzVM -ResourceGroupName "RG-AVD-Prod" -Name "AVD-VM02" -Force


#3️⃣ Create Availability Set
#Used for domain controllers & resilient backend VMs.
New-AzAvailabilitySet -ResourceGroupName "RG-AVD-Prod" -Name "as-prod" -Location "EastUS"


#4️⃣ Snapshot a Disk (Before Major Changes)
New-AzSnapshot `
 -SnapshotName "snap-avd01" `
 -ResourceGroupName "RG-AVD-Prod" `
 -Location "EastUS" `
 -Disk $disk


 #5️⃣ List VM Sizes Available in a Region
 #Used before resizing a VM.
 Get-AzVMSize -Location "EastUS"

