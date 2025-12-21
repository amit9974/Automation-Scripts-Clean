
# Checking AD User Status for W365 License Assignment
$NewlyCreatedUser = "sk@abclife.com"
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