#Step1: Logged in Azure Account
#=================================#

$envFile = ".env"
if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match "^\s*$" -or $_ -match "^\s*#") { return }

        $key, $value = $_ -split "=", 2
        $cleanValue = $value.Trim().Trim('"').Trim("'")
        Set-Item -Path "env:$key" -Value $cleanValue

    }
}

$clientId     = $env:AZURE_CLIENT_ID
$tenant_id     = $env:AZURE_TENANT_ID
$clientSecret = $env:AZURE_CLIENT_SECRET
$subscription_id = $env:AZURE_SUBSCRIPTION_ID

$securePassword = ConvertTo-SecureString $clientSecret -AsPlainText -Force
$cred = New-Object System.Management.Automation.PSCredential ($clientId, $securePassword)

# Use it for authentication (example: Connect-AzAccount)
Connect-AzAccount -ServicePrincipal `
    -Credential $cred `
    -Tenant $tenant_id `
    -Subscription $subscription_id 

#Output for authentication
Write-Output "Authenticating with SPN: $($cred.UserName)"
Write-Output "Tenant ID: $tenant_id"
Write-Output "Subscription ID: $subscription_id"
Write-Output "Succesfully Logged into Azure Account..."

Get-AzContext

