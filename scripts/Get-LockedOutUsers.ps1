# Get-LockedOutUsers.ps1
# Reports every account in the domain that is currently locked out.
# Run on DC01 in an elevated PowerShell window:  .\Get-LockedOutUsers.ps1
# Optional: pass -Export to also write the report to a CSV file.

param(
    [switch]$Export
)

Import-Module ActiveDirectory

$Locked = Get-ADUser -Filter * -Properties LockedOut |
    Where-Object { $_.LockedOut -eq $true } |
    Select-Object Name, SamAccountName, DistinguishedName, Enabled

if (-not $Locked) {
    Write-Host "No locked-out accounts right now."
    return
}

$Locked | Format-Table -AutoSize

if ($Export) {
    $Path = Join-Path $PSScriptRoot "locked-out-users.csv"
    $Locked | Export-Csv -Path $Path -NoTypeInformation
    Write-Host "Report exported to $Path"
}