#Requires -Version 5.1
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
Creates the 36 planned child OUs beneath eight existing lab root OUs.
.DESCRIPTION
Public-safe parameterized adaptation of the lab-tested CR-013 script.
Run only on your own authorized Windows Server 2022 Hyper-V domain controller.
Requires explicit -Apply. Does not create root OUs, change existing OUs,
move objects, grant access, or delete anything. Stops on errors; completed
creates remain. Review the design and backup before applying.
.EXAMPLE
.\New-AstraOUStructure.ps1 -ExpectedComputerName LAB-DC01 -ExpectedDomain ad.astra.example.test -Apply
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ExpectedComputerName,
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ExpectedDomain,
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
if (-not $Apply) { throw 'Review the source and supply -Apply only in an authorized lab.' }

$OS = Get-CimInstance Win32_OperatingSystem
$Computer = Get-CimInstance Win32_ComputerSystem
if ($env:COMPUTERNAME -ne $ExpectedComputerName -or
    $OS.ProductType -ne 2 -or $OS.BuildNumber -ne '20348' -or
    $Computer.Manufacturer -ne 'Microsoft Corporation' -or
    $Computer.Model -ne 'Virtual Machine' -or
    $Computer.Domain -ne $ExpectedDomain) {
    throw 'Safety check failed: incorrect execution environment.'
}

Import-Module ActiveDirectory
$Server = "$ExpectedComputerName.$ExpectedDomain"
$Domain = Get-ADDomain -Server $Server
if ($Domain.DNSRoot -ne $ExpectedDomain) {
    throw 'Incorrect Active Directory domain.'
}
$DomainDN = $Domain.DistinguishedName

$Structure = [ordered]@{
    'OU=Accounts' = @('Executive','Finance','Human Resources','Operations','Digital and Technology')
    'OU=Digital and Technology,OU=Accounts' = @('Cloud Engineering','Cyber Security','End User Computing','Infrastructure','Network Engineering','Service Desk')
    'OU=Administration' = @('Privileged Accounts','Delegated Administrators','Service Accounts')
    'OU=Cloud Identity' = @('Cloud Pilot Users','Cloud Pilot Groups')
    'OU=Devices' = @('Desktops','Laptops','Pilot Devices','Build and Staging')
    'OU=Disabled Accounts' = @('Disabled Users','Retired Computers')
    'OU=Groups' = @('Role-Based Access','Resource Access','Application Access','Remote Access','GPO Assignment','Distribution Groups')
    'OU=Servers' = @('File and Storage','Application Servers','Management Servers','Identity Synchronisation','Monitoring and Backup')
    'OU=Testing and Development' = @('Test Users','Test Computers','Test Groups')
}

foreach ($Root in $Structure.Keys | Where-Object { $_ -notmatch ',' }) {
    Get-ADOrganizationalUnit -Identity "$Root,$DomainDN" -Server $Server | Out-Null
}

$Created = 0
$Skipped = 0
foreach ($Entry in $Structure.GetEnumerator()) {
    $ParentDN = "$($Entry.Key),$DomainDN"
    foreach ($Name in $Entry.Value) {
        $Existing = Get-ADOrganizationalUnit -Filter * -SearchBase $ParentDN -SearchScope OneLevel -Server $Server |
            Where-Object { $_.Name -eq $Name }
        if ($Existing) {
            Write-Host "EXISTS: $Name" -ForegroundColor Yellow
            $Skipped++
        } else {
            New-ADOrganizationalUnit -Name $Name -Path $ParentDN -ProtectedFromAccidentalDeletion $true -Server $Server
            Write-Host "CREATED: $Name" -ForegroundColor Green
            $Created++
        }
    }
}

Write-Host "`nASTRA-CR-013 Deployment Summary" -ForegroundColor Cyan
Write-Host "Created: $Created"
Write-Host "Skipped: $Skipped"
