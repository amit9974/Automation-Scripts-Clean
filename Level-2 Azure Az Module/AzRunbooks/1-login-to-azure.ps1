# For the Runbook use this cmd
# Get the credential stored in Azure Automation
# $cred = Get-AutomationPSCredential -Name 'spn_credential'
# $tenant_id = Get-AutomationVariable -Name 'tenant_id'
# $subscription_id = Get-AutomationVariable -Name 'subscription_id'

# For local testing only
$envFile = ".env"

if (Test-Path $envFile) {
    Get-Content $envFile | ForEach-Object {
        if ($_ -match "^\s*$" -or $_ -match "^\s*#") { return }
        $key, $value = $_ -split "=", 2
        Set-Item -Path "env:$key" -Value $value
    }
}

$ClientId     = $env:AZURE_CLIENT_ID
$TenantId     = $env:AZURE_TENANT_ID
$ClientSecret = $env:AZURE_CLIENT_SECRET
$subscription_id = "4632f4ee-298b-4e34-a8a6-98ba37108929"
$subscription_id = "4632f4ee-298b-4e34-a8a6-98ba37108929"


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


