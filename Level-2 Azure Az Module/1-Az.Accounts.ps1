<#Login, context#>

# For the Runbook use this cmd
# Get the credential stored in Azure Automation
# $cred = Get-AutomationPSCredential -Name 'spn_credential'
# $tenant_id = Get-AutomationVariable -Name 'tenant_id'
# $subscription_id = Get-AutomationVariable -Name 'subscription_id'

# For local testing only
$envFile = ".env"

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



# ⭐⭐⭐ 10 Real-Time Use Cases of Az.Accounts Module

# 1️⃣ Login to Azure (Interactive Login)
# 👉 Real use: Start AVD deployment, manage VMs, run scripts.
# Used daily by engineers before running any PowerShell automation.
Connect-AzAccount



# 2️⃣ Login with Service Principal (Automation / DevOps)
# 👉 Real use: AVD autoscaling, FSLogix cleanup, monthly reporting, backup jobs.
# Used in Azure Automation Runbooks, DevOps pipelines, and scripts.
Connect-AzAccount -ServicePrincipal `
 -Tenant $tenantId `
 -ApplicationId $appId `
 -CertificateThumbprint $certThumb



# 3️⃣ Check Current Azure Logged-In Account
# 👉 Real use: Avoid accidental changes in wrong subscription. 
# Helpful when working with multiple accounts.
Get-AzContext



# 4️⃣ Switch Subscription
# 👉 Real use: Switch between Development → Testing → Production environments.
# When you manage multiple customer environments.
Set-AzContext -Subscription "Prod-Subscription"


# 5️⃣ List All Subscriptions (For Global Admin / MSP)
# 👉 Real use: MSP engineers managing 10–15 client subscriptions.
# Confirm what subscriptions your identity has access to.
Get-AzSubscription


# 6️⃣ Set Default Azure Tenant
# 👉 Real use: AVD deployments inside customer tenant using partner tenant.
# Needed when working with multi-tenant environments.
Set-AzDefault -TenantId "xxxxx-xxxx-xxxx"


# 7️⃣ Store Azure Credentials for Automation
# 👉 Real use: AVD host pool autoscaling, session cleanup, W365 admin automation.
# Used in Azure Automation Runbooks.
$cred = Get-AutomationPSCredential -Name "servicePrincipalCred"
Connect-AzAccount -ServicePrincipal -Credential $cred -TenantId $tenant


# 8️⃣ Disconnect Azure Account (Security Best Practice)
# 👉 Real use: When running admin scripts on a jump server.
# After running automation scripts on shared systems.
Disconnect-AzAccount


# 9️⃣ Validate Authentication (Prevent Script Failures)
# 👉 Real use: PowerShell scripts fail if token expired → this prevents it.
# Check if session has expired.
if (-not (Get-AzContext)) {
    Connect-AzAccount
}


# 🔟 Remove Old Cached Context (Fix Account Issues)
# 👉 Real use: Fix “Multiple Azure accounts detected” or login conflicts.
# Some login issues happen because of stored cached tokens.
Clear-AzContext -Force
