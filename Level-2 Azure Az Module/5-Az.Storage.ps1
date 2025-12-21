<#FSLogix share automation#>
$StrgAcctName = 'storageaccavdprod00001'
$rgName = 'AVD-RG'
$location ='East US'
$accountKind = 'StorageV2'
$accoutnSKU ='Standard_LRS'

# Step 1: Create Storage Account
Write-Host "Creating new storage account '$($StrgAcctName)'"
try {
    # Check RG
    $exist_rg = Get-AzResourceGroup -Name $rgName -ErrorAction SilentlyContinue
    
    if (-not $exist_rg) {
        New-AzResourceGroup -Name $rgName -Location $location | Out-Null
        Write-Host "✅ Resource Group '$rgName' created successfully."
    }
    else {
        Write-Host "ℹ Resource Group '$rgName' already exists."
    }

    # Check Storage Account
    $exist_strg = Get-AzStorageAccount -ResourceGroupName $rgName -Name $StrgAcctName -ErrorAction SilentlyContinue
    
    if (-not $exist_strg) {
        New-AzStorageAccount `
            -Name $StrgAcctName `
            -Location $location `
            -ResourceGroupName $rgName `
            -SkuName $accoutnSKU `
            -Kind $accountKind | Out-Null
        
        Write-Host "✅ Storage Account '$StrgAcctName' created successfully."
    }
    else {
        Write-Host "ℹ Storage Account '$StrgAcctName' already exists."
    }
}
catch {
    Write-Error "❌ Failed to create Storage Account: $_"
    exit 1
}

# Step 2: Verifying the Storage Account
Write-Host "Storage account overview"
try {
    $StrgName = Get-AzStorageAccount
    $StrgName.StorageAccountName
    $StrgName.Location
}
catch {
    Write-Host "Not Found '$($_)'"
    exit 1

}

# Creating New Fileshare for FSLogix Profile
# $shareName = 'usersprofile0011'
$shareName = 'commondata'
$StrgAcctName = $StrgAcctName
$sharequota = 1 #GB
$rgName = $rgName

Write-Host "Creating New File Share for user profiles"
try {
    $storageKey = (Get-AzStorageAccountKey -ResourceGroupName $rgName -Name $StrgAcctName)[0].Value
    $ctx = New-AzStorageContext -StorageAccountName $StrgAcctName -StorageAccountKey $storageKey
    $newshare = New-AzStorageShare -Name $shareName -Context $ctx

    #Set Quota
    Set-AzStorageShareQuota -ShareName $shareName -Quota $sharequota -Context $ctx
    Write-Host "New Fileshare '$($newshare)' created successfully..."
}
catch {
    Write-Host "Fileshare creation failed '$($_)'"
    exit 1
}



#Deleting Storage Account
$strg = Get-AzStorageAccount -Name $StrgAcctName -ResourceGroupName $rgName
if ($strg) {
    Remove-AzStorageAccount -Name $StrgAcctName -ResourceGroupName $rgName -Force
    Write-Host "Storage Account '$StrgAcctName' deleted successfully."
}
else {
    Write-Host "Storage Account '$StrgAcctName' does not exist."
}


#Delete Existing Fileshare
$share = Get-AzStorageShare -Name $shareName -Context $ctx
if ($share) {
    Remove-AzStorageShare -Name $shareName -Context $ctx -Force
    Write-Host "File share '$shareName' deleted successfully."
}
else {
    Write-Host "File share '$shareName' does not exist."
}

#Check which fileshare deleted
Get-AzStorageShare -Context $ctx -IncludeDeleted | Select-Object Name, IsDeleted
