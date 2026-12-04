<#
  Testdaten-einspielen.ps1 - synthetische Testdaten in die Liste "Innovations-Pipeline"
  ---------------------------------------------------------------------------------------
  Stand: 04.12.2026
  NUR fuer die Testumgebung des Dienstleisters bzw. eine Testliste. Nie in Produktion.

  Voraussetzungen:
    - Liste mit Innovations-Pipeline-Setup.ps1 angelegt (exakte interne Namen)
    - PnP.PowerShell, PnP-App wie im Setup-Skript
    - Objekt-ID, UPN und Anzeigename der Testpersonen A und B aus Entra ID (C optional, z. B. mit Apostroph im UPN)

  Beispiel:
    .\Testdaten-einspielen.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<testsite>" -ClientId "<app-id>" `
      -ObjektIdA "<guid>" -UpnA "einreicher1@<tenant>.onmicrosoft.com" -NameA "Testperson A" `
      -ObjektIdB "<guid>" -UpnB "einreicher2@<tenant>.onmicrosoft.com" -NameB "Testperson B" `
      -Testumgebung
#>

param(
  [Parameter(Mandatory = $true)] [string]$SiteUrl,
  [Parameter(Mandatory = $true)] [string]$ClientId,
  [string]$ListName = "Innovations-Pipeline",
  [string]$CsvPath = (Join-Path $PSScriptRoot "Testdaten-Innovations-Pipeline.csv"),
  [Parameter(Mandatory = $true)] [string]$ObjektIdA,
  [Parameter(Mandatory = $true)] [string]$UpnA,
  [string]$NameA = "Testperson A",
  [Parameter(Mandatory = $true)] [string]$ObjektIdB,
  [Parameter(Mandatory = $true)] [string]$UpnB,
  [string]$NameB = "Testperson B",
  [string]$ObjektIdC,
  [string]$UpnC,
  [string]$NameC = "Testperson C",
  [switch]$Testumgebung
)

$ErrorActionPreference = "Stop"
if (-not $Testumgebung) { throw "Nur mit -Testumgebung ausfuehren." }

$ersetzen = @{
  "<OID_A>" = $ObjektIdA.ToLower(); "<UPN_A>" = $UpnA.ToLower(); "<NAME_A>" = $NameA
  "<OID_B>" = $ObjektIdB.ToLower(); "<UPN_B>" = $UpnB.ToLower(); "<NAME_B>" = $NameB
}
$mitC = [bool]($ObjektIdC -and $UpnC)
if ($mitC) { $ersetzen["<OID_C>"] = $ObjektIdC.ToLower(); $ersetzen["<UPN_C>"] = $UpnC.ToLower(); $ersetzen["<NAME_C>"] = $NameC }

$zahlen = @("GremiumNeuartigkeit", "GremiumWert", "GremiumMachbarkeit")

Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive

$vorhanden = (Get-PnPListItem -List $ListName -PageSize 10 | Measure-Object).Count
if ($vorhanden -gt 0) {
  $antwort = Read-Host "Die Liste enthaelt bereits $vorhanden Eintraege. Trotzdem ergaenzen? (j/n)"
  if ($antwort -ne "j") { Write-Host "Abgebrochen."; return }
}

$zeilen = Import-Csv -Path $CsvPath -Delimiter ";" -Encoding UTF8
$n = 0
foreach ($z in $zeilen) {
  if ($z.EinreicherId -eq "<OID_C>" -and -not $mitC) { continue }
  $werte = @{}
  foreach ($p in $z.PSObject.Properties) {
    $v = [string]$p.Value
    foreach ($k in $ersetzen.Keys) { $v = $v.Replace($k, $ersetzen[$k]) }
    if ([string]::IsNullOrWhiteSpace($v)) { continue }
    switch ($p.Name) {
      { $zahlen -contains $_ } { $werte[$p.Name] = [int]$v; break }
      "BewertetAm"             { $werte[$p.Name] = [datetime]::ParseExact($v, "yyyy-MM-dd", $null); break }
      "Erfindungspruefung"     { $werte[$p.Name] = ($v -eq "Ja"); break }
      default                  { $werte[$p.Name] = $v }
    }
  }
  Add-PnPListItem -List $ListName -Values $werte | Out-Null
  $n++
}
Write-Host "$n Testeintraege angelegt." -ForegroundColor Green
