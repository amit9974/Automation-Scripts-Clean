
<#-------------------------------
Definition:
An array is a group of values stored in one variable. Think of it like a container that holds multiple items.
 -------------------------------#>

$CourseVideos = 'Fundamental', 'Installation','Deployment'
$CourseVideos

$CourseNumber = 1,2,3
$CourseNumber

$CourseVideos_1=@(
    'Fundamental'
    'Installation'
    'Deployment'
)

$CourseVideos_1

#Accessing value by indexing
$CourseVideos_1[2]

#Updating value
$CourseVideos_1[2]='Tutorial'


#Hash table or Key Value Pair
$ServersName=@{
    Development='Win2026'
    Testing='Win2022'
    Production="Win2019"
}
$ServersName.Add('QA','Win2016')
$ServersName.Remove('Testing')

#Get list of all servers
$ServersName

#Access server name by value
$ServersName.Development


