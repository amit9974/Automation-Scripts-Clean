param (
    [string]$rgName      = "AVD-RG",
    [string]$location    = "Central India",
    [string]$storageName = "avdprofilestore01",
    [string]$fileShare   = "fslogixprofile"
)

Write-Host "Creating Storage Account..."
$storage = New-AzStorageAccount -ResourceGroupName $rgName `
                                 -Name $storageName `
                                 -Location $location `
                                 -SkuName Standard_LRS `
                                 -Kind StorageV2

$ctx = $storage.Context
New-AzStorageShare -Name $fileShare -Context $ctx -ShareQuotaGB 1024

Write-Host "✅ Storage account and FSLogix share created."
