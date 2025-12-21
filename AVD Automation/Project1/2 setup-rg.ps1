#=============================#
#Step2: Setup Resource Group
#=============================#

#Get All Resource Group First
Write-Host "Fetching existing Resource Groups..." -ForegroundColor Yellow
#Get All Available Resource Group
$allRgNames = (Get-AzResourceGroup).ResourceGroupName
# $validLocations = (Get-AzLocation).Location
Write-Host ="Resource Group '$($allRgNames)'"

$confirm = Read-Host "Create new Resource Group? (Y/N)"

if ($confirm -match '^[Yy]$'){
    # RG Name Validation
    do {
        $newRg = Read-Host "Enter the Resource Group Name"
        if ([string]::IsNullOrWhiteSpace($newRg)) {
            Write-Host "RG name cannot be empty." -ForegroundColor Red
        continue
        }

        if ($newRg -in $allRgNames) {
        Write-Host "Resource Group already exists." -ForegroundColor Red
        $newRg = $null
    }
    } while (-not $newRg)

    # Location Validation
    do {
        $location = Read-Host "Enter location (e.g. eastus, westus)"
        if ($location -notin $validLocations) {
            Write-Host "Invalid Azure location." -ForegroundColor Red
            $location = $null
        }
    } while (-not $location)  
    try {
        New-AzResourceGroup `
            -Name $newRg `
            -Location $location `
            -ErrorAction Stop
        Write-Host "Resource Group '$newRg' created successfully." -ForegroundColor Cyan
    }

    catch {
        throw "Failed to create Resource Group. $_"
        exit 1
    }
}
else {
    Write-Host "Operation cancelled by user." -ForegroundColor Yellow
}



