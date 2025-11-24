<#
Title: Automated User Onboarding, Synchronization & Licensing System using PowerShell and MySQL

Description:
A PowerShell automation tool that synchronizes user records from the onboarding database to the AD database,
ensuring real-time onboarding, duplicate prevention, and automatic license assignment.
#>

# Load MySQL .NET Connector
Add-Type -Path "C:\Program Files (x86)\MySQL\MySQL Connector NET 9.5\MySql.Data.dll"

# MySQL connection details
$server = "localhost"
$user = "root"
$password = "root"
$databaseAd = "ad_db"
$databaseOnboard = "onboarding_users"

# Infinite loop - runs every 2 minutes
while ($true) {
    try {
        # Connections
        $onbConnStr = "server=$server;user id=$user;password=$password;database=$databaseOnboard"
        $adConnStr  = "server=$server;user id=$user;password=$password;database=$databaseAd"

        $onb = New-Object MySql.Data.MySqlClient.MySqlConnection($onbConnStr)
        $ad  = New-Object MySql.Data.MySqlClient.MySqlConnection($adConnStr)
        $onb.Open()
        $ad.Open()

        Write-Host "🔍 Checking for new users... $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan

        # Step 1: Get active onboarding users not yet synced
        $cmdGet = $onb.CreateCommand()
        $cmdGet.CommandText = @"
SELECT email, username, upn_name, department, job_title, is_active
FROM posts_post
WHERE is_active = 1;
"@
        $reader = $cmdGet.ExecuteReader()
        $unsynced = @()
        while ($reader.Read()) {
            $unsynced += [PSCustomObject]@{
                email       = $reader["email"]
                username    = $reader["username"]
                upn_name    = $reader["upn_name"]
                department  = $reader["department"]
                job_title   = $reader["job_title"]
                is_active   = $reader["is_active"]
            }
        }
        $reader.Close()

        # Step 2: Sync new users to AD DB
        foreach ($user in $unsynced) {
            $insertCmd = $ad.CreateCommand()
            $insertCmd.CommandText = @"
INSERT INTO ad_users (email, username, upn_name, department, job_title, license_status, is_active)
VALUES (@e, @u, @upn, @d, @j, 0, @i)
ON DUPLICATE KEY UPDATE
username = VALUES(username), department = VALUES(department), job_title = VALUES(job_title);
"@
            # Add parameters safely
            $insertCmd.Parameters.Add("@e", [MySql.Data.MySqlClient.MySqlDbType]::VarChar).Value = $user.email
            $insertCmd.Parameters.Add("@u", [MySql.Data.MySqlClient.MySqlDbType]::VarChar).Value = $user.username
            $insertCmd.Parameters.Add("@upn", [MySql.Data.MySqlClient.MySqlDbType]::VarChar).Value = $user.upn_name
            $insertCmd.Parameters.Add("@d", [MySql.Data.MySqlClient.MySqlDbType]::VarChar).Value = $user.department
            $insertCmd.Parameters.Add("@j", [MySql.Data.MySqlClient.MySqlDbType]::VarChar).Value = $user.job_title
            $insertCmd.Parameters.Add("@i", [MySql.Data.MySqlClient.MySqlDbType]::Bit).Value = $user.is_active

            try {
                $rows = $insertCmd.ExecuteNonQuery()
                if ($rows -gt 0) {
                    Write-Host "✅ Synced '$($user.email)' successfully." -ForegroundColor Green
                }
            } catch {
                Write-Host "⚠️ Error syncing $($user.email): $($_ | Format-List *)" -ForegroundColor Yellow
            }
        }

        # Step 3: Update license status
        $licenseCmd = $ad.CreateCommand()
        $licenseCmd.CommandText = @"
UPDATE ad_users 
SET license_status = 1, synced_at = NOW() 
WHERE license_status = 0;
"@
        $rows = $licenseCmd.ExecuteNonQuery()
        if ($rows -gt 0) {
            Write-Host "🎫 License assigned to $rows new users." -ForegroundColor Magenta
        }

        # Close DB connections
        $onb.Close()
        $ad.Close()

        Write-Host "✅ Sync cycle complete. Waiting 2 minutes..." -ForegroundColor DarkCyan
    }
    catch {
        Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    }

    Start-Sleep -Seconds 5  # Wait 2 minutes before next check
}




# Checking AD User Status for W365 License Assignment
$NewlyCreatedUser = "jack@abclife.com"
# $CurrentDate = Get-Date

# Loop until all new users appear in synced AD list
while ($true) {
    $CurrentDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    # Re-import synced AD user list
    $SyncAdUsers = Import-Excel -Path "C:\Users\Amit\Desktop\Dummy_AD_Users.xlsx"
    $AdUser = $SyncAdUsers.'User Principal Name'
    $SyncAdUser = $SyncAdUsers | Where-Object { $_.'User Principal Name' -eq $NewlyCreatedUser }
    $SyncAdUser
    # Check if new user exists in synced AD list
    $unSyncedUsers = $NewlyCreatedUser | Where-Object { $_ -notin $AdUser }

    if (-not $unSyncedUsers) {
        Write-Host "✅ User '$NewlyCreatedUser' is successfully synced with AD Database. 
        Proceeding for License assignment on '$CurrentDate'!" -ForegroundColor Green
        
        # Simulate license assignment (mark True in Excel for that user)
        $UserToUpdate = $SyncAdUsers | Where-Object { $_.'User Principal Name' -eq $NewlyCreatedUser }

        if ($UserToUpdate) {
            $UserToUpdate.'License Status' = 'True'
            
        # Export updated data back to Excel
            $SyncAdUsers | Export-Excel -Path "C:\Users\Amit\Desktop\Dummy_AD_Users.xlsx" -WorksheetName 'Sheet1'
            Write-Host "🎫License assigned successfully to '$NewlyCreatedUser' on [$CurrentDate]" -ForegroundColor Cyan
        }

        else {
            Write-Host "⚠️User not found! [$CurrentDate]" -ForegroundColor Red
        }

        break
    }
     else {
        Write-Host "⏳ User '$NewlyCreatedUser' is still pending to sync with AD Database [$CurrentDate]" -ForegroundColor Yellow
        Write-Host "🔁 Retrying again in 10 seconds..." -ForegroundColor Cyan
        Start-Sleep -Seconds 10
    }
}
