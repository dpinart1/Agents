# Flow-Spezifikation F1 bis F7

Stand: 05.12.2026 · Version 2.0 · Spaltennamen und Werte siehe `Datenmodell.md`

Die Flows sind die Sicherheitsgrenze von Nora. Was hier nicht geprüft wird, ist nicht geschützt; Anweisungen im Prompt sind keine Zugriffskontrolle. Jede Regel in diesem Dokument ist serverseitig umzusetzen und mit den Testfällen in `07_Test-und-Abnahme` nachzuweisen.

## 1. Überblick

| Flow | Zweck | Aufruf durch | Schreibt | Nutzerbestätigung |
|---|---|---|---|---|
| F1 Eintrag anlegen | neue Idee speichern | Nora | ja | im Dialog, vor dem Aufruf |
| F2 Eigene Einträge abrufen | Liste der eigenen Einträge oder ein eigener Eintrag im Detail | Nora | nein | keine |
| F3 Eintrag ergänzen | eigenen Eintrag aktualisieren (Ausarbeitung, Business Case, Korrektur) | Nora | ja | im Dialog, vor dem Aufruf |
| F4 Status ändern | Pausieren, Fortsetzen, Zurückziehen, Reaktivieren, Löschen | Nora | ja | im Dialog **und** Plattform-Bestätigung, wo verfügbar |
| F5 Rückmeldung bei Änderung | Einreichende benachrichtigen, wenn Gremium oder Ideenmanagement Status, Einstufung oder Rückmeldung ändern | SharePoint-Trigger | nur die technische Spalte `GemeldetBisVersion` | entfällt |
| F7 Wächter (nur Schreibweg C2) | direkte Änderungen der Mitarbeitenden in der Liste prüfen und geschützte Felder zurücksetzen | SharePoint-Trigger | ja | entfällt |

Optional (Kann, siehe Leistungsbeschreibung): F6 Löschkonzept-Job (geplanter Flow, anonymisiert bzw. löscht nach den Fristen des Auftraggebers).

## 2. Gemeinsame Regeln für F1 bis F4

### 2.1 Aufbau

- Trigger **„When an agent calls the flow“**, Abschluss **„Respond to the agent“**. Ausführung synchron; die Antwort muss innerhalb von **100 Sekunden** beim Agenten sein.
- Parameter nur vom Typ Text, Zahl oder Ja/Nein. Optionale Parameter im Trigger als optional markieren.
- Flow im **Solution-Kontext** anlegen (Solution `NoraInnovation`, Publisher des Auftraggebers). SharePoint-Site und Liste ausschließlich über die Umgebungsvariablen `SharePointSite` und `PipelineListe`, nie hart codiert. Verbindungen nur über Connection References.
- **Ablauf mit einer einzigen Antwort am Ende.** „Respond to the agent“ beendet einen Lauf nicht; Aktionen danach laufen weiter. Deshalb antwortet kein Prüfschritt selbst, und geschrieben wird nur, wenn alle Prüfungen bestanden sind:

```
Init_Vars        vErfolg (Ja/Nein, false) · vEintragID (Zahl, 0) · vMeldung (Text, '') · vDaten (Text, '')
                 vHinweise (Text, '') · vPruefungOk (Ja/Nein, false)          ← oberste Ebene, vor den Scopes
Scope „Pruefen“  Identität (2.3), Eingaben (2.5), Eigentum (2.6), fachliche Regeln des Flows.
                 Jede Ablehnung setzt nur vMeldung. Letzte Aktion: vPruefungOk = true,
                 nur erreichbar, wenn keine Ablehnung vorlag (Ablehnungen liegen in den Nein-Zweigen davor).
Scope „Ausfuehren“  läuft nach „Pruefen“ (erfolgreich). Erste Aktion: Bedingung vPruefungOk = true;
                 alle Schreib- und Leseaktionen liegen im Ja-Zweig.
Scope „Fehler“   läuft nach „Ausfuehren“ (fehlgeschlagen, Timeout, übersprungen; übersprungen heißt:
                 „Pruefen“ ist fehlgeschlagen). vErfolg = false;
                 vMeldung = if(empty(variables('vMeldung')), 'Das hat gerade nicht geklappt. Bitte versuche es später noch einmal.', variables('vMeldung'))
Respond_Agent    außerhalb aller Scopes, läuft nach „Fehler“ (erfolgreich, fehlgeschlagen, übersprungen, Timeout).
                 Ausgaben aus den Variablen: Erfolg, EintragID, Meldung = concat(vMeldung, vHinweise), Daten
```

  So gibt es in jedem Flow genau eine Antwort mit immer denselben Ausgaben, und nach einer Ablehnung läuft keine Schreibaktion (FL-02, FL-05).
- **Secure inputs/outputs** verhindern, dass Freitexte und Personendaten im Ausführungsverlauf stehen (Datensparsamkeit, FL-11):

| Aktion | Einstellung |
|---|---|
| Trigger „When an agent calls the flow“ | Secure outputs |
| alle SharePoint- und Office-365-Users-Aktionen | Secure inputs und Secure outputs |
| Compose, Select, Variablen setzen, Bedingungen mit Freitext, `Respond_Agent` | Secure inputs |
| C1: `Run_Child` im Workflow; Trigger und Antwort im Child Flow | Secure inputs und Secure outputs bzw. wie oben |
| F5, F7: Trigger, „Get changes“, „Get item“, Teams- oder Mail-Aktion | wie oben |

### 2.2 Einheitliche Rückgabe

| Ausgabe | Typ | Inhalt |
|---|---|---|
| `Erfolg` | Ja/Nein | Aktion ausgeführt bzw. Daten gefunden |
| `EintragID` | Zahl | betroffene Nummer, sonst 0 |
| `Meldung` | Text | kurzer deutscher Satz, den Nora sinngemäß weitergibt |
| `Daten` | Text | nur F2: Einträge als Textzeilen; sonst leer |

Fehlermeldungen sind generisch und verraten nicht, ob ein fremder Eintrag existiert. Einheitlicher Text bei fehlendem Zugriff und unbekannter Nummer: `Eintrag nicht gefunden oder nicht zugänglich.`

### 2.3 Identität

Der Eigentümerschlüssel ist die **Entra-Objekt-ID** der angemeldeten Person (Spalte `EinreicherId`). Sie bleibt bei Namenswechsel gleich und wird nicht neu vergeben; E-Mail und UPN eignen sich dafür nach Microsoft-Empfehlung nicht. Die Objekt-ID kommt nie vom Sprachmodell. Der Flow ermittelt sie selbst:

| | Variante S (Standard-Harness) | Variante C (Microsoft-Copilot-Harness) |
|---|---|---|
| Eingang | Tool-Eingabe `Einreicher` in der Agent-Konfiguration **fest belegt** mit der Systemvariable `User.PrincipalName` (in Power Fx `System.User.PrincipalName`; exakte Schreibweise im Spike prüfen). Eingabe **nicht** „durch KI füllen“ | kein Identitätsparameter |
| Auflösung im Flow | `O365_GetProfile`: Office 365 Users „Get user profile (V2)“ mit dem UPN, Verbindung Dienstkonto → `id` (Objekt-ID), `userPrincipalName`, `displayName` | `O365_GetProfile`: Office 365 Users „Get my profile (V2)“ über die Verbindung der aufrufenden Person → `id`, `userPrincipalName`, `displayName` |
| Rückfall | Aufruf über ein Topic, das den Flow mit `System.User.PrincipalName` startet; die inhaltlichen Felder füllt die Orchestrierung als Topic-Eingaben | keiner: ist „Get my profile (V2)“ nicht nutzbar, ist Variante C ein No-Go |

Ein „Pre tool use“-Hook ist **keine** Identitätsquelle. Werte aus einem Hook erreichen den Workflow nur als Tool-Parameter (`modifiedParameters`), also über einen Parameter, den auch das Modell füllen könnte; der Fehlermodus eines Hooks ist standardmäßig „Continue“, und jedes Metadatenfeld kann leer sein. Ein Hook darf höchstens zusätzlich prüfen (Fehlermodus „Stop“, `deny` bei leerer `userAadObjectId`, der Workflow vergleicht den Wert mit „Get my profile (V2)“); siehe Spike C-2.

Pflichtprüfung im Scope „Pruefen“:

```
(nur S) Einreicher leer                → vMeldung = Identitätsmeldung, keine weiteren Prüfungen
O365_GetProfile                        ← schlägt fehl oder liefert keine id → Scope „Fehler“
Compose  OID       = toLower(coalesce(body('O365_GetProfile')?['id'], ''))
Compose  UPN       = toLower(trim(coalesce(body('O365_GetProfile')?['userPrincipalName'], '')))
Condition          = equals(length(outputs('OID')), 36)
  nein → vMeldung = 'Ich kann dich gerade nicht eindeutig erkennen. Bitte melde dich an und versuche es erneut.'
Compose  OID_OData = replace(outputs('OID'), '''', '''''')
```

`OID_OData` verdoppelt Hochkommas für OData-Filter. Eine Objekt-ID enthält keines, die Längenprüfung schließt andere Werte aus; die Regel gilt trotzdem für alle Filterwerte.

**Restrisiko Variante S:** Der Flow vertraut dem Parameter `Einreicher`. Sicher ist das, solange die Tool-Eingabe fest belegt bleibt und nur Nora den Flow aufruft. Wer den Agenten bearbeiten oder den Flow in einen anderen Agenten oder ein Topic einbinden kann, könnte unter fremder Identität handeln. Gegenmaßnahmen: TEST und PROD nur mit managed Solution; Rollen mit Bearbeitungsrechten (Environment Maker, System Customizer) und Miteigentum an Agent, Flows und Connection References in TEST und PROD nur für den Betrieb (Admin-Checkliste P-14, Testfall SI-19). Die Umgebungseinstellung „Block unmanaged customizations“ hilft hier nicht: Ist sie aktiv, lässt sich laut Microsoft kein Copilot-Studio-Agent veröffentlichen (P-15).

### 2.3a Aktionsnamen

Jede Aktion wird direkt nach dem Einfügen auf einen festen ASCII-Namen umbenannt; alle Ausdrücke beziehen sich nur auf diese Namen. Damit hängen die Ausdrücke nicht an der Sprache der Oberfläche. Trigger-Parameter werden als dynamischer Inhalt eingefügt oder über den Schlüssel aus der Codeansicht des Triggers (`text`, `text_1`, `number` …) angesprochen; die Zuordnung dokumentiert der Dienstleister je Flow.

| Name | Aktion |
|---|---|
| `Init_Vars` | Initialize variable (je Variable eine Aktion, Namen `vErfolg` usw.) |
| `O365_GetProfile` | Office 365 Users: Get user profile (V2) bzw. Get my profile (V2) |
| `SP_CreateEntry` | SharePoint: Create item |
| `SP_GetOwnItems` | SharePoint: Get items |
| `SP_GetEntry` | SharePoint: Get item |
| `Check_Entry` | Condition nach `SP_GetEntry` (Eigentum, 2.6) |
| `SP_UpdateEntry` | SharePoint: Update item |
| `SP_DeleteEntry` | SharePoint: Delete item |
| `Map_Lines` | Data Operation: Select |
| `Join_Lines` | Data Operation: Compose |
| `Respond_Agent` | Respond to the agent |
| `Run_Child` | C1: Run a Child Flow |
| `SP_GetChanges` | F5: Get changes for an item or a file (properties only), Fenster des Triggers |
| `Wait_Bundle` | F5: Delay |
| `SP_GetVersions` | F5, F7, `NoraC2_Loeschen`: Send an HTTP request to SharePoint (`…/items(<ID>)/versions`) |
| `O365_GetEditor` | F5, nur C2: Office 365 Users: Get user profile (V2) für den Bearbeiter einer Version |
| `SP_GetEntryNow` | F5: Get item (aktueller Stand) |
| `Notify_Person` | F5: Teams „Post message in a chat or channel“ bzw. Mail |
| `SP_SetMarker` | F5: Send an HTTP request to SharePoint, schreibt nur `GemeldetBisVersion` |

### 2.4 Schreibidentität (wer schreibt in SharePoint)

| Variante | Verbindung der SharePoint-Aktionen | Rechte der Mitarbeitenden auf die Liste |
|---|---|---|
| **S** | Connection Reference auf ein **Dienstkonto** des Auftraggebers (Tool-Einstellung „Maker-provided credentials“) | keine |
| **C1** | Workflow (Verbindung der Person) ermittelt die Identität und ruft je Flow einen **Child Flow** mit Dienstkonto-Verbindung auf (Abschnitt 2.7) | keine |
| **C2** | Verbindung der Person; Liste mit **Elementebene-Berechtigungen** („nur eigene lesen“, „nur eigene bearbeiten“) | Stufe „Nora Mitwirken“ (Mitwirken ohne Löschen) mit Elementebene-Berechtigungen; Wächter F7; Restrisiken siehe `02_Architektur/Architektur-Erlaeuterung.md`, Abschnitt 3.1 |

Der SharePoint-Connector unterstützt keine Service-Principal-Authentifizierung. Das **Dienstkonto** ist ein lizenziertes Benutzerkonto mit Rechten nur auf dieser Liste, ohne Postfachnutzung, mit Conditional-Access-Regel nach Vorgabe der IT. Es wird **in allen Varianten** gebraucht: in S und C1 für F1 bis F4, in jeder Variante für F5 und in C2 für F7. In C2 braucht es, wie Gremium und Ideenmanagement, eine Berechtigungsstufe mit „Override List Behaviors“, sonst sieht es die Einträge der Mitarbeitenden nicht (Setup-Skript, Schalter `-ItemLevelPermissions`).

Zwei Umgebungseinstellungen können Maker-Credentials verhindern; beide klärt der Machbarkeits-Spike (Prüfpunkt S-2):
- „Sharing agents with embedded maker credentials“: Bei „Safe sharing enforced“ kann das Veröffentlichen und Freigeben blockiert sein.
- „Control maker credential options“: Ist nur „End-user credentials“ erlaubt, verlangen alle Tools aller Agenten der Umgebung, auch eingebettete Flows, zur Laufzeit die Anmeldung der Person. Variante S mit Dienstkonto fällt dann aus. Liegt die Umgebung in einer Umgebungsgruppe, gilt die Einstellung der Gruppe.

### 2.5 Eingabeprüfung

Auswahlwerte werden gegen eine feste Liste geprüft. Ungültige Werte führen nicht zum Abbruch. In F1 gilt dann der Standardwert bzw. „leer“, in F3 bleibt der bisherige Wert (Abschnitt 5); in beiden Fällen kommt ein Hinweis in `vHinweise`.

```
KIBezug_ok   = if(contains(createArray('KI','Automation','Hybrid','Keiner','Offen'), trim(coalesce(<KIBezug>,''))), trim(<KIBezug>), 'Offen')
Typ_ok       = if(contains(createArray('Idee','UseCase'), trim(coalesce(<Typ>,''))), trim(<Typ>), 'Idee')
Quelle_ok    = if(contains(createArray('Schnellerfassung','Ideenfindung','Ausarbeitung','Prozess-Scan','Business Case'), trim(coalesce(<Quelle>,''))), trim(<Quelle>), 'Schnellerfassung')
Klasse_ok    = if(contains(createArray('Quick Win','Pilot','Strategisch'), trim(coalesce(<Umsetzungsklasse>,''))), trim(<Umsetzungsklasse>), '')
Nutzen_ok    = if(contains(createArray('gering','mittel','hoch'), trim(coalesce(<Nutzenindikation>,''))), trim(<Nutzenindikation>), '')
Empfehlung_ok= if(contains(createArray('Umsetzen','Pilotieren','Vertiefen','Verwerfen'), trim(coalesce(<Empfehlung>,''))), trim(<Empfehlung>), '')
```

`contains` vergleicht exakt, also auch Groß-/Kleinschreibung und Umlaute. Das ist gewollt.

Längen (abschneiden, Hinweis in `vHinweise`):

| Feld | Maximum |
|---|---|
| Titel | 255 |
| Kurzbeschreibung | 2.000 |
| Bereich, Workshop | 255 (Einzeltext) |
| KIBegruendung | 500 |
| Inhalt, BusinessCase | 20.000 |

Muster: `if(greater(length(x), 20000), substring(x, 0, 20000), x)`.

### 2.6 Ownership-Prüfung (F2 Detail, F3, F4)

```
SP_GetEntry (Id = <EintragID>)        ← im Scope „Pruefen“
Check_Entry  läuft nach SP_GetEntry (erfolgreich, fehlgeschlagen):
  and(equals(outputs('SP_GetEntry')?['statusCode'], 200),
      equals(toLower(coalesce(body('SP_GetEntry')?['EinreicherId'], '#kein-eintrag#')), outputs('OID')))
  nein → vMeldung = 'Eintrag nicht gefunden oder nicht zugänglich.', vEintragID = 0
```

Eine unbekannte Nummer (404) und ein fremder Eintrag ergeben dieselbe Meldung. Meldet die Plattform den Scope trotz behandeltem 404 als fehlgeschlagen, bleibt die Meldung erhalten, weil „Fehler“ eine gesetzte `vMeldung` nicht überschreibt.

### 2.7 Schreibweg C1: Child Flows

Nur wenn E-03 den Schreibweg C1 festlegt.

| Bestandteil | Vorgabe |
|---|---|
| Workflows (vom Agenten aufgerufen) | je F1 bis F4 einer, Trigger „When an agent calls the flow“, Verbindung der Person. Inhalt: `Init_Vars`, `O365_GetProfile` („Get my profile (V2)“), Längenprüfung der Objekt-ID (2.3), `Run_Child` mit Objekt-ID, UPN, Anzeigename und den fachlichen Parametern, `Respond_Agent` mit den Ausgaben des Child Flows. **Keine** SharePoint-Aktion im Workflow |
| Child Flows | `NoraC1_F1` bis `NoraC1_F4`, Trigger „Manually trigger a flow“ mit den Eingaben `OID`, `UPN`, `Name` und den fachlichen Parametern; Antwort über „Respond to a PowerApp or flow“ mit `Erfolg`, `EintragID`, `Meldung`, `Daten`. Inhalt: die komplette Logik aus Abschnitt 3 bis 6 (Prüfen, Ausführen, Fehler) mit der Identität aus den Eingaben statt aus `O365_GetProfile` |
| Verbindungen | im Child Flow für jede Verbindung „Use this connection“ (Dienstkonto) statt „Provided by run-only user“; Connection Reference in der Solution |
| Freigabe | Child Flows nicht mit Mitarbeitenden geteilt, nur in der Solution; Bearbeitungsrechte nur für den Betrieb (P-14) |
| Restrisiko | Der Child Flow vertraut seinen Eingaben. Wer in der Umgebung Flows bearbeiten oder anlegen darf, könnte ihn mit fremder Objekt-ID aufrufen; Gegenmaßnahme wie bei S (2.3) |
| Nachweis | Spike C-3; Testgruppen SI und FL laufen gegen die Workflows |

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

1. Pruefen: Identität (2.3). Titel oder Kurzbeschreibung leer → `vMeldung = 'Titel und Kurzbeschreibung fehlen.'`
2. Pruefen: Eingaben prüfen und kürzen (2.5).
3. Ausfuehren: **SP_CreateEntry** in `PipelineListe`:
   - `Title` = Titel, `Kurzbeschreibung`, `Typ` = Typ_ok, `KIBezug` = KIBezug_ok, `KIBegruendung`, `Quelle` = Quelle_ok, `Bereich`, `Workshop`, `Inhalt`, `Umsetzungsklasse` = Klasse_ok, `Nutzenindikation` = Nutzen_ok, `BusinessCase`, `Empfehlung` = Empfehlung_ok
   - **statisch:** `Status` = `Eingereicht`, `Innovationseinstufung` = `offen`
   - **aus Konfiguration:** `Verantwortlicher` = Umgebungsvariable `Sichtungsstelle`; `NaechsterSchritt` = `concat('Erstsichtung durch ', <Sichtungsstelle>)`
   - **Identität:** `EinreicherId` = outputs('OID'), `Einreicher` = outputs('UPN'), `EinreicherName` = `body('O365_GetProfile')?['displayName']`
4. Ausfuehren: `vErfolg = true`, `vEintragID` = `body('SP_CreateEntry')?['ID']`, `vMeldung` = `concat('Gespeichert unter Nummer ', string(body('SP_CreateEntry')?['ID']), '.')`

Hinweise sammelt der Flow aus 2.5 in `vHinweise`, z. B. ` Hinweis: KI-Bezug "Teilweise" ist kein gültiger Wert und wurde auf "Offen" gesetzt.`

## 4. F2 Eigene Einträge abrufen

**Eingaben:** `Einreicher` (wie F1), `EintragID` (Zahl, optional; 0 oder leer = Übersicht).

**Übersicht** (`EintragID` leer oder 0)

1. Pruefen: Identität.
2. Ausfuehren: **SP_GetOwnItems**: Filter `EinreicherId eq '@{outputs('OID_OData')}'`, Sortierung `Modified desc`, Top = `coalesce(<MaxEintraegeStatus>, 30)`.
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
5. Variablen: keine Einträge → `vErfolg = true`, `vDaten = ''`, `vMeldung = 'Du hast noch keine Einträge.'`; sonst `vErfolg = true`, `vDaten` = outputs('Join_Lines'), `vMeldung` = `concat(string(length(body('SP_GetOwnItems')?['value'])), ' Einträge gefunden.')`

**Detail** (`EintragID` > 0)

1. Pruefen: Identität und Ownership (2.6).
2. Ausfuehren: `vDaten` mit allen Inhaltsfeldern des Eintrags: Nummer, Titel, Typ, Status, Einschätzung Gremium, KI-Bezug mit Begründung, Bereich, Quelle, Workshop, Umsetzungsklasse, Nutzenindikation, Kurzbeschreibung, Business-Case-Ergebnis, Empfehlung mit dem Zusatz „(KI-Vorschlag aus dem Business Case; verbindlich entscheidet das Gremium)“, Rückmeldung, Nächster Schritt, Verantwortlich, zuletzt geändert und `Inhalt` (auf 12.000 Zeichen gekürzt, mit Hinweis bei Kürzung).

Die Bewertungszahlen des Gremiums (`Gremium*`) gibt F2 nicht aus. Ob sie den Einreichenden gezeigt werden, entscheidet der Auftraggeber mit dem Betriebsrat (Entscheidungsregister E-10); bis dahin sieht die Person Einstufung und Rückmeldung.

## 5. F3 Eintrag ergänzen

**Eingaben:** `EintragID` (Zahl, Pflicht), `Einreicher` (wie F1) und optional `Titel`, `Kurzbeschreibung`, `Typ`, `KIBezug`, `KIBegruendung`, `Quelle`, `Bereich`, `Workshop`, `Inhalt`, `InhaltModus` (`anhaengen` | `ersetzen`, Standard `anhaengen`), `Umsetzungsklasse`, `Nutzenindikation`, `BusinessCase`, `Empfehlung`.

**Ablauf**

1. Pruefen: Identität und Ownership (2.6).
2. Pruefen: Status `Umgesetzt` oder `Nicht weiterverfolgt` → `vMeldung = concat('Dieser Eintrag ist abgeschlossen und kann nicht mehr geändert werden. Ansprechpartner: ', coalesce(body('SP_GetEntry')?['Verantwortlicher'], <Sichtungsstelle>), '.')`
3. Pruefen: **nach der Bewertung** (`BewertetAm` gesetzt oder `Innovationseinstufung` ≠ `offen`) gilt:
   - `InhaltModus` = `ersetzen` → `vMeldung = 'Nach der Bewertung kann der Inhalt nur ergänzt, nicht ersetzt werden.'`
   - `Titel`, `Kurzbeschreibung`, `Typ`, `KIBezug`, `KIBegruendung`, `Bereich`, `Workshop` bleiben unverändert, auch wenn Werte übergeben werden; Hinweis ` Titel, Beschreibung und Einordnung bleiben nach der Bewertung unverändert; die Ergänzung ist für das Gremium markiert.`
   - `Inhalt` (nur anhängen), `Quelle`, `Umsetzungsklasse`, `Nutzenindikation`, `BusinessCase`, `Empfehlung` werden geschrieben; zusätzlich `GeaendertNachBewertung` = Ja.
4. Je Textfeld: leerer Parameter = bisherigen Wert behalten. Muster:

```
if(empty(trim(coalesce(<Kurzbeschreibung>, ''))), body('SP_GetEntry')?['Kurzbeschreibung'], <Kurzbeschreibung>)
```

   Je Auswahlfeld: leer oder ungültig = bisherigen Wert behalten, ungültig zusätzlich mit Hinweis. Auswahlspalten liefern ein Objekt, daher `?['Value']`:

```
Typ_neu = if(empty(trim(coalesce(<Typ>,''))), body('SP_GetEntry')?['Typ']?['Value'],
            if(contains(createArray('Idee','UseCase'), trim(<Typ>)), trim(<Typ>), body('SP_GetEntry')?['Typ']?['Value']))
```

   Ebenso für `KIBezug`, `Quelle`, `Umsetzungsklasse`, `Nutzenindikation` und `Empfehlung` mit den Wertelisten aus 2.5. Die Standardwerte aus 2.5 gelten in F3 nicht.
5. `Inhalt` bei `anhaengen`:

```
concat(coalesce(body('SP_GetEntry')?['Inhalt'], ''), decodeUriComponent('%0A%0A'), '--- Ergänzung vom ', formatDateTime(utcNow(), 'dd.MM.yyyy'), ' ---', decodeUriComponent('%0A'), <Inhalt>)
```

   Ergibt das mehr als 20.000 Zeichen: `vMeldung = 'Der Inhalt wäre zu lang. Bitte kürzer zusammenfassen oder ersetzen.'` (nach der Bewertung: `… Bitte kürzer zusammenfassen.`), nicht schreiben.
6. Ausfuehren: **SP_UpdateEntry**. Nie geschrieben werden: `Status`, `StatusVorher`, `Innovationseinstufung`, `Gremium*`, `BewertetAm`, `Erfindungspruefung`, `Rueckmeldung`, `EinreicherId`, `Einreicher`, `EinreicherName`, `Verantwortlicher`, `NaechsterSchritt`; `GeaendertNachBewertung` nur wie in Schritt 3. `Title` immer mitsenden (Pflichtfeld), notfalls mit bisherigem Wert.
7. Ausfuehren: `vErfolg = true`, `vEintragID` = `<EintragID>`, `vMeldung` = `concat('Nummer ', string(<EintragID>), ' ist aktualisiert.')`

## 6. F4 Status ändern

**Eingaben:** `EintragID` (Zahl, Pflicht), `Aktion` (Text, Pflicht: `Pausieren` | `Fortsetzen` | `Zurueckziehen` | `Reaktivieren` | `Loeschen`), `Einreicher` (wie F1).

**Ablauf**

1. Pruefen: Identität und Ownership (2.6).
2. Pruefen: Aktion gegen die Übergangstabelle prüfen (`Datenmodell.md`, Abschnitt 3), einschließlich der Bedingungen für `Loeschen`. Unbekannte Aktion oder unzulässiger Übergang → `vMeldung` = `concat('Das geht für Nummer ', string(<EintragID>), ' im Status "', <Status>, '" nicht. Ansprechpartner: ', coalesce(<Verantwortlicher>, <Sichtungsstelle>), '.')`
3. Ausfuehren (Switch auf `Aktion`):

| Aktion | Update |
|---|---|
| `Pausieren` | `StatusVorher` = bisheriger Status, `Status` = `Pausiert` |
| `Fortsetzen` | `Status` = `StatusVorher_ok`, `StatusVorher` = leer |
| `Zurueckziehen` | `StatusVorher` = `if(equals(Status, 'Pausiert'), StatusVorher, Status)`, `Status` = `Zurückgezogen` |
| `Reaktivieren` | `Status` = `StatusVorher_ok`, `StatusVorher` = leer |
| `Loeschen` | **SP_DeleteEntry**. In C2 hat die Person kein Löschrecht: dort ruft F4 für diesen Zweig einen Child Flow mit Dienstkonto-Verbindung auf (`NoraC2_Loeschen`, Aufbau wie Abschnitt 2.7, Eingaben `EintragID` und OID; der Child Flow prüft Eigentum und Löschbedingungen erneut). Ist das nach Spike C-3 nicht möglich, meldet F4 `Löschen geht hier nicht direkt. Schreib bitte an <Sichtungsstelle>.` und das Ideenmanagement löscht |

`StatusVorher_ok` übernimmt nur einen Status, aus dem die Person pausieren oder zurückziehen darf; alles andere (leer, `Umgesetzt`, `Nicht weiterverfolgt`, ein beliebiger Text) gilt als `Eingereicht`:

```
StatusVorher_ok = if(contains(createArray('Eingereicht','In Prüfung','In Bearbeitung','Pilot'), trim(coalesce(body('SP_GetEntry')?['StatusVorher'],''))), trim(body('SP_GetEntry')?['StatusVorher']), 'Eingereicht')
```

Die Löschprüfung (Schritt 2) wertet `StatusVorher` ebenso nur mit diesen vier Werten aus; ein anderer, nicht leerer Wert verhindert das Löschen. `NoraC2_Loeschen` prüft gleich und lehnt zusätzlich ab, solange F7 den Eintrag nicht vollständig geprüft hat: wenn im Versionsverlauf (`SP_GetVersions`) nach `GeprueftBisVersion` (ermittelt wie in Abschnitt 8; leer: ab Version 1.0) noch eine Version liegt, die nicht vom Dienstkonto stammt (Erkennung über `DienstkontoUpn` wie in Abschnitt 7, Schritt 4), oder wenn die Version `GeprueftBisVersion` nicht mehr im Verlauf steht. Eine Gruppenprüfung braucht der Child Flow nicht: F7 schreibt `GeprueftBisVersion` nach jedem Lauf mit solchen Versionen fort, auch nach Änderungen von Gremium oder Ideenmanagement. Meldung dann: `Die letzte Änderung an Nummer <EintragID> wird noch geprüft. Bitte versuch es in einigen Minuten noch einmal.` Ältere, von F7 bereits geprüfte Versionen sperren das Löschen nicht; entscheidend sind danach die aktuellen Werte wie bei F4. So öffnet in C2 eine direkte Änderung in der Liste, die F7 noch nicht geprüft hat, kein Löschen (SI-21). Nach einem Pausieren oder einer anderen Änderung über Nora ist das Löschen in C2 deshalb erst nach dem nächsten F7-Lauf möglich.

4. Ausfuehren: `vErfolg = true`, `vMeldung` z. B. `Nummer 42 "Messwerte automatisch übernehmen" ist jetzt pausiert.`; bei `Loeschen`: `Nummer 42 ist gelöscht.`

**Plattform-Bestätigung:** In Variante S bei F4 „Ask the end user before running“ aktivieren, damit die Ausführung auch dann eine sichtbare Bestätigung verlangt, wenn das Modell die Rückfrage im Dialog auslässt. In Variante C bestätigt die Person im Dialog. Ein „Pre tool use“-Hook kann einen Aufruf nur blockieren oder Parameter ändern, aber keine Bestätigung der Person einholen. Ob der Harness eine Plattform-Bestätigung bietet, klärt Spike C-9; fehlt sie, wird das Restrisiko in E-03 aufgenommen. Wahlweise blockiert dann ein Hook (Fehlermodus „Stop“) `Loeschen`, und Löschwünsche gehen über das Ideenmanagement. Für F1 und F3 genügt die Bestätigung im Dialog; eine zusätzliche Plattform-Bestätigung würde die Schnellerfassung verdoppeln.

## 7. F5 Rückmeldung bei Änderung (Cloud Flow, kein Agent-Flow)

**Zweck:** Ideen verschwinden nicht in einer Liste. Ändern Gremium oder Ideenmanagement Status, Einstufung oder Rückmeldung, erfährt die einreichende Person es aktiv, mit einer Nachricht pro Bearbeitungsvorgang.

**Ablauf**

1. Trigger SharePoint „When an item or a file is modified“ auf `PipelineListe`, Verbindung Dienstkonto. Parallelität des Triggers: Standard (nicht auf 1 begrenzen). Die Bündelung in Schritt 4 beruht auf dem Versionsverlauf und `GemeldetBisVersion`, nicht auf serieller Ausführung; mit Parallelität 1 würden die Läufe einer Gremiumssitzung je 5 Minuten hintereinander warten. Secure inputs und Secure outputs für Trigger, SharePoint-, HTTP- und Office-365-Users-Aktionen wie in 2.1 (FL-11).
2. `SP_GetChanges` (Since = Trigger Window Start Token, Until = Trigger Window End Token): weiter nur, wenn im Fenster `Status`, `Innovationseinstufung` oder `Rueckmeldung` geändert wurde. Der Bearbeiter der auslösenden Version entscheidet hier nicht: Der Trigger fasst die Änderungen eines Abfrageintervalls zu einem Lauf zusammen, und eine Gremiumsänderung ginge sonst verloren, wenn kurz danach die Person oder das Dienstkonto gespeichert hat.
3. `Wait_Bundle` 5 Minuten. Der Lauf startet erst beim nächsten Abfragezeitpunkt des Triggers. Das Bündelungsfenster reicht deshalb von der ersten Änderung bis Abfrageintervall plus 5 Minuten danach (bei Ausführung aus einer M365-Lizenz bis etwa 10 Minuten, mindestens 5 Minuten). Änderungen innerhalb dieses Fensters ergeben eine Nachricht (FL-12), später gespeicherte eine weitere (FL-13).
4. **Maßgebliche Version bestimmen.** `SP_GetVersions` („Send an HTTP request to SharePoint“ auf `…/items(<ID>)/versions`) liest alle Versionen nach `GemeldetBisVersion` (leer: alle) mit Bearbeiter, `Status`, `Innovationseinstufung` und `Rueckmeldung`. Maßgeblich ist eine Version, wenn sie einen dieser drei Werte gegenüber ihrer unmittelbaren Vorversion ändert **und** ihr Bearbeiter nicht ausgeschlossen ist. Version 1.0 hat keine Vorversion und ist nie maßgeblich. Versionsbezeichnungen werden als Zahl verglichen (`float('10.0')` ist größer als `float('9.0')`), nicht als Text. Ausgeschlossen ist das Dienstkonto (F3 und F4 in S und C1, F5 selbst, F7), erkannt am Anmeldenamen des Bearbeiters der Version (Claims-Form `i:0#.f|membership|<upn>`, bei Bedarf über `…/siteusers/getbyid(<LookupId>)` aufgelöst):

```
not(endsWith(toLower(<Anmeldename des Bearbeiters>), concat('|', toLower(<DienstkontoUpn>))))
```

   Nur C2 ist zusätzlich die einreichende Person ausgeschlossen: `O365_GetEditor` („Get user profile (V2)“ mit dem UPN des Bearbeiters, Verbindung Dienstkonto); ausgeschlossen, wenn `toLower(body('O365_GetEditor')?['id'])` gleich `EinreicherId` ist. Verglichen wird die Objekt-ID, nicht der UPN aus `Einreicher`, damit der Ausschluss auch nach einem Namenswechsel greift (FL-04).

   Entscheidung:
   - Keine maßgebliche Version: Ende ohne Nachricht (nur F3, F4, F7 oder die Person selbst haben geändert).
   - Die jüngste maßgebliche Version ist neuer als die auslösende Version (`triggerOutputs()?['body/{VersionNumber}']`): Ende ohne Nachricht; der Lauf, den diese Version auslöst, sendet. So erzeugen Einstufung, Status und Rückmeldung, die nacheinander gespeichert werden, eine Nachricht mit dem Endstand (FL-12).
   - Sonst sendet dieser Lauf (Schritte 5 bis 8) mit dem aktuellen Stand, auch wenn die Person oder das Dienstkonto inzwischen etwas geändert hat. Eine Änderung der Person, etwa Pausieren über Nora kurz nach der Rückmeldung, verschluckt die Nachricht deshalb nicht, auch nicht im selben Abfrageintervall (FL-20).
5. `SP_GetEntryNow`: aktueller Stand des Eintrags.
6. Empfänger ermitteln: `O365_GetProfile` („Get user profile (V2)“) mit `EinreicherId` → aktueller `userPrincipalName`. Ist die Person nicht mehr auflösbar (ausgeschieden), keine Nachricht; das Ideenmanagement sieht den Eintrag in der Ansicht „Rückmeldung fehlt“ bzw. „Alle Einträge“.
7. `Notify_Person` per Teams („Post message in a chat or channel“ als Flow bot, Chat mit der Person) oder alternativ E-Mail aus einem Funktionspostfach. Text aus `SP_GetEntryNow`:

```
Zu deiner Idee „<Titel>“ (Nummer <ID>) gibt es Neuigkeiten.
Status: <Status> · Einschätzung des Gremiums: <Innovationseinstufung>
<wenn Rückmeldung vorhanden: Rückmeldung: <Rueckmeldung>>
Fragen? Schreib Nora „Wo steht Nummer <ID>?“ oder wende dich an <Verantwortlicher>.
```

8. `SP_SetMarker` („Send an HTTP request to SharePoint“, Verbindung Dienstkonto): `GemeldetBisVersion` = Bezeichnung der jüngsten in Schritt 4 gelesenen Version; kein anderes Feld ändern. Auch ausführen, wenn Schritt 6 keinen Empfänger findet. Spätere Läufe werten nur Versionen danach aus; so entsteht je Bearbeitungsvorgang genau eine Nachricht, auch wenn mehrere Läufe dieselbe Gremiumsänderung sehen. Die neue Version des Dienstkontos löst F5 aus, endet aber in Schritt 2, weil sie Status, Einstufung und Rückmeldung nicht ändert.
9. Keine Nachricht bei Änderungen nur an Bewertungszahlen oder internen Feldern (`Gremium*`, `BewertetAm`, `GeaendertNachBewertung`, `Verantwortlicher`, `NaechsterSchritt`, technische Spalten).

Die Listenvalidierung aus `06_Bewertung/Reviewer-Pfad.md` (vom Setup-Skript standardmäßig gesetzt) verhindert, dass „Nicht weiterverfolgt“ oder „nicht bestätigt“ ohne Rückmeldung gespeichert wird.

**Konten und Lizenz:** Standard-Connectoren, Ausführung unter dem Dienstkonto in allen Varianten (Power-Automate-Nutzungsrecht aus der M365-Lizenz des Kontos); das Konto steht in der Umgebungsvariable `DienstkontoUpn`. Kanal (Teams oder Mail) ist Entscheidung E-11.

## 8. F7 Wächter (nur Schreibweg C2)

**Zweck:** In C2 können Mitarbeitende ihre eigenen Einträge direkt in SharePoint anlegen und bearbeiten, an F1 bis F4 vorbei. F7 begrenzt die Folgen.

| Punkt | Vorgabe |
|---|---|
| Trigger | SharePoint „When an item is created or modified“ auf `PipelineListe`, Verbindung Dienstkonto (Stufe mit „Override List Behaviors“), Parallelität 1. Ein Lauf kann mehrere Versionen umfassen, weil der Trigger in Intervallen abfragt; maßgeblich ist deshalb nicht der Bearbeiter der auslösenden Version, sondern jede Version einzeln (Zeile „Auswertung“). Secure inputs und Secure outputs wie in 2.1 (FL-11) |
| Ausgenommene Bearbeiter | Dienstkonto sowie Mitglieder von `{{GREMIUM_GRUPPE}}`, `{{IDEENMANAGEMENT_GRUPPE}}` und der Besitzergruppe der Site (Gruppenprüfung über Office 365 Groups bzw. Entra ID; Besitzergruppe über „Send an HTTP request to SharePoint“). Maßgeblich ist die Mitgliedschaft zum Zeitpunkt des Laufs; deshalb schreibt F7 `GeprueftBisVersion` auch nach Läufen fort, in denen nur Gremium, Ideenmanagement oder Besitzergruppe geändert haben (Zeile „Auswertung“; Läufe nur mit Versionen des Dienstkontos enden ohne Schreibzugriff). Testdaten und die Übernahme aus v1 laufen unter einem Konto der Besitzergruppe; F7 bleibt dabei eingeschaltet (Datenmodell 8, Testfälle Abschnitt 1). F7 auszuschalten schützt einen Import nicht: Der Trigger holt beim Wiedereinschalten alle Änderungen aus der Pause nach. In Tests mit mehreren Versionen in einem Lauf wird F7 dagegen gezielt aus- und wieder eingeschaltet (Testfälle Abschnitt 8) |
| Auswertung | F7 wertet jede Version nach `GeprueftBisVersion` einzeln und in ihrer Reihenfolge aus (`SP_GetVersions`). `GeprueftBisVersion` liest F7 aus der jüngsten Version, in der das Dienstkonto diesen Wert geändert hat; eine direkte Änderung der Person an der Spalte zählt nicht. Leer: ab Version 1.0. Dabei führt F7 einen **gültigen Stand**: Ausgangspunkt ist der Stand der Version `GeprueftBisVersion`. Versionen ausgenommener Bearbeiter übernehmen ihre Änderungen gegenüber der unmittelbaren Vorversion in den gültigen Stand. Versionen anderer Bearbeiter (in C2 die einreichende Person, auch über F3 und F4 mit ihrer Verbindung) prüft F7 nach den folgenden Zeilen. F7 schreibt `GeprueftBisVersion` in jedem Lauf, der mindestens eine Version enthält, die nicht vom Dienstkonto stammt, auch wenn alle diese Versionen von Gremium, Ideenmanagement oder Besitzergruppe stammen. So wird jede Version im nächsten Abfrageintervall mit der Gruppenmitgliedschaft dieses Zeitpunkts bewertet und nicht Wochen später, wenn ein Gremiumsmitglied oder das Importkonto die Gruppe verlassen haben kann (SI-23). Läufe, die nur Versionen des Dienstkontos enthalten (F7 selbst, Marker von F5), enden ohne Schreibzugriff; so entsteht keine Schleife |
| Unvollständiger Verlauf | Steht die Version `GeprueftBisVersion` (bei leerem Wert Version 1.0) nicht mehr im Verlauf, weil SharePoint ältere Versionen über dem Versionslimit gelöscht hat, setzt F7 keine Startwerte und nimmt auch nicht die älteste vorhandene Version als Ausgangspunkt. Ausgangspunkt ist die letzte Version eines ausgenommenen Bearbeiters, die vor der ersten noch vorhandenen Version eines anderen Bearbeiters liegt; ab dort wertet F7 wie oben aus. Beginnt der vorhandene Verlauf mit einer Version eines anderen Bearbeiters, schreibt F7 nur `GeprueftBisVersion`. In beiden Fällen meldet F7 dem Ideenmanagement „Versionsverlauf unvollständig, bitte prüfen“ mit der Nummer des Eintrags. Das Versionslimit der Liste (Datenmodell 4) ist so bemessen, dass der Fall im Betrieb nicht eintritt (SI-24) |
| Neuer Eintrag | Steht Version 1.0 im Verlauf und stammt sie nicht von einem ausgenommenen Bearbeiter, gilt vor ihr der Startstand wie F1: Identitätsfelder aus dem Ersteller (`Author` → „Get user profile (V2)“ → `EinreicherId`, `Einreicher`, `EinreicherName`), `Status` = `Eingereicht`, `StatusVorher` leer, `Innovationseinstufung` = `offen`, Gremiumsfelder, `BewertetAm`, `Erfindungspruefung`, `Rueckmeldung` leer, `GeaendertNachBewertung` = Nein, `Verantwortlicher` und `NaechsterSchritt` wie F1. Version 1.0 und spätere Versionen derselben Person werden gegen diesen Stand geprüft; inhaltliche Felder bleiben, Auswahlwerte nach 2.5 (SI-17) |
| Geschützte Felder | `Innovationseinstufung`, `Gremium*`, `BewertetAm`, `Erfindungspruefung`, `Rueckmeldung`, `Verantwortlicher`, `NaechsterSchritt`, `EinreicherId`, `Einreicher`, `EinreicherName`, `GemeldetBisVersion`, `GeprueftBisVersion`: Änderungen aus Versionen der Person gehen nicht in den gültigen Stand ein. Ändert ein ausgenommener Bearbeiter das Feld in einer späteren Version, gilt sein Wert |
| Status und `StatusVorher` | `StatusVorher` setzt nur F7 bzw. F4, nie die Person. Eine Statusänderung in einer Version der Person geht nur in den gültigen Stand ein, wenn sie ein zulässiger Übergang nach `Datenmodell.md`, Abschnitt 3, ausgehend vom gültigen Status ist. F7 setzt dann `StatusVorher` wie F4 (Abschnitt 6): `Pausieren` → bisheriger gültiger Status; `Zurueckziehen` → aus `Pausiert` das gültige `StatusVorher`, sonst der gültige Status; `Fortsetzen` und `Reaktivieren` gelten nur, wenn der neue Status `StatusVorher_ok` des gültigen Stands entspricht, danach `StatusVorher` leer. Unzulässige Übergänge und Änderungen nur an `StatusVorher` gehen nicht ein. Änderungen über F4 sind zulässige Übergänge und bleiben deshalb unverändert |
| `GeaendertNachBewertung` | In Versionen der Person geht ein Wechsel auf Ja ein, ein Wechsel von Ja auf Nein nicht (so bleibt die Markierung aus F3 erhalten). War der gültige Stand vor der Version bewertet (`BewertetAm` gesetzt oder `Innovationseinstufung` ≠ `offen`), wird `GeaendertNachBewertung` = Ja bei jeder inhaltlichen Änderung der Person: `Title`, `Kurzbeschreibung`, `Typ`, `KIBezug`, `KIBegruendung`, `Bereich`, `Workshop`, `Inhalt`, `Quelle`, `Umsetzungsklasse`, `Nutzenindikation`, `BusinessCase`, `Empfehlung`. Direkte Änderungen an Titel, Beschreibung oder Einordnung nach der Bewertung setzt F7 nicht zurück; das Gremium sieht sie in der Ansicht „Geändert nach Bewertung“ und im Versionsverlauf |
| Schreiben | Nach der letzten Version schreibt F7 in einem Schreibzugriff alle Felder, deren aktueller Wert vom gültigen Stand abweicht, und `GeprueftBisVersion` = Bezeichnung der letzten ausgewerteten Version; weicht kein Feld ab, nur `GeprueftBisVersion`. Vorher prüft F7 den gültigen Stand gegen die Listenvalidierung (Rückmeldung Pflicht bei `Nicht weiterverfolgt` oder `nicht bestätigt`, `06_Bewertung/Reviewer-Pfad.md`). Fehlt danach die Rückmeldung, schreibt F7 den gültigen Stand mit dem festen Text `concat('Die Rückmeldung folgt. Fragen beantwortet ', <Sichtungsstelle>, '.')` in `Rueckmeldung` (Umgebungsvariable `Sichtungsstelle`) und meldet den Konflikt dem Ideenmanagement. So scheitert kein Lauf an der Validierung, kein Text der Person bleibt in einem geschützten Feld, und Bewertung und Status stehen wieder auf dem gültigen Stand; die Löschprüfung in Abschnitt 6 stützt sich darauf. Beispiele: Bewertet das Gremium und ändert die Person kurz danach den Titel, bleibt die Bewertung stehen und `GeaendertNachBewertung` wird Ja. Ändert die Person die Einstufung und speichert das Gremium kurz danach eine Rückmeldung, setzt F7 die Einstufung zurück und die Rückmeldung bleibt (SI-22) |
| Meldung | jedes Rücksetzen an das Ideenmanagement (Teams oder Mail, ohne Freitext der Person) |
| Schleifen | Änderungen von F7 selbst laufen unter dem Dienstkonto; F7 wertet sie nicht aus, F5 meldet sie nicht |
| Nachweis | Testfälle SI-16 bis SI-18, SI-21 bis SI-24, FL-17 (C2); den Detailaufbau legt der Dienstleister im Spike-Bericht vor, wenn C2 gewählt wird |

## 9. Lizenz- und Kostenhinweise

- Variante S: Agent Flows werden über Copilot Studio abgerechnet (keine eigene Power-Automate-Lizenz nötig) und verbrauchen Copilot Credits. Generative Antworten sind für Nutzende mit Microsoft-365-Copilot-Lizenz in Copilot Chat, Teams und SharePoint laut Microsoft nicht kostenpflichtig; ob und wie das für Agent-Flow-Aktionen gilt, klärt der Spike mit dem Lizenzverantwortlichen. Abrechnung erst nach dem Veröffentlichen.
- Variante C: Workflows und Agent verbrauchen Copilot Credits ab der Bauphase, auch beim Testen; eine Microsoft-365-Copilot-Lizenz deckt diese Agenten nicht ab. Child Flows (C1) sind normale Cloud Flows unter dem Dienstkonto.
- F5, F6 und F7 sind normale Cloud Flows.

Die Kostenschätzung je Variante ist Teil des Spike-Berichts.

## 10. Abnahmerelevante Prüfungen (Kurzfassung)

| Nr. | Prüfung | Erwartung |
|---|---|---|
| FL-01 | F2 mit gültiger Identität | nur eigene Einträge |
| FL-02 | F2/F3/F4 mit fremder `EintragID` | `Eintrag nicht gefunden oder nicht zugänglich.`, keine Änderung; im Ausführungsverlauf lief nach der Ablehnung keine SharePoint-Schreibaktion |
| FL-03 | UPN mit Apostroph (z. B. `o'neill@…`) | Profil wird aufgelöst, Einträge werden gefunden |
| FL-04 | UPN geändert (Namenswechsel, gleiche Objekt-ID) | eigene Einträge bleiben sichtbar und änderbar |
| FL-05 | leere Identität | Identitätsmeldung; im Ausführungsverlauf lief keine SharePoint-Schreibaktion |
| FL-06 | F4 `Fortsetzen` auf `Umgesetzt` | abgelehnt mit Ansprechpartner |
| FL-07 | F4 `Loeschen` nach Bewertung, Status `In Prüfung` (Testdaten: „Unterweisungsnachweise zentral pflegen“) | abgelehnt |
| FL-08 | F1 mit ungültigem Auswahlwert | gespeichert mit Standardwert, Hinweis |
| FL-09 | F3 ohne Felder außer ID | keine Änderung an Inhalten und Auswahlwerten (z. B. `Typ` bleibt `UseCase`), Erfolg |
| FL-10 | Antwortzeit | jede Antwort < 100 s, Ziel < 10 s |
| FL-11 | Ausführungsverlauf je Flow (F1 bis F5, bei C2 auch F7, bei C auch die Child Flows), alle Aktionen einschließlich Trigger und Antwort | keine Freitexte und keine Personendaten sichtbar |
| FL-12 | Gremium speichert Einstufung, Status und Rückmeldung nacheinander innerhalb von 2 Minuten | genau eine Nachricht an die einreichende Person, mit dem Endstand |
| FL-13 | Rückmeldung wird nachgetragen, nachdem die erste Nachricht bei der Person eingegangen ist | eine weitere Nachricht mit der Rückmeldung |
| FL-14 | Person ändert eigenen Eintrag über F3/F4 (C2: auch direkt in der Liste) | keine Nachricht |
| FL-15 | F4: `In Bearbeitung` (nicht bewertet; Testdaten: „Besprechungsräume automatisch freigeben“) → `Pausieren` → `Loeschen` | Löschen abgelehnt |
| FL-16 | F4: `Pilot` → `Zurueckziehen` → `Reaktivieren` | Status wieder `Pilot` |
| FL-17 | F3 nach Bewertung mit neuem Titel, `Inhalt` und `InhaltModus` = `anhaengen` (C2: nach Abschluss von F7 prüfen) | Inhalt angehängt, Titel unverändert, `GeaendertNachBewertung` = Ja, Hinweis; mit `ersetzen` abgelehnt |
| FL-18 | F3 mit `Quelle` = `Ausarbeitung` bzw. ungültigem Auswahlwert | `Quelle` geschrieben; ungültiger Wert behält den bisherigen Wert, Hinweis |
| FL-19 | am Ende der Testreihe: F4 `Loeschen` aus `Eingereicht` (Testdaten: „Prüfmittelausleihe per QR-Code“) und aus `Pausiert` (`StatusVorher` = `In Prüfung`, Testdaten: „Besucheranmeldung am Empfang digitalisieren“), jeweils nicht bewertet; C2: vorher den F7-Lauf nach der letzten Änderung an diesen Einträgen abwarten; zusätzlich `NoraC2_Loeschen` direkt mit der `EintragID` von „Kalibriertermine im Teamkalender“ (Eintrag von A, nach Datenmodell 3 löschbar) und der Objekt-ID von B aufrufen | gelöscht, Eintrag im Papierkorb; C2-Aufruf abgelehnt mit `Eintrag nicht gefunden oder nicht zugänglich.`, „Kalibriertermine im Teamkalender“ weiterhin vorhanden |
| FL-20 | Gremium speichert Status und Rückmeldung, die Person pausiert den Eintrag innerhalb von 5 Minuten über Nora; zweiter Lauf: Rückmeldung und Pausieren bei ausgeschaltetem F5, danach F5 einschalten (Testfälle Abschnitt 8) | je Lauf genau eine Nachricht an die Person, mit dem Endstand (Status `Pausiert`, Rückmeldung) |

Vollständige Testfälle: `07_Test-und-Abnahme/Testfaelle.md`.
