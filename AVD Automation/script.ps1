<#
.Using PowerShell, you automate:
AVD Infrastructure
Resource Groups
Virtual Network
Subnet
Network Security Group
Storage Account

.AVD Components
Host Pool
Application Group (DAG / RAG)
Workspace
Assigning users
Registration token
Session Host VM creation
Domain Join
FSLogix profile storage
Autoscaling

#>

#Step1 First login the Azure Account

#Step2 Install Required PowerShell Modules If not install
$requiredModules = @(
    "Az",
    "Az.DesktopVirtualization",
    "Az.Resources",
    "Az.Compute"
)

foreach ($module in $requiredModules){
    if (-not (Get-Module -ListAvailable -Name $module)) {
        Write-Host "Installing Module: '$($module)'"
        Install-Module -Name $module -AllowClobber -Force
    }
    else {
        Write-Host "Module '$($module)' is already installed"
    }
}

#Step3 Prepared the useful variables
$location        = "CentralIndia"
$rgName          = "AVD-Automation-RG"
$vnetName        = "AVD-VNET"
$subnetName      = "AVD-Subnet"
$hostPoolName    = "AVD-HostPool"
$appGroupName    = "AVD-DAG"
$workspaceName   = "AVD-Workspace"
$vmCount         = 2
$vmSize          = "Standard_D2s_v3"
$domainName      = "yourdomain.com"
$domainUser      = "adminuser"
$domainPassword  = "YourPassword123"
$imageOffer      = "windows-11"
$imagePublisher  = "MicrosoftWindowsDesktop"
$imageSku        = "win11-22h2-avd"
$subAddress      = "10.0.1.0/24"
$vnetAddress     = "10.0.0.0/16"

#Step4 Create Resource Group
try {
    if (-not (Get-AzResourceGroup -Name $rgName -ErrorAction SilentlyContinue)) {
        Write-Host "Creating New Resource Group: '$($rgName)"
        New-AzResourceGroup -Name $rgName -Location $location
        Write-Host "The Resource Group: '$($rgName)' created succesfully..."
    }
    else {
        Write-Host "The Resource Group: '$($rgName)' is already exist..."
    }
}
catch {
    Write-Error "Failed to create new resource group: $($_.Exception.Message)"
}

#Step5 Create VNet + Subnet
try {
    if (-not (Get-AzVirtualNetworkSubnetConfig -Name $subnetName -VirtualNetwork $vnetName -ErrorAction SilentlyContinue)) { 
        Write-Host "Creating New Subnet: '$($subnetName)" 
        New-AzVirtualNetworkSubnetConfig -Name $subnetName -AddressPrefix $subAddress 
        Write-Host "The Subnet Name: '$($subnetName)' created succesfully..." "" 
    } 
    else { 
        Write-Host "The Subnet Name: '$($subnetName)' is already exist..." 
    } 
} 

catch { 
    Write-Error "Failed to create the new subnet: (_.Exception.Message)" 
}

#Step6 Create a new vNet and Subnet 
try {
    # Get the existing VNet
    $vNet = Get-AzVirtualNetwork -Name $vnetName -ResourceGroupName $rgName -ErrorAction SilentlyContinue
    if ($vNet) {
        #Check if Subnet already exist
        $existingSubnet = $vNet.Subnets | Where-Object { $_.Name -eq $subnetName}

        if (-not $existingSubnet) {    
            Write-Host "Subnet '$subnetName' does not exist. Creating now..."

            # Add subnet config
            Write-Host "Creating new subnet '$subnetName' inside VNet '$vnetName'..."
            # New-AzVirtualNetworkSubnetConfig -Name $subnetName -AddressPrefix $subAddress
            $vNet = Add-AzVirtualNetworkSubnetConfig -Name $subnetName -AddressPrefix $subAddress -VirtualNetwork $vNet
            Write-Host "Subnet '$subnetName' Added Succesfully..."

            # Apply changes
            Set-AzVirtualNetwork -VirtualNetwork $vnet
            Write-Host "Subnet '$subnetName' created successfully."
            }
        else {
            Write-Host "Subnet '$subnetName' already exists. Skipping..."
        }

    else {
        Write-Host " '$($vNet)' is not exist Creating New Vnet"
        $vNet = New-AzVirtualNetwork -Name $vnetName `
                                     -ResourceGroupName $rgName `
                                     -Location $location `
                                     -AddressPrefix $vnetAddress `
                                     -Subnet @(
                                        New-AzVirtualNetworkSubnetConfig -Name $subnetName -AddressPrefix $subAddress
                                     )
        Write-Host " '$($vNet)' is Created Succesfully..."
    }
    }
    }
catch {
    Write-Error "Failed: $($_.Exception.Message)"
}

