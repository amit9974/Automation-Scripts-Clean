<#-------------------------------
Definition:
In PowerShell, an object is a structured unit that represents data and behavior. 
It contains properties (data fields) and methods (actions) and is used to model real-world entities like files, processes, or custom data structures
 -------------------------------#>

# Custom Objects
$CourseList=[PSCustomObject]@{
    Id = 1
    Name='Azure PowerShell'
    Price=27999
    Rating=4.9
}

$CourseList

# Now define multiple courses list
$UpdatedListCourse=@(
    [PSCustomObject]@{
        ID=1
        Name='Java'
        Price=8999
    },
    [PSCustomObject]@{
        ID=2
        Name='Python'
        Price=10999
    },
    [PSCustomObject]@{
        ID=3
        Name='Data Science'
        Price=28999
    }

)

$UpdatedListCourse[1]
