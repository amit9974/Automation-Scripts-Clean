
#For Loop
$names = @(
    'Amit', 'Neha', 'Ravi', 'Priya', 'Karan', 'Sneha', 'Vikram', 'Anjali', 'Rahul', 'Pooja',
    'Suresh', 'Meena', 'Arjun', 'Divya', 'Manish', 'Kavita', 'Nikhil', 'Ritika', 'Deepak', 'Swati',
    'Raj', 'Isha', 'Tushar', 'Naina', 'Harsh', 'Simran', 'Varun', 'Payal', 'Abhishek', 'Jyoti',
    'Sanjay', 'Tanvi', 'Mohit', 'Ayesha', 'Yash', 'Preeti', 'Rohit', 'Shreya', 'Ankit', 'Komal',
    'Vivek', 'Namrata', 'Aditya', 'Bhavna', 'Akash', 'Lavanya', 'Dhruv', 'Radhika', 'Kunal', 'Tanya'
)

$found= $false
$searchName = "Amit"
foreach ($name in $names) {
    if ($name -eq $searchName) {
        Write-Host "Wow we found that person: '$($name)'"
        $found = $true
    }
}

if (-not $found) {
    Write-Host "Sorry we didn't find that person: '$($searchName)' in this list. Please try another list."
}


# Real-Time Example: Validating User Input
$valid = $false
while (-not $valid) {
    $empID = Read-Host "Enter your EMP ID (1000-9999)"
    
    if ($empID -match '^\d{4}$' -and [int]$empID -ge 1000 -and [int]$empID -le 9999) {
        Write-Host "✅Valid ID received: $empID"
        $valid = $true
    } else {
        Write-Host "❌Invalid ID. Please try again."
    }
}


# Checking Internet Access
while (-not (Test-Connection -ComputerName "8.8.8.8" -Quiet)) {
    Write-Host "No Internet. Retrying in 5 seconds.."
    Start-Sleep -Seconds 5
}
Write-Host "Internet Connection Restored..."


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

