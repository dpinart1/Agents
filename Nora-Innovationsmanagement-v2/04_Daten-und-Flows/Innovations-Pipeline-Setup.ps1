<#
  Innovations-Pipeline v2 - SharePoint-Liste und Wissensbibliothek fuer Nora
  ---------------------------------------------------------------------------
  Stand: 05.12.2026 - Quelle der Spaltendefinitionen: Datenmodell.md (Version 2.0)

  Legt an bzw. ergaenzt (idempotent, vorhandene Spalten werden nicht veraendert):
    - Liste "Innovations-Pipeline" mit allen Spalten in exakten internen Namen
    - Versionsverlauf (500 Hauptversionen), Anlagen aus, Indizes auf EinreicherId und Status
    - Standardansicht "Alle Einträge" (ohne StatusVorher und technische Spalten), Ansichten "Zu sichten", "Zu bewerten",
      "Rückmeldung fehlt" und "Geändert nach Bewertung"; vorhandene Ansichten werden auf Filter
      und Spalten dieses Skripts gesetzt
    - Listenvalidierung: Rückmeldung Pflicht bei "Nicht weiterverfolgt" oder "nicht bestätigt"
    - Dokumentbibliothek "Nora-Wissen" fuer die Wissensquelle
  Optional:
    -SetPermissions          Berechtigungen nach Datenmodell.md, Abschnitt 5 (Vererbung wird unterbrochen!)
    -ItemLevelPermissions    nur fuer Variante C2: Elementebene-Berechtigungen (nur eigene lesen/bearbeiten).
                             Mit -SetPermissions erhalten Gremium, Ideenmanagement und Dienstkonto zusaetzlich
                             "Override List Behaviors", Mitarbeitende (-MitarbeitendeLogin) die Stufe "Nora Mitwirken"
    -NoCrawl                 Liste aus Suche und Microsoft-365-Copilot-Grounding nehmen (Entscheidung E-19)
    -OhneValidierung         Listenvalidierung nicht setzen (nur nach Entscheidung des Auftraggebers)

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
    Bestand aus einem frueheren Testlauf mit Spalte "StatusVorPause": Spalte von Hand loeschen,
    Skript erneut ausfuehren (StatusVorher wird angelegt).

  Beispiel:
    .\Innovations-Pipeline-Setup.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<site>" -ClientId "<app-id>"

    .\Innovations-Pipeline-Setup.ps1 -SiteUrl "..." -ClientId "..." -SetPermissions `
        -DienstkontoUpn "svc-nora@<tenant>.onmicrosoft.com" `
        -GremiumLogin "c:0t.c|tenant|<objectId-Gremiumsgruppe>" `
        -IdeenmanagementLogin "c:0t.c|tenant|<objectId-Ideenmanagementgruppe>"

    Variante C2 zusaetzlich: -ItemLevelPermissions -MitarbeitendeLogin "c:0t.c|tenant|<objectId-Gruppe>"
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
  [switch]$ItemLevelPermissions,
  [string]$MitarbeitendeLogin,
  [switch]$NoCrawl,
  [switch]$OhneValidierung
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
Set-PnPList -Identity $ListName -EnableVersioning $true -MajorVersions 500 -EnableAttachments $false | Out-Null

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
# Technische Spalte der Flows: nicht in Formularen (Datenmodell.md, Abschnitt 2.6)
function Get-TechTextXml([string]$Internal, [string]$Display) {
  return "<Field Type=`"Text`" Name=`"$Internal`" StaticName=`"$Internal`" DisplayName=`"$(ConvertTo-XmlText $Display)`" Required=`"FALSE`" MaxLength=`"20`" ShowInNewForm=`"FALSE`" ShowInEditForm=`"FALSE`" />"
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

# Ansicht anlegen oder auf Filter und Spalten dieses Skripts setzen (idempotent)
function Set-NoraView {
  param([string]$Title, [string]$Query, [string[]]$Fields)
  $v = Get-PnPView -List $ListName -Identity $Title -ErrorAction SilentlyContinue
  if (-not $v) {
    Add-PnPView -List $ListName -Title $Title -Query $Query -Fields $Fields | Out-Null
    Write-Host "  + Ansicht '$Title' angelegt." -ForegroundColor Green
  } else {
    Set-PnPView -List $ListName -Identity $v.Id -Fields $Fields -Values @{ ViewQuery = $Query } | Out-Null
    Write-Host "  . Ansicht '$Title' auf Vorgabe gesetzt."
  }
}

# Berechtigungsstufe anlegen oder ergaenzen: Basis Mitwirken, ohne $Exclude, mit $Include
function Set-NoraRole {
  param([string]$Name, [string]$Description, [string[]]$Exclude = @(), [string[]]$Include = @())
  $contribute = Get-PnPRoleDefinition | Where-Object { $_.RoleTypeKind -eq "Contributor" }
  $rd = Get-PnPRoleDefinition -Identity $Name -ErrorAction SilentlyContinue
  if (-not $rd) {
    $p = @{ RoleName = $Name; Clone = $contribute; Description = $Description }
    if ($Exclude.Count -gt 0) { $p.Exclude = $Exclude }
    if ($Include.Count -gt 0) { $p.Include = $Include }
    Add-PnPRoleDefinition @p | Out-Null
    Write-Host "  + Berechtigungsstufe '$Name' angelegt." -ForegroundColor Green
    return
  }
  # vorhandene Stufe (z. B. aus einem Lauf ohne -ItemLevelPermissions) um $Include ergaenzen
  if ($Include.Count -gt 0) {
    $bp = $rd.BasePermissions
    foreach ($k in $Include) { $bp.Set([Microsoft.SharePoint.Client.PermissionKind]::$k) }
    $rd.BasePermissions = $bp
    $rd.Update()
    Invoke-PnPQuery
    Write-Host "  . Berechtigungsstufe '$Name' ergaenzt: $($Include -join ', ')."
  }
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
Add-FieldXmlIfMissing "StatusVorher"     (Get-TextXml "StatusVorher" "Status vorher")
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
Add-FieldXmlIfMissing "GeaendertNachBewertung" (Get-BoolXml "GeaendertNachBewertung" "Geändert nach Bewertung")
# 2.5 Identitaet (EinreicherId = Eigentuemerschluessel, Entra-Objekt-ID; Einreicher = UPN nur zur Kontaktaufnahme)
Add-FieldXmlIfMissing "EinreicherId"     (Get-TextXml "EinreicherId" "Einreicher-ID" 36)
Add-FieldXmlIfMissing "Einreicher"       (Get-TextXml "Einreicher" "Einreicher")
Add-FieldXmlIfMissing "EinreicherName"   (Get-TextXml "EinreicherName" "Einreicher Name")
# 2.6 Technische Spalten (F5, in C2 auch F7): bis zu welcher Version verarbeitet
Add-FieldXmlIfMissing "GemeldetBisVersion" (Get-TechTextXml "GemeldetBisVersion" "Gemeldet bis Version")
Add-FieldXmlIfMissing "GeprueftBisVersion" (Get-TechTextXml "GeprueftBisVersion" "Geprüft bis Version")

if (Get-PnPField -List $ListName -Identity "StatusVorPause" -ErrorAction SilentlyContinue) {
  Write-Warning "Spalte 'StatusVorPause' aus einem frueheren Stand gefunden. Flows nutzen 'StatusVorher'; alte Spalte nach Pruefung loeschen."
}

# --- Indizes ---------------------------------------------------------------------------------
Set-PnPField -List $ListName -Identity "EinreicherId" -Values @{ Indexed = $true } | Out-Null
Set-PnPField -List $ListName -Identity "Status"       -Values @{ Indexed = $true } | Out-Null
Write-Host "Indizes auf EinreicherId und Status gesetzt."

# --- Listeneinstellungen: Suchindex, Validierung ---------------------------------------------
if ($NoCrawl) {
  $l = Get-PnPList -Identity $ListName
  $l.NoCrawl = $true
  $l.Update()
  Invoke-PnPQuery
  Write-Host "Liste aus dem Suchindex genommen (NoCrawl)." -ForegroundColor Yellow
}
# Formeln verweisen auf Anzeigenamen: [Rückmeldung], nicht den internen Namen Rueckmeldung.
# Ein Fehler hier bricht das Skript nicht ab, damit Ansichten und Berechtigungen trotzdem gesetzt werden.
$formel = '=IF(OR([Status]="Nicht weiterverfolgt",[Innovationseinstufung]="nicht bestätigt"),NOT(ISBLANK([Rückmeldung])),TRUE)'
if (-not $OhneValidierung) {
  try {
    $l = Get-PnPList -Identity $ListName
    $l.ValidationFormula = $formel
    $l.ValidationMessage = 'Bei "Nicht weiterverfolgt" oder "nicht bestätigt" ist eine Rückmeldung an die einreichende Person Pflicht.'
    $l.Update()
    Invoke-PnPQuery
    Write-Host "Listenvalidierung gesetzt (Rückmeldung Pflicht)."
  } catch {
    Write-Warning "Listenvalidierung nicht gesetzt: $($_.Exception.Message)"
    Write-Warning "Bitte von Hand eintragen (Listeneinstellungen > Validierungseinstellungen): $formel"
  }
}

# --- Ansichten -------------------------------------------------------------------------------
# Keine Ansichten, die nach Einreicher gruppieren oder zaehlen (Datenmodell.md, Abschnitt 4).
Write-Host "Ansichten:"
$defaultView = Get-PnPView -List $ListName | Where-Object { $_.DefaultView }
$alleFelder = @("LinkTitle","Typ","Status","Innovationseinstufung","KIBezug","KIBegruendung","Kurzbeschreibung","Inhalt",
                "Bereich","Quelle","Workshop","Umsetzungsklasse","Nutzenindikation","BusinessCase","Empfehlung",
                "Verantwortlicher","NaechsterSchritt","Rueckmeldung","GremiumNeuartigkeit","GremiumWert","GremiumMachbarkeit",
                "BewertetAm","Erfindungspruefung","GeaendertNachBewertung","EinreicherId","Einreicher","EinreicherName",
                "Created","Modified")
Set-PnPView -List $ListName -Identity $defaultView.Id -Fields $alleFelder -Values @{ Title = "Alle Einträge" } | Out-Null
Write-Host "  . Standardansicht 'Alle Einträge' gesetzt (ohne StatusVorher und technische Spalten)."

# Bewusst ohne Einreicher-Spalten: gesichtet und bewertet wird die Idee, nicht die Person.
$qSichten = "<Where><Eq><FieldRef Name='Status'/><Value Type='Choice'>Eingereicht</Value></Eq></Where><OrderBy><FieldRef Name='Created' Ascending='TRUE'/></OrderBy>"
Set-NoraView "Zu sichten" $qSichten @("LinkTitle","Typ","KIBezug","Kurzbeschreibung","Bereich","Created")

$qBewerten = "<Where><And><Eq><FieldRef Name='Innovationseinstufung'/><Value Type='Choice'>offen</Value></Eq>" +
             "<And><Neq><FieldRef Name='Status'/><Value Type='Choice'>Zurückgezogen</Value></Neq>" +
             "<And><Neq><FieldRef Name='Status'/><Value Type='Choice'>Pausiert</Value></Neq>" +
             "<And><Neq><FieldRef Name='Status'/><Value Type='Choice'>Umgesetzt</Value></Neq>" +
             "<Neq><FieldRef Name='Status'/><Value Type='Choice'>Nicht weiterverfolgt</Value></Neq>" +
             "</And></And></And></And></Where><OrderBy><FieldRef Name='Created' Ascending='TRUE'/></OrderBy>"
Set-NoraView "Zu bewerten" $qBewerten @("LinkTitle","Typ","KIBezug","Kurzbeschreibung","Umsetzungsklasse","Nutzenindikation","Status","Bereich","Created")

$qRueck = "<Where><And><Or><Eq><FieldRef Name='Status'/><Value Type='Choice'>Nicht weiterverfolgt</Value></Eq><Eq><FieldRef Name='Innovationseinstufung'/><Value Type='Choice'>nicht bestätigt</Value></Eq></Or><Or><IsNull><FieldRef Name='Rueckmeldung'/></IsNull><BeginsWith><FieldRef Name='Rueckmeldung'/><Value Type='Note'>Die Rückmeldung folgt.</Value></BeginsWith></Or></And></Where>"
Set-NoraView "Rückmeldung fehlt" $qRueck @("LinkTitle","Status","Innovationseinstufung","Rueckmeldung","Modified")

$qGeaendert = "<Where><Eq><FieldRef Name='GeaendertNachBewertung'/><Value Type='Boolean'>1</Value></Eq></Where><OrderBy><FieldRef Name='Modified' Ascending='FALSE'/></OrderBy>"
Set-NoraView "Geändert nach Bewertung" $qGeaendert @("LinkTitle","Status","Innovationseinstufung","Modified")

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
  if (-not $SetPermissions) {
    Write-Warning "Ohne -SetPermissions sehen Gremium, Ideenmanagement und Dienstkonto nur selbst angelegte Einträge. Skript mit -SetPermissions erneut ausfuehren."
  }
}

# --- Optionale Berechtigungen (Datenmodell.md, Abschnitt 5) ----------------------------------
if ($SetPermissions) {
  if (-not $DienstkontoUpn -or -not $GremiumLogin -or -not $IdeenmanagementLogin) {
    throw "Fuer -SetPermissions werden -DienstkontoUpn, -GremiumLogin und -IdeenmanagementLogin benoetigt."
  }
  if ($ItemLevelPermissions -and -not $MitarbeitendeLogin) {
    throw "Fuer Variante C2 (-ItemLevelPermissions) wird -MitarbeitendeLogin benoetigt (Gruppe der Nutzenden)."
  }
  Write-Host "Berechtigungen: Vererbung der Liste wird unterbrochen (Besitzer der Site behalten Vollzugriff)." -ForegroundColor Yellow

  # "Override List Behaviors" heisst in der API CancelCheckout. Nur in C2 noetig: ohne dieses Recht
  # sehen Konten bei Elementebene-Berechtigungen nur eigene Eintraege.
  $override = if ($ItemLevelPermissions) { @("CancelCheckout") } else { @() }
  Set-NoraRole -Name "Nora Bewerten" -Description "Elemente anzeigen und bearbeiten, nicht loeschen (Nora-Gremium)" `
               -Exclude @("DeleteListItems","DeleteVersions") -Include $override
  if ($ItemLevelPermissions) {
    Set-NoraRole -Name "Nora Dienstkonto" -Description "Mitwirken mit Override List Behaviors (Nora-Flows, C2)" -Include $override
    Set-NoraRole -Name "Nora Pflege" -Description "Mitwirken mit Override List Behaviors (Ideenmanagement, C2)" -Include $override
    Set-NoraRole -Name "Nora Mitwirken" -Description "Eigene Elemente anlegen und bearbeiten, nicht loeschen (Mitarbeitende, C2)" `
                 -Exclude @("DeleteListItems","DeleteVersions")
    $rolleDienst = "Nora Dienstkonto"
    $rollePflege = "Nora Pflege"
  } else {
    $rolleDienst = (Get-PnPRoleDefinition | Where-Object { $_.RoleTypeKind -eq "Contributor" }).Name
    $rollePflege = $rolleDienst
  }

  Set-PnPList -Identity $ListName -BreakRoleInheritance -CopyRoleAssignments:$false | Out-Null
  $owners = Get-PnPGroup -AssociatedOwnerGroup
  Set-PnPListPermission -Identity $ListName -Group $owners -AddRole (Get-PnPRoleDefinition | Where-Object { $_.RoleTypeKind -eq "Administrator" }).Name
  Set-PnPListPermission -Identity $ListName -User $DienstkontoUpn       -AddRole $rolleDienst
  Set-PnPListPermission -Identity $ListName -User $IdeenmanagementLogin -AddRole $rollePflege
  Set-PnPListPermission -Identity $ListName -User $GremiumLogin         -AddRole "Nora Bewerten"
  if ($ItemLevelPermissions) {
    Set-PnPListPermission -Identity $ListName -User $MitarbeitendeLogin -AddRole "Nora Mitwirken"
  }
  Write-Host "Berechtigungen gesetzt. Bitte in den Listeneinstellungen pruefen (Spike C-4 in Variante C2)." -ForegroundColor Green
}

Write-Host "`nFertig. Liste '$ListName' (v2) ist bereit. Naechster Schritt: Umgebungsvariablen SharePointSite und PipelineListe setzen." -ForegroundColor Cyan
