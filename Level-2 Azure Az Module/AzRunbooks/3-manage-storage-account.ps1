$StrgAcctName = 'projextx0001'
$rgName = 'projectXrg'
$location ='westus'
$accountKind = 'StorageV2'
$accoutnSKU ='Standard_LRS'

# Step 1: Create Resource Group
Write-Host "`n🔧 Creating Resource Group: '$rgName'..."
try {
    $rg = New-AzResourceGroup -Name $rgName -Location $location
    Write-Host "✅ Resource Group '$($rg.ResourceGroupName)' created successfully."
}
catch {
    Write-Error "❌ Failed to create Resource Group: $_"
    exit 1
}

# Step 2: Create Storage Account
Write-Host "`n📦 Creating Storage Account: '$StrgAcctName'..."
try {
    $strg = New-AzStorageAccount -ResourceGroupName $rg.ResourceGroupName -Name $StrgAcctName -Location $location -Kind $accountKind -SkuName $accoutnSKU
    Write-Host "✅ Storage Account '$($strg.StorageAccountName)' created successfully."
}
catch {
    Write-Error "❌ Failed to create Stoorage Account: $_"
    exit 1
}

# Step 3: Optional — Confirm Storage Account Properties
Write-Host "`n🔍 Verifying Storage Account properties..."
try {
    $props = Get-AzStorageAccount -ResourceGroupName $rgName -Name $StrgAcctName -ErrorAction Stop
    Write-Host "📄 Location: $($props.Location)"
    Write-Host "📄 SKU: $($props.Sku.Name)"
    Write-Host "📄 Kind: $($props.Kind)"
}
catch {
    Write-Error "⚠️ Could not retrieve Storage Account properties: $_"
}



