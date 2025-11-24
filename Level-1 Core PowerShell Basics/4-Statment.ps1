<#
In PowerShell, a statement is a complete instruction that tells the shell what to do—like assigning a value, 
calling a command, or controlling program flow. Statements are the building blocks of any PowerShell script or command line.
#>

<#--------------------------------
In PowerShell, a while loop is used to repeatedly execute a block of code as long as a specified condition remains true. 
It's ideal for situations where you don't know in advance how many times the loop should run—like waiting for a file, validating input, or retrying a task.

🧪 Real-Time Example: Validating User Input
Imagine you're building a script that asks the user to enter a valid employee ID (between 1000 and 9999). You want to keep prompting until the user enters a correct value.
---------------------------------#>


# Sample code
$Num = 1
while ($Num -le 10) {
    $Num
    ++$Num
}


# If else statement
$EmpID = Read-Host "Please enter your EMP ID"
if ($EmpID -ge 20 -and $EmpID -le 25) {
    "Your access is granted... Welcome to ProjectX!"
}
else {
    "Access denied!"
}

