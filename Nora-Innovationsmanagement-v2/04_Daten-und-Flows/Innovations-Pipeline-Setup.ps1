<#
  Innovations-Pipeline v2 - SharePoint-Liste und Wissensbibliothek fuer Nora
  ---------------------------------------------------------------------------
  Stand: 04.12.2026 - Quelle der Spaltendefinitionen: Datenmodell.md (Version 2.0)

  Legt an bzw. ergaenzt (idempotent, vorhandene Spalten werden nicht veraendert):
    - Liste "Innovations-Pipeline" mit allen Spalten in exakten internen Namen
    - Versionsverlauf (50 Hauptversionen), Anlagen aus, Indizes auf EinreicherId und Status
    - Ansichten "Zu bewerten" und "Rueckmeldung fehlt", Standardansicht ohne StatusVorPause
    - Dokumentbibliothek "Nora-Wissen" fuer die Wissensquelle
  Optional:
    -SetPermissions          Berechtigungen nach Datenmodell.md, Abschnitt 5 (Vererbung wird unterbrochen!)
    -ItemLevelPermissions    nur fuer Variante C2: Elementebene-Berechtigungen (nur eigene lesen/bearbeiten)

  Voraussetzungen:
    PowerShell 7.4 oder neuer, Modul PnP.PowerShell (Install-Module PnP.PowerShell -Scope CurrentUser)
    Eigene Entra-App fuer PnP (einmalig, delegierte Rechte, nur eigener Tenant):
      Register-PnPEntraIDAppForInteractiveLogin -ApplicationName "PnP-Nora-Setup" `
        -Tenant "<tenant>.onmicrosoft.com" -SharePointDelegatePermissions "AllSites.Manage" `
        -SignInAudience "AzureADMyOrg"
      Die ausgegebene Application (client) ID als -ClientId verwenden. Bestehende PnP-App des
      Tenants ist ebenso geeignet, wenn sie AllSites.Manage (delegiert) besitzt.
    Ausfuehrende Person: Websitebesitzer der Ziel-Site

  Wichtig:
    Die Liste immer mit diesem Skript anlegen, nie von Hand nachbauen. Nur so stimmen die internen
    Spaltennamen, auf die Flows und Data-Source-Umgebungsvariablen zugreifen.
    Auswahlwerte sind zeichengleich mit Datenmodell.md, Flows und Prompts (inkl. Umlaute).
    Datei ist UTF-8 mit BOM, damit Umlaute auch in Windows PowerShell korrekt gelesen werden.

  Beispiel:
    .\Innovations-Pipeline-Setup.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<site>" -ClientId "<app-id>"

    .\Innovations-Pipeline-Setup.ps1 -SiteUrl "..." -ClientId "..." -SetPermissions `
        -DienstkontoUpn "svc-nora@<tenant>.onmicrosoft.com" `
        -GremiumLogin "c:0t.c|tenant|<objectId-Gremiumsgruppe>" `
        -IdeenmanagementLogin "c:0t.c|tenant|<objectId-Ideenmanagementgruppe>"
#>

param(
  [Parameter(Mandatory = $true)] [string]$SiteUrl,
  [Parameter(Mandatory = $true)] [string]$ClientId,
  [string]$ListName = "Innovations-Pipeline",
  [string]$WissenName = "Nora-Wissen",
  [switch]$SetPermissions,
  [string]$DienstkontoUpn,
  [string]$GremiumLogin,
  [string]$IdeenmanagementLogin,
  [switch]$ItemLevelPermissions
)

$ErrorActionPreference = "Stop"

Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive

# --- Liste ---------------------------------------------------------------------------------
$list = Get-PnPList -Identity $ListName -ErrorAction SilentlyContinue
if (-not $list) {
  New-PnPList -Title $ListName -Template GenericList | Out-Null
  Write-Host "Liste '$ListName' angelegt." -ForegroundColor Green
} else {
  Write-Host "Liste '$ListName' existiert - fehlende Spalten werden ergaenzt." -ForegroundColor Yellow
}
Set-PnPField -List $ListName -Identity "Title" -Values @{ Title = "Titel" } | Out-Null
Set-PnPList -Identity $ListName -EnableVersioning $true -MajorVersions 50 -EnableAttachments $false | Out-Null

# --- Hilfsfunktionen -----------------------------------------------------------------------
function ConvertTo-XmlText([string]$s) { return [System.Security.SecurityElement]::Escape($s) }

function Add-FieldXmlIfMissing {
  param([string]$Internal, [string]$Xml)
  $existing = Get-PnPField -List $ListName -Identity $Internal -ErrorAction SilentlyContinue
  if ($existing) { Write-Host "  . $Internal existiert bereits."; return }
  Add-PnPFieldFromXml -List $ListName -FieldXml $Xml | Out-Null
  Write-Host "  + $Internal angelegt." -ForegroundColor Green
}

function Get-ChoiceXml {
  param([string]$Internal, [string]$Display, [string[]]$Choices, [string]$Default = "")
  $c = ($Choices | ForEach-Object { "<CHOICE>$(ConvertTo-XmlText $_)</CHOICE>" }) -join ""
  $d = if ($Default) { "<Default>$(ConvertTo-XmlText $Default)</Default>" } else { "" }
  return "<Field Type=`"Choice`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" Format=`"Dropdown`" FillInChoice=`"FALSE`">$d<CHOICES>$c</CHOICES></Field>"
}
function Get-TextXml([string]$Internal, [string]$Display, [int]$Max = 255) {
  return "<Field Type=`"Text`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" MaxLength=`"$Max`" />"
}
function Get-NoteXml([string]$Internal, [string]$Display) {
  return "<Field Type=`"Note`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" NumLines=`"6`" RichText=`"FALSE`" AppendOnly=`"FALSE`" />"
}
function Get-NumberXml([string]$Internal, [string]$Display) {
  return "<Field Type=`"Number`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" Min=`"1`" Max=`"5`" Decimals=`"0`" />"
}
function Get-DateXml([string]$Internal, [string]$Display) {
  return "<Field Type=`"DateTime`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" Format=`"DateOnly`" />"
}
function Get-BoolXml([string]$Internal, [string]$Display) {
  return "<Field Type=`"Boolean`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`"><Default>0</Default></Field>"
}

# --- Spalten (Reihenfolge wie Datenmodell.md, Abschnitt 2) -----------------------------------
# Fachliche Pflichtfelder setzen die Flows durch. In SharePoint ist nur "Titel" Pflicht, weil
# "Update item" sonst bei jeder Aenderung alle Pflichtfelder neu verlangt.
Write-Host "Spalten:"
# 2.1 Inhalt der Idee
Add-FieldXmlIfMissing "Typ"              (Get-ChoiceXml "Typ" "Typ" @("Idee","UseCase") "Idee")
Add-FieldXmlIfMissing "Kurzbeschreibung" (Get-NoteXml "Kurzbeschreibung" "Kurzbeschreibung")
Add-FieldXmlIfMissing "Inhalt"           (Get-NoteXml "Inhalt" "Inhalt")
Add-FieldXmlIfMissing "Bereich"          (Get-TextXml "Bereich" "Bereich")
Add-FieldXmlIfMissing "Quelle"           (Get-ChoiceXml "Quelle" "Quelle" @("Schnellerfassung","Ideenfindung","Ausarbeitung","Prozess-Scan","Business Case") "Schnellerfassung")
Add-FieldXmlIfMissing "Workshop"         (Get-TextXml "Workshop" "Workshop")
# 2.2 KI-Ersteinschaetzung
Add-FieldXmlIfMissing "KIBezug"          (Get-ChoiceXml "KIBezug" "KI-Bezug" @("KI","Automation","Hybrid","Keiner","Offen") "Offen")
Add-FieldXmlIfMissing "KIBegruendung"    (Get-NoteXml "KIBegruendung" "KI-Bezug Begründung")
Add-FieldXmlIfMissing "Umsetzungsklasse" (Get-ChoiceXml "Umsetzungsklasse" "Umsetzungsklasse" @("Quick Win","Pilot","Strategisch"))
Add-FieldXmlIfMissing "Nutzenindikation" (Get-ChoiceXml "Nutzenindikation" "Nutzenindikation" @("gering","mittel","hoch"))
Add-FieldXmlIfMissing "BusinessCase"     (Get-NoteXml "BusinessCase" "Business-Case-Ergebnis")
Add-FieldXmlIfMissing "Empfehlung"       (Get-ChoiceXml "Empfehlung" "Empfehlung" @("Umsetzen","Pilotieren","Vertiefen","Verwerfen"))
# 2.3 Prozess und Rueckmeldung
Add-FieldXmlIfMissing "Status"           (Get-ChoiceXml "Status" "Status" @("Eingereicht","In Prüfung","In Bearbeitung","Pilot","Umgesetzt","Pausiert","Zurückgezogen","Nicht weiterverfolgt") "Eingereicht")
Add-FieldXmlIfMissing "StatusVorPause"   (Get-TextXml "StatusVorPause" "Status vor Pause")
Add-FieldXmlIfMissing "Verantwortlicher" (Get-TextXml "Verantwortlicher" "Verantwortlich")
Add-FieldXmlIfMissing "NaechsterSchritt" (Get-NoteXml "NaechsterSchritt" "Nächster Schritt")
Add-FieldXmlIfMissing "Rueckmeldung"     (Get-NoteXml "Rueckmeldung" "Rückmeldung")
# 2.4 Bewertung durch das Gremium
Add-FieldXmlIfMissing "Innovationseinstufung" (Get-ChoiceXml "Innovationseinstufung" "Innovationseinstufung" @("offen","bestätigt","nicht bestätigt") "offen")
Add-FieldXmlIfMissing "GremiumNeuartigkeit"   (Get-NumberXml "GremiumNeuartigkeit" "Bewertung Neuartigkeit")
Add-FieldXmlIfMissing "GremiumWert"           (Get-NumberXml "GremiumWert" "Bewertung Wert")
Add-FieldXmlIfMissing "GremiumMachbarkeit"    (Get-NumberXml "GremiumMachbarkeit" "Bewertung Machbarkeit")
Add-FieldXmlIfMissing "BewertetAm"            (Get-DateXml "BewertetAm" "Bewertet am")
Add-FieldXmlIfMissing "Erfindungspruefung"    (Get-BoolXml "Erfindungspruefung" "Erfindungsprüfung")
# 2.5 Identitaet (EinreicherId = Eigentuemerschluessel, Entra-Objekt-ID; Einreicher = UPN nur zur Kontaktaufnahme)
Add-FieldXmlIfMissing "EinreicherId"     (Get-TextXml "EinreicherId" "Einreicher-ID" 36)
Add-FieldXmlIfMissing "Einreicher"       (Get-TextXml "Einreicher" "Einreicher")
Add-FieldXmlIfMissing "EinreicherName"   (Get-TextXml "EinreicherName" "Einreicher Name")

# --- Indizes ---------------------------------------------------------------------------------
Set-PnPField -List $ListName -Identity "EinreicherId" -Values @{ Indexed = $true } | Out-Null
Set-PnPField -List $ListName -Identity "Status"       -Values @{ Indexed = $true } | Out-Null
Write-Host "Indizes auf EinreicherId und Status gesetzt."

# --- Ansichten -------------------------------------------------------------------------------
$defaultView = Get-PnPView -List $ListName | Where-Object { $_.DefaultView }
$alleFelder = @("LinkTitle","Typ","Status","Innovationseinstufung","KIBezug","Kurzbeschreibung","Bereich","Quelle",
                "Umsetzungsklasse","Nutzenindikation","Empfehlung","Verantwortlicher","NaechsterSchritt","Rueckmeldung",
                "GremiumNeuartigkeit","GremiumWert","GremiumMachbarkeit","BewertetAm","Erfindungspruefung",
                "Einreicher","EinreicherName","Created","Modified")
Set-PnPView -List $ListName -Identity $defaultView.Id -Fields $alleFelder | Out-Null

if (-not (Get-PnPView -List $ListName -Identity "Zu bewerten" -ErrorAction SilentlyContinue)) {
  $q = "<Where><And><Eq><FieldRef Name='Innovationseinstufung'/><Value Type='Choice'>offen</Value></Eq><Neq><FieldRef Name='Status'/><Value Type='Choice'>Zurückgezogen</Value></Neq></And></Where><OrderBy><FieldRef Name='Created' Ascending='TRUE'/></OrderBy>"
  # Bewusst ohne Einreicher-Spalten: bewertet wird die Idee, nicht die Person.
  Add-PnPView -List $ListName -Title "Zu bewerten" -Query $q -Fields @("LinkTitle","Typ","KIBezug","Kurzbeschreibung","Umsetzungsklasse","Nutzenindikation","Status","Bereich","Created") | Out-Null
  Write-Host "  + Ansicht 'Zu bewerten' angelegt." -ForegroundColor Green
}
if (-not (Get-PnPView -List $ListName -Identity "Rückmeldung fehlt" -ErrorAction SilentlyContinue)) {
  $q = "<Where><And><Or><Eq><FieldRef Name='Status'/><Value Type='Choice'>Nicht weiterverfolgt</Value></Eq><Eq><FieldRef Name='Innovationseinstufung'/><Value Type='Choice'>nicht bestätigt</Value></Eq></Or><IsNull><FieldRef Name='Rueckmeldung'/></IsNull></And></Where>"
  Add-PnPView -List $ListName -Title "Rückmeldung fehlt" -Query $q -Fields @("LinkTitle","Status","Innovationseinstufung","Rueckmeldung","Modified") | Out-Null
  Write-Host "  + Ansicht 'Rückmeldung fehlt' angelegt." -ForegroundColor Green
}

# --- Wissensbibliothek -----------------------------------------------------------------------
if (-not (Get-PnPList -Identity $WissenName -ErrorAction SilentlyContinue)) {
  New-PnPList -Title $WissenName -Template DocumentLibrary | Out-Null
  Write-Host "Bibliothek '$WissenName' angelegt." -ForegroundColor Green
}

# --- Variante C2: Elementebene-Berechtigungen ------------------------------------------------
if ($ItemLevelPermissions) {
  # 2 = nur eigene Elemente lesen / nur eigene Elemente erstellen und bearbeiten
  Set-PnPList -Identity $ListName -ReadSecurity 2 -WriteSecurity 2 | Out-Null
  Write-Host "Elementebene-Berechtigungen gesetzt (Variante C2)." -ForegroundColor Yellow
}

# --- Optionale Berechtigungen (Datenmodell.md, Abschnitt 5) ----------------------------------
if ($SetPermissions) {
  if (-not $DienstkontoUpn -or -not $GremiumLogin -or -not $IdeenmanagementLogin) {
    throw "Fuer -SetPermissions werden -DienstkontoUpn, -GremiumLogin und -IdeenmanagementLogin benoetigt."
  }
  Write-Host "Berechtigungen: Vererbung der Liste wird unterbrochen (Besitzer der Site behalten Vollzugriff)." -ForegroundColor Yellow
  $contribute = Get-PnPRoleDefinition | Where-Object { $_.RoleTypeKind -eq "Contributor" }
  $rolle = "Nora Bewerten"
  if (-not (Get-PnPRoleDefinition -Identity $rolle -ErrorAction SilentlyContinue)) {
    Add-PnPRoleDefinition -RoleName $rolle -Clone $contribute -Exclude DeleteListItems, DeleteVersions -Description "Elemente anzeigen und bearbeiten, nicht loeschen (Nora-Gremium)" | Out-Null
  }
  Set-PnPList -Identity $ListName -BreakRoleInheritance -CopyRoleAssignments:$false | Out-Null
  $owners = Get-PnPGroup -AssociatedOwnerGroup
  Set-PnPListPermission -Identity $ListName -Group $owners -AddRole (Get-PnPRoleDefinition | Where-Object { $_.RoleTypeKind -eq "Administrator" }).Name
  Set-PnPListPermission -Identity $ListName -User $DienstkontoUpn       -AddRole $contribute.Name
  Set-PnPListPermission -Identity $ListName -User $IdeenmanagementLogin -AddRole $contribute.Name
  Set-PnPListPermission -Identity $ListName -User $GremiumLogin         -AddRole $rolle
  Write-Host "Berechtigungen gesetzt. Bitte in den Listeneinstellungen pruefen." -ForegroundColor Green
}

Write-Host "`nFertig. Liste '$ListName' (v2) ist bereit. Naechster Schritt: Umgebungsvariablen SharePointSite und PipelineListe setzen." -ForegroundColor Cyan
