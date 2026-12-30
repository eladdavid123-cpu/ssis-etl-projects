# Builds data<yyyymmdd>.zip from the sample files, as the source system would deliver it.
param(
    [string]$Destination = 'C:\Staging\SharingFolder',
    [datetime]$Date = (Get-Date)
)
$stamp = $Date.ToString('yyyyMMdd')
$temp = Join-Path $env:TEMP "data$stamp"
if (Test-Path $temp) { Remove-Item $temp -Recurse -Force }
New-Item -ItemType Directory -Force $temp, $Destination | Out-Null
Get-ChildItem "$PSScriptRoot\*" -Include *.csv, *.txt | ForEach-Object {
    Copy-Item $_.FullName (Join-Path $temp ($_.BaseName + $stamp + $_.Extension))
}
$zip = Join-Path $Destination "data$stamp.zip"
Compress-Archive -Path $temp -DestinationPath $zip -Force
Remove-Item $temp -Recurse -Force
Write-Output "Created $zip"
