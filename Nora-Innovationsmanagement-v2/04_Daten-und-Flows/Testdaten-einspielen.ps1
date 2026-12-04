<#
  Testdaten-einspielen.ps1 - synthetische Testdaten in die Liste "Innovations-Pipeline"
  ---------------------------------------------------------------------------------------
  Stand: 04.12.2026
  NUR fuer die Testumgebung des Dienstleisters bzw. eine Testliste. Nie in Produktion.

  Voraussetzungen:
    - Liste mit Innovations-Pipeline-Setup.ps1 angelegt (exakte interne Namen)
    - PnP.PowerShell, PnP-App wie im Setup-Skript
    - Objekt-ID, UPN und Anzeigename der Testpersonen A, B und C aus Entra ID
      (C ist Pflicht: UPN mit Apostroph, z. B. o'neill@<tenant>.onmicrosoft.com, Testfall SI-09)

  Beispiel:
    .\Testdaten-einspielen.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<testsite>" -ClientId "<app-id>" `
      -ObjektIdA "<guid>" -UpnA "einreicher1@<tenant>.onmicrosoft.com" -NameA "Testperson A" `
      -ObjektIdB "<guid>" -UpnB "einreicher2@<tenant>.onmicrosoft.com" -NameB "Testperson B" `
      -ObjektIdC "<guid>" -UpnC "o'neill@<tenant>.onmicrosoft.com" -NameC "Testperson C" `
      -Testumgebung

  Variante C2: mit -C2 ausfuehren. Das Skript setzt dann Ersteller (Author) und Bearbeiter (Editor)
  jedes Eintrags auf die Testperson, weil "nur eigene Elemente" nach dem Ersteller geht; sonst sehen
  A, B und C ihre Testeintraege nicht. Den Waechter-Flow F7 vorher ausschalten und danach wieder
  einschalten, sonst behandelt er jeden Testeintrag als neuen Eintrag der ausfuehrenden Person.

  Reihenfolge: Testfaelle R-01 bis R-03 und D-01 brauchen keine Testdaten; die Testdaten
  treffen diese Eingaben bewusst nicht (keine Dublettenfrage). Loeschende Tests (FL-19) zuletzt.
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
  [Parameter(Mandatory = $true)] [string]$ObjektIdC,
  [Parameter(Mandatory = $true)] [string]$UpnC,
  [string]$NameC = "Testperson C",
  [switch]$C2,
  [switch]$Testumgebung
)

$ErrorActionPreference = "Stop"
if (-not $Testumgebung) { throw "Nur mit -Testumgebung ausfuehren." }
if ($C2) {
  $f7 = Read-Host "Variante C2: Ist der Waechter-Flow F7 ausgeschaltet? (j/n)"
  if ($f7 -ne "j") { Write-Host "Abgebrochen. F7 zuerst ausschalten."; return }
}

$ersetzen = @{
  "<OID_A>" = $ObjektIdA.ToLower(); "<UPN_A>" = $UpnA.ToLower(); "<NAME_A>" = $NameA
  "<OID_B>" = $ObjektIdB.ToLower(); "<UPN_B>" = $UpnB.ToLower(); "<NAME_B>" = $NameB
  "<OID_C>" = $ObjektIdC.ToLower(); "<UPN_C>" = $UpnC.ToLower(); "<NAME_C>" = $NameC
}
if (-not $UpnC.Contains("'")) { Write-Warning "UPN von Testperson C enthaelt keinen Apostroph; Testfall SI-09 prueft dann nichts." }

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
  $werte = @{}
  foreach ($p in $z.PSObject.Properties) {
    $v = [string]$p.Value
    foreach ($k in $ersetzen.Keys) { $v = $v.Replace($k, $ersetzen[$k]) }
    if ([string]::IsNullOrWhiteSpace($v)) { continue }
    switch ($p.Name) {
      { $zahlen -contains $_ } { $werte[$p.Name] = [int]$v; break }
      "BewertetAm"             { $werte[$p.Name] = [datetime]::ParseExact($v, "yyyy-MM-dd", $null); break }
      "Erfindungspruefung"     { $werte[$p.Name] = ($v -eq "Ja"); break }
      "GeaendertNachBewertung" { $werte[$p.Name] = ($v -eq "Ja"); break }
      default                  { $werte[$p.Name] = $v }
    }
  }
  $item = Add-PnPListItem -List $ListName -Values $werte
  if ($C2 -and $werte.ContainsKey("Einreicher")) {
    # "nur eigene Elemente" richtet sich nach dem Ersteller; ohne neue Version ueberschreiben
    Set-PnPListItem -List $ListName -Identity $item.Id -UpdateType UpdateOverwriteVersion `
      -Values @{ Author = $werte["Einreicher"]; Editor = $werte["Einreicher"] } | Out-Null
  }
  $n++
}
Write-Host "$n Testeintraege angelegt." -ForegroundColor Green
if ($C2) { Write-Host "Variante C2: Waechter-Flow F7 jetzt wieder einschalten." -ForegroundColor Yellow }
