
<#-------------------------------
Definition: 
A variable is a container for storing data like numbers, text, arrays, or even the output of commands.
 -------------------------------#>


$Name="Amit"
$Age=26

"The name of boy is " +  $Name 
"And her age is " +  $Age

$Fruits=('Apple','Banana','Orange')
$Courses='AWS','Java','Azure'

$Course_1=@(
    'Powershell'
    'Java'
    'Python'
)

$Course_1
$Courses.GetType()

$Fruits.GetType()
$Age.GetType()

$ModuleInfo=@(
    'Az.Accounts'
    'Az.Compute'
    'Az.VirtualDesktop'
)

#Update Variable Value
$ModuleInfo
$ModuleInfo[0] = 'AzureAutomation'
$ModuleInfo[1]

#Access Value of List
$Fruits[1]