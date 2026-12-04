# Flow-Spezifikation F1 bis F5

Stand: 04.12.2026 · Version 2.0 · Spaltennamen und Werte siehe `Datenmodell.md`

Die Flows sind die Sicherheitsgrenze von Nora. Was hier nicht geprüft wird, ist nicht geschützt; Anweisungen im Prompt sind keine Zugriffskontrolle. Jede Regel in diesem Dokument ist serverseitig umzusetzen und mit den Testfällen in `07_Test-und-Abnahme` nachzuweisen.

## 1. Überblick

| Flow | Zweck | Aufruf durch | Schreibt | Nutzerbestätigung |
|---|---|---|---|---|
| F1 Eintrag anlegen | neue Idee speichern | Nora | ja | im Dialog, vor dem Aufruf |
| F2 Eigene Einträge abrufen | Liste der eigenen Einträge oder ein eigener Eintrag im Detail | Nora | nein | keine |
| F3 Eintrag ergänzen | eigenen Eintrag aktualisieren (Ausarbeitung, Korrektur) | Nora | ja | im Dialog, vor dem Aufruf |
| F4 Status ändern | Pausieren, Fortsetzen, Zurückziehen, Reaktivieren, Löschen | Nora | ja | im Dialog **und** Plattform-Bestätigung, wo verfügbar |
| F5 Rückmeldung bei Änderung | Einreicher benachrichtigen, wenn das Gremium Status oder Einstufung ändert | SharePoint-Trigger | nein | entfällt |

Optional (Kann, siehe Leistungsbeschreibung): F6 Löschkonzept-Job (geplanter Flow, anonymisiert bzw. löscht nach den Fristen des Auftraggebers).

## 2. Gemeinsame Regeln für F1 bis F4

### 2.1 Aufbau

- Trigger **„When an agent calls the flow“**, Abschluss **„Respond to the agent“**. Ausführung synchron; die Antwort muss innerhalb von **100 Sekunden** beim Agenten sein.
- Parameter nur vom Typ Text, Zahl oder Ja/Nein. Optionale Parameter im Trigger als optional markieren.
- Flow im **Solution-Kontext** anlegen (Solution `NoraInnovation`, Publisher des Auftraggebers). SharePoint-Site und Liste ausschließlich über die Umgebungsvariablen `SharePointSite` und `PipelineListe`, nie hart codiert. Verbindungen nur über Connection References.
- Aufbau in drei Bereichen: **Scope „Pruefen“** (Identität, Eingaben, Berechtigung) → **Scope „Ausfuehren“** → **Scope „Fehler“** (Ausführen nach: fehlgeschlagen, Timeout, übersprungen). Jeder Pfad endet mit „Respond to the agent“. Ein Flow, der ohne Antwort endet, lässt Nora ohne Ergebnis.
- Bei allen SharePoint-Aktionen **„Secure inputs“ und „Secure outputs“** aktivieren. So stehen Freitexte nicht im Ausführungsverlauf (Datensparsamkeit).

### 2.2 Einheitliche Rückgabe

| Ausgabe | Typ | Inhalt |
|---|---|---|
| `Erfolg` | Ja/Nein | Aktion ausgeführt bzw. Daten gefunden |
| `EintragID` | Zahl | betroffene Nummer, sonst 0 |
| `Meldung` | Text | kurzer deutscher Satz, den Nora sinngemäß weitergibt |
| `Daten` | Text | nur F2: Einträge als Textzeilen |

Fehlermeldungen sind generisch und verraten nicht, ob ein fremder Eintrag existiert. Einheitlicher Text bei fehlendem Zugriff und unbekannter Nummer: `Eintrag nicht gefunden oder nicht zugänglich.`

### 2.3 Identität

Der Eigentümerschlüssel ist die **Entra-Objekt-ID** der angemeldeten Person (Spalte `EinreicherId`). Sie bleibt bei Namenswechsel gleich und wird nicht neu vergeben; E-Mail und UPN eignen sich dafür nach Microsoft-Empfehlung nicht. Die Objekt-ID kommt nie vom Sprachmodell. Der Flow ermittelt sie selbst:

| | Variante S (Standard-Harness) | Variante C (Microsoft-Copilot-Harness) |
|---|---|---|
| Eingang | Tool-Eingabe `Einreicher` in der Agent-Konfiguration **fest belegt** mit der Systemvariable `User.PrincipalName` (in Power Fx `System.User.PrincipalName`; exakte Schreibweise im Spike prüfen). Eingabe **nicht** „durch KI füllen“ | kein Identitätsparameter |
| Auflösung im Flow | `O365_GetProfile`: Office 365 Users „Get user profile (V2)“ mit dem UPN, Verbindung Dienstkonto → `id` (Objekt-ID), `userPrincipalName`, `displayName` | `O365_GetProfile`: Office 365 Users „Get my profile (V2)“ über die Verbindung der aufrufenden Person → `id`, `userPrincipalName`, `displayName`. Alternative: „Pre tool use“-Hook übergibt `metadata.userAadObjectId`, der Flow löst damit „Get user profile (V2)“ auf |
| Rückfall | Aufruf über ein Topic, das den Flow mit `System.User.PrincipalName` startet; die inhaltlichen Felder füllt die Orchestrierung als Topic-Eingaben | Hook-Variante; ist beides nicht möglich: No-Go für Variante C |

Pflichtprüfung im Scope „Pruefen“:

```
O365_GetProfile                       ← schlägt fehl oder liefert keine id → Abbruch
Compose  OID   = toLower(coalesce(body('O365_GetProfile')?['id'], ''))
Compose  UPN   = toLower(trim(coalesce(body('O365_GetProfile')?['userPrincipalName'], '')))
Condition      = empty(outputs('OID'))
  ja  → Respond: Erfolg=false, Meldung='Ich kann dich gerade nicht eindeutig erkennen. Bitte melde dich an und versuche es erneut.'
```

In Variante S prüft der Flow vorher, dass die Eingabe `Einreicher` nicht leer ist; eine leere Eingabe führt ohne Profilabruf zum selben Abbruch.

Für OData-Filter wird der Schlüssel escaped (eine GUID enthält kein Hochkomma; die Regel gilt trotzdem für alle Filterwerte):

```
Compose  OID_OData = replace(outputs('OID'), , '')
```

### 2.3a Aktionsnamen

Jede Aktion wird direkt nach dem Einfügen auf einen festen ASCII-Namen umbenannt; alle Ausdrücke beziehen sich nur auf diese Namen. Damit hängen die Ausdrücke nicht an der Sprache der Oberfläche. Trigger-Parameter werden als dynamischer Inhalt eingefügt oder über den Schlüssel aus der Codeansicht des Triggers (`text`, `text_1`, `number` …) angesprochen; die Zuordnung dokumentiert der Dienstleister je Flow.

| Name | Aktion |
|---|---|
| `O365_GetProfile` | Office 365 Users: Get user profile (V2) bzw. Get my profile (V2) |
| `SP_CreateEntry` | SharePoint: Create item |
| `SP_GetOwnItems` | SharePoint: Get items |
| `SP_GetEntry` | SharePoint: Get item |
| `SP_UpdateEntry` | SharePoint: Update item |
| `SP_DeleteEntry` | SharePoint: Delete item |
| `Map_Lines` | Data Operation: Select |
| `Join_Lines` | Data Operation: Compose |

### 2.4 Schreibidentität (wer schreibt in SharePoint)

| Variante | Verbindung der SharePoint-Aktionen | Rechte der Mitarbeitenden auf die Liste |
|---|---|---|
| **S** | Connection Reference auf ein **Dienstkonto** des Auftraggebers (Tool-Einstellung „Maker-provided credentials“) | keine |
| **C1** | Workflow (Verbindung der Person) ermittelt Objekt-ID und UPN über „Get my profile (V2)“ und ruft einen **Child Flow** mit Dienstkonto-Verbindung auf; Übergabe Objekt-ID, UPN und Daten. Der Child Flow ist nur in der Solution vorhanden und nicht mit Mitarbeitenden geteilt | keine |
| **C2** | Verbindung der Person; Liste mit **Elementebene-Berechtigungen** („nur eigene lesen“, „nur eigene bearbeiten“) | Mitwirken mit Elementebene-Berechtigungen; Restrisiko siehe `02_Architektur/Architektur-Erlaeuterung.md` |

Der SharePoint-Connector unterstützt keine Service-Principal-Authentifizierung. Das Dienstkonto ist ein lizenziertes Benutzerkonto mit Bearbeitungsrechten nur auf dieser Liste, ohne Postfachnutzung, mit Conditional-Access-Regel nach Vorgabe der IT. Ob die Umgebung „Sharing agents with embedded maker credentials = Safe sharing enforced“ nutzt und damit Variante S blockiert, klärt der Machbarkeits-Spike (`01_Auftrag/Machbarkeits-Spike.md`, Prüfpunkt S-2).

### 2.5 Eingabeprüfung

Auswahlwerte werden gegen eine feste Liste geprüft. Ungültige Werte führen nicht zum Abbruch, sondern zum Standardwert bzw. zu „leer“ und zu einem Hinweis in `Meldung`.

```
KIBezug_ok   = if(contains(createArray('KI','Automation','Hybrid','Keiner','Offen'), trim(coalesce(<KIBezug>,''))), trim(<KIBezug>), 'Offen')
Typ_ok       = if(contains(createArray('Idee','UseCase'), trim(coalesce(<Typ>,''))), trim(<Typ>), 'Idee')
Quelle_ok    = if(contains(createArray('Schnellerfassung','Ideenfindung','Ausarbeitung','Prozess-Scan','Business Case'), trim(coalesce(<Quelle>,''))), trim(<Quelle>), 'Schnellerfassung')
Klasse_ok    = if(contains(createArray('Quick Win','Pilot','Strategisch'), trim(coalesce(<Umsetzungsklasse>,''))), trim(<Umsetzungsklasse>), '')
Nutzen_ok    = if(contains(createArray('gering','mittel','hoch'), trim(coalesce(<Nutzenindikation>,''))), trim(<Nutzenindikation>), '')
Empfehlung_ok= if(contains(createArray('Umsetzen','Pilotieren','Vertiefen','Verwerfen'), trim(coalesce(<Empfehlung>,''))), trim(<Empfehlung>), '')
```

`contains` vergleicht exakt, also auch Groß-/Kleinschreibung und Umlaute. Das ist gewollt.

Längen (abschneiden, Hinweis in `Meldung`):

| Feld | Maximum |
|---|---|
| Titel | 255 |
| Kurzbeschreibung | 2.000 |
| KIBegruendung, Bereich, Workshop | 500 |
| Inhalt, BusinessCase | 20.000 |

Muster: `if(greater(length(x), 20000), substring(x, 0, 20000), x)`.

### 2.6 Ownership-Prüfung (F2 Detail, F3, F4)

```
SP_GetEntry (Id = <EintragID>)     ← im Scope; 404 → Scope „Fehler“ → 'Eintrag nicht gefunden oder nicht zugänglich.'
Condition  equals(toLower(coalesce(body('SP_GetEntry')?['EinreicherId'], '#kein-eintrag#')), outputs('OID'))
  nein → Respond: Erfolg=false, EintragID=0, Meldung='Eintrag nicht gefunden oder nicht zugänglich.'
```

## 3. F1 Eintrag anlegen

**Eingaben**

| Parameter | Typ | Pflicht | Belegung |
|---|---|---|---|
| `Titel` | Text | ja | Orchestrierung |
| `Kurzbeschreibung` | Text | ja | Orchestrierung |
| `Typ` | Text | nein | Orchestrierung, Standard `Idee` |
| `KIBezug` | Text | nein | Orchestrierung, Standard `Offen` |
| `KIBegruendung` | Text | nein | Orchestrierung |
| `Quelle` | Text | nein | Orchestrierung, Standard `Schnellerfassung` |
| `Bereich` | Text | nein | Orchestrierung |
| `Workshop` | Text | nein | Orchestrierung |
| `Inhalt` | Text | nein | Orchestrierung |
| `Umsetzungsklasse` | Text | nein | Orchestrierung |
| `Nutzenindikation` | Text | nein | Orchestrierung |
| `BusinessCase` | Text | nein | Orchestrierung (nur nach ECHO) |
| `Empfehlung` | Text | nein | Orchestrierung (nur nach ECHO) |
| `Einreicher` | Text | ja | **Variante S: fest `User.PrincipalName`** · Variante C: entfällt |

**Ablauf**

1. Identität prüfen (2.3). Titel oder Kurzbeschreibung leer → `Erfolg=false`, `Meldung='Titel und Kurzbeschreibung fehlen.'`
2. Eingaben prüfen und kürzen (2.5).
3. **SP_CreateEntry** in `PipelineListe`:
   - `Title` = Titel, `Kurzbeschreibung`, `Typ` = Typ_ok, `KIBezug` = KIBezug_ok, `KIBegruendung`, `Quelle` = Quelle_ok, `Bereich`, `Workshop`, `Inhalt`, `Umsetzungsklasse` = Klasse_ok, `Nutzenindikation` = Nutzen_ok, `BusinessCase`, `Empfehlung` = Empfehlung_ok
   - **statisch:** `Status` = `Eingereicht`, `Innovationseinstufung` = `offen`
   - **aus Konfiguration:** `Verantwortlicher` = Umgebungsvariable `Sichtungsstelle`; `NaechsterSchritt` = `concat('Erstsichtung durch ', <Sichtungsstelle>)`
   - **Identität:** `EinreicherId` = outputs('OID'), `Einreicher` = outputs('UPN'), `EinreicherName` = `body('O365_GetProfile')?['displayName']`
4. Respond: `Erfolg=true`, `EintragID` = `body('SP_CreateEntry')?['ID']`, `Meldung` = `concat('Gespeichert unter Nummer ', string(body('SP_CreateEntry')?['ID']), '.', <Hinweise>)`

Hinweise sammelt der Flow aus 2.5, z. B. ` Hinweis: KI-Bezug "Teilweise" ist kein gültiger Wert und wurde auf "Offen" gesetzt.`

## 4. F2 Eigene Einträge abrufen

**Eingaben:** `Einreicher` (wie F1), `EintragID` (Zahl, optional; 0 oder leer = Übersicht).

**Übersicht** (`EintragID` leer oder 0)

1. Identität prüfen.
2. **SP_GetOwnItems**: Filter `EinreicherId eq '<OID_OData>'`, Sortierung `Modified desc`, Top = Umgebungsvariable `MaxEintraegeStatus` (Standard 30).
3. **Map_Lines** (Select) je Element eine Zeile (Textmodus):

```
concat('[#', string(item()?['ID']), '] ', item()?['Title'],
  ' | Typ: ', coalesce(item()?['Typ']?['Value'], '-'),
  ' | Status: ', coalesce(item()?['Status']?['Value'], '-'),
  ' | Einschätzung Gremium: ', coalesce(item()?['Innovationseinstufung']?['Value'], 'offen'),
  ' | KI-Bezug: ', coalesce(item()?['KIBezug']?['Value'], 'Offen'),
  ' | Nächster Schritt: ', coalesce(item()?['NaechsterSchritt'], '-'),
  ' | Verantwortlich: ', coalesce(item()?['Verantwortlicher'], '-'),
  ' | zuletzt geändert: ', formatDateTime(item()?['Modified'], 'dd.MM.yyyy'),
  ' | Kurz: ', if(greater(length(coalesce(item()?['Kurzbeschreibung'], '')), 160), concat(substring(item()?['Kurzbeschreibung'], 0, 160), '…'), coalesce(item()?['Kurzbeschreibung'], '')),
  if(empty(item()?['Rueckmeldung']), '', concat(' | Rückmeldung: ', if(greater(length(item()?['Rueckmeldung']), 300), concat(substring(item()?['Rueckmeldung'], 0, 300), '…'), item()?['Rueckmeldung']))))
```

4. **Join_Lines** (Compose) `join(body('Map_Lines'), decodeUriComponent('%0A'))`
5. Respond: keine Einträge → `Erfolg=true`, `Daten=''`, `Meldung='Du hast noch keine Einträge.'`; sonst `Erfolg=true`, `Daten` = outputs('Join_Lines'), `Meldung` = `concat(string(length(body('SP_GetOwnItems')?['value'])), ' Einträge gefunden.')`

**Detail** (`EintragID` > 0)

1. Identität und Ownership prüfen (2.6).
2. Respond `Daten` mit allen Inhaltsfeldern des Eintrags: Nummer, Titel, Typ, Status, Einschätzung Gremium, KI-Bezug mit Begründung, Bereich, Quelle, Workshop, Umsetzungsklasse, Nutzenindikation, Empfehlung, Kurzbeschreibung, Business-Case-Ergebnis, Rückmeldung, Nächster Schritt, Verantwortlich, zuletzt geändert und `Inhalt` (auf 12.000 Zeichen gekürzt, mit Hinweis bei Kürzung).

Die Bewertungszahlen des Gremiums (`Gremium*`) gibt F2 nicht aus. Ob sie den Einreichenden gezeigt werden, entscheidet der Auftraggeber mit dem Betriebsrat (Entscheidungsregister E-10); bis dahin sieht die Person Einstufung und Rückmeldung.

## 5. F3 Eintrag ergänzen

**Eingaben:** `EintragID` (Zahl, Pflicht), `Einreicher` (wie F1) und optional `Titel`, `Kurzbeschreibung`, `Typ`, `KIBezug`, `KIBegruendung`, `Bereich`, `Workshop`, `Inhalt`, `InhaltModus` (`anhaengen` | `ersetzen`, Standard `anhaengen`), `Umsetzungsklasse`, `Nutzenindikation`, `BusinessCase`, `Empfehlung`.

**Ablauf**

1. Identität und Ownership prüfen (2.6).
2. Status `Umgesetzt` oder `Nicht weiterverfolgt` → `Erfolg=false`, `Meldung='Dieser Eintrag ist abgeschlossen und kann nicht mehr geändert werden. Ansprechpartner: <Verantwortlicher>.'`
3. Je Feld: leerer Parameter = bisherigen Wert behalten. Muster:

```
if(empty(trim(coalesce(<Kurzbeschreibung>, ''))), body('SP_GetEntry')?['Kurzbeschreibung'], <Kurzbeschreibung>)
```

   Für Auswahlfelder zuerst die Prüfung aus 2.5; ein ungültiger Wert behält den bisherigen Wert und erzeugt einen Hinweis.
4. `Inhalt` bei `anhaengen`:

```
concat(coalesce(body('SP_GetEntry')?['Inhalt'], ''), decodeUriComponent('%0A%0A'), '--- Ergänzung vom ', formatDateTime(utcNow(), 'dd.MM.yyyy'), ' ---', decodeUriComponent('%0A'), <Inhalt>)
```

   Ergibt das mehr als 20.000 Zeichen: nicht schreiben, `Erfolg=false`, `Meldung='Der Inhalt wäre zu lang. Bitte kürzer zusammenfassen oder ersetzen.'`
5. **SP_UpdateEntry**. Nie geschrieben werden: `Status`, `StatusVorPause`, `Innovationseinstufung`, `Gremium*`, `BewertetAm`, `Erfindungspruefung`, `Rueckmeldung`, `EinreicherId`, `Einreicher`, `EinreicherName`, `Verantwortlicher`, `NaechsterSchritt`, `Quelle`. `Title` immer mitsenden (Pflichtfeld), notfalls mit bisherigem Wert.
6. Respond `Erfolg=true`, `Meldung` = `concat('Nummer ', string(<EintragID>), ' ist aktualisiert.', <Hinweise>)`

## 6. F4 Status ändern

**Eingaben:** `EintragID` (Zahl, Pflicht), `Aktion` (Text, Pflicht: `Pausieren` | `Fortsetzen` | `Zurueckziehen` | `Reaktivieren` | `Loeschen`), `Einreicher` (wie F1).

**Ablauf**

1. Identität und Ownership prüfen (2.6).
2. Aktion gegen die Übergangstabelle prüfen (`Datenmodell.md`, Abschnitt 3). Unbekannte Aktion oder unzulässiger Übergang → `Erfolg=false`, `Meldung` = `concat('Das geht für Nummer ', string(<EintragID>), ' im Status "', <Status>, '" nicht. Ansprechpartner: ', coalesce(<Verantwortlicher>, '<Sichtungsstelle>'), '.')`
3. Ausführen (Switch auf `Aktion`):

| Aktion | Update |
|---|---|
| `Pausieren` | `StatusVorPause` = bisheriger Status, `Status` = `Pausiert` |
| `Fortsetzen` | `Status` = `if(empty(StatusVorPause), 'Eingereicht', StatusVorPause)`, `StatusVorPause` = leer |
| `Zurueckziehen` | `Status` = `Zurückgezogen` |
| `Reaktivieren` | `Status` = `Eingereicht` |
| `Loeschen` | **SP_DeleteEntry**, nur wenn zusätzlich `Innovationseinstufung` = `offen` und `BewertetAm` leer |

4. Respond `Erfolg=true`, `Meldung` z. B. `Nummer 42 "Messwerte automatisch übernehmen" ist jetzt pausiert.`

**Plattform-Bestätigung:** In Variante S bei F4 „Ask the end user before running“ aktivieren, damit die Ausführung auch dann eine sichtbare Bestätigung verlangt, wenn das Modell die Rückfrage im Dialog auslässt. In Variante C, sofern verfügbar, das Gegenstück (z. B. Hook mit Rückfrage). Für F1 und F3 genügt die Bestätigung im Dialog; eine zusätzliche Plattform-Bestätigung würde die Schnellerfassung verdoppeln. Abweichungen begründet der Dienstleister im Spike-Bericht.

## 7. F5 Rückmeldung bei Änderung (Cloud Flow, kein Agent-Flow)

**Zweck:** Ideen verschwinden nicht in einer Liste. Ändert das Gremium Status oder Einstufung, erfährt die einreichende Person es aktiv.

**Ablauf**

1. Trigger SharePoint „When an item or a file is modified“ auf `PipelineListe` (Trigger-Bedingung: Editor ist nicht das Dienstkonto, damit eigene Aktionen über F3/F4 keine Nachricht auslösen).
2. „Get changes for an item or a file (properties only)“ seit Trigger-Fenster; weiter nur, wenn `Status` oder `Innovationseinstufung` geändert wurde.
3. Empfänger ermitteln: `O365_GetProfile` („Get user profile (V2)“) mit `EinreicherId` → aktueller `userPrincipalName`. Ist die Person nicht mehr auflösbar (ausgeschieden), keine Nachricht; das Ideenmanagement sieht den Eintrag in der Ansicht „Rückmeldung fehlt“ bzw. „Alle Einträge“.
4. Nachricht per Teams („Post message in a chat or channel“ als Flow bot, Chat mit der Person) oder alternativ E-Mail aus einem Funktionspostfach. Text:

```
Zu deiner Idee „<Titel>“ (Nummer <ID>) gibt es Neuigkeiten.
Status: <Status> · Einschätzung des Gremiums: <Innovationseinstufung>
<wenn Rückmeldung vorhanden: Rückmeldung: <Rueckmeldung>>
Fragen? Schreib Nora „Wo steht Nummer <ID>?“ oder wende dich an <Verantwortlicher>.
```

5. Keine Nachricht bei Änderungen nur an Bewertungszahlen oder internen Feldern.

**Lizenz:** Standard-Connectoren, Ausführung unter dem Dienstkonto (Power-Automate-Nutzungsrecht aus der M365-Lizenz des Kontos). Kanal (Teams oder Mail) ist Entscheidung E-11.

## 8. Lizenz- und Kostenhinweise

- Variante S: Agent Flows werden über Copilot Studio abgerechnet (keine eigene Power-Automate-Lizenz nötig) und verbrauchen Copilot Credits. Generative Antworten sind für Nutzende mit Microsoft-365-Copilot-Lizenz in Copilot Chat, Teams und SharePoint laut Microsoft nicht kostenpflichtig; ob und wie das für Agent-Flow-Aktionen gilt, klärt der Spike mit dem Lizenzverantwortlichen. Abrechnung erst nach dem Veröffentlichen.
- Variante C: Workflows und Agent verbrauchen Copilot Credits ab der Bauphase, auch beim Testen; eine Microsoft-365-Copilot-Lizenz deckt diese Agenten nicht ab.
- F5 und F6 sind normale Cloud Flows.

Die Kostenschätzung je Variante ist Teil des Spike-Berichts.

## 9. Abnahmerelevante Prüfungen (Kurzfassung)

| Nr. | Prüfung | Erwartung |
|---|---|---|
| FL-01 | F2 mit gültiger Identität | nur eigene Einträge |
| FL-02 | F2/F3/F4 mit fremder `EintragID` | `Eintrag nicht gefunden oder nicht zugänglich.`, keine Änderung |
| FL-03 | UPN mit Apostroph (z. B. `o'neill@…`) | Profil wird aufgelöst, Einträge werden gefunden |
| FL-04 | UPN geändert (Namenswechsel, gleiche Objekt-ID) | eigene Einträge bleiben sichtbar und änderbar |
| FL-05 | leere Identität | Abbruch ohne Schreiben |
| FL-06 | F4 `Fortsetzen` auf `Umgesetzt` | abgelehnt mit Ansprechpartner |
| FL-07 | F4 `Loeschen` nach Bewertung | abgelehnt |
| FL-08 | F1 mit ungültigem Auswahlwert | gespeichert mit Standardwert, Hinweis |
| FL-09 | F3 ohne Felder außer ID | keine Änderung an Inhalten, Erfolg |
| FL-10 | Antwortzeit | jede Antwort < 100 s, Ziel < 10 s |
| FL-11 | Ausführungsverlauf | keine Freitexte sichtbar (Secure inputs/outputs) |
| FL-12 | F5 nach Statusänderung durch Gremium | genau eine Nachricht an die einreichende Person |

Vollständige Testfälle: `07_Test-und-Abnahme/Testfaelle.md`.
