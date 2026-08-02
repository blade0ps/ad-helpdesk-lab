# New-LabUsers.ps1
# Creates the lab user accounts listed in users.csv.
# Run on DC01 in an elevated PowerShell window:  .\New-LabUsers.ps1
# Every account gets the default lab password and is set to change it at
# first logon. Accounts that already exist are skipped so the script is safe
# to re-run.

Import-Module ActiveDirectory

$CsvPath = Join-Path $PSScriptRoot "users.csv"
$DefaultPassword = ConvertTo-SecureString "LabUser123!" -AsPlainText -Force

$Created = 0
$Skipped = 0

$Rows = Import-Csv $CsvPath

foreach ($Row in $Rows) {
    $Filter = "SamAccountName -eq '$($Row.UserName)'"
    if (Get-ADUser -Filter $Filter) {
        Write-Host "SKIP   $($Row.UserName) (already exists)"
        $Skipped++
        continue
    }

    New-ADUser -Name "$($Row.FirstName) $($Row.LastName)" `
        -SamAccountName $Row.UserName `
        -GivenName $Row.FirstName `
        -Surname $Row.LastName `
        -DisplayName "$($Row.FirstName) $($Row.LastName)" `
        -Path $Row.OU `
        -AccountPassword $DefaultPassword `
        -ChangePasswordAtLogon $true `
        -Enabled $true `
        -Description "Lab account created by New-LabUsers.ps1"

    Write-Host "CREATE $($Row.UserName) -> $($Row.OU)"
    $Created++
}

Write-Host ""
Write-Host "Done. Created: $Created  Skipped: $Skipped"