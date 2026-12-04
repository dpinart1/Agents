# Datenmodell: SharePoint-Liste „Innovations-Pipeline“

Stand: 04.12.2026 · Version 2.0 · verbindliche Quelle für Liste, Flows, Prompts und Tests

Diese Datei ist die einzige Quelle der Wahrheit für Spaltennamen und Auswahlwerte. Das PnP-Skript (`Innovations-Pipeline-Setup.ps1`), die Flow-Spezifikation, die Agenten-Anweisungen und die Testfälle verwenden exakt diese Schreibweisen. Ändert sich ein Wert, wird er hier zuerst geändert und danach in allen anderen Dateien.

## 1. Grundsätze

1. **Eine Liste, ein Eintrag pro Idee.** Eine Idee reift im selben Eintrag (Typ `Idee` → `UseCase`). Ausarbeitungen aktualisieren den bestehenden Eintrag über Flow F3 und legen keinen neuen an.
2. **Interne Namen sind ASCII ohne Leerzeichen.** Anzeigenamen dürfen Umlaute enthalten. Flows greifen nur auf interne Namen zu.
3. **Auswahlwerte sind zeichengleich** in Liste, Flows, Prompts und Testfällen, einschließlich Umlauten und Groß-/Kleinschreibung.
4. **Die Liste wird per Skript angelegt, nicht von Hand und nicht per Excel-Import.** Nur so sind die internen Namen in jedem Tenant gleich. Eine nachgebaute Liste hat andere interne Namen und bricht die Flows und die Data-Source-Umgebungsvariablen.
5. **Bewertet wird die Idee, nie die Person.** Es gibt keine Spalte, Ansicht oder Auswertung, die Ideen, Scores oder Aktivität je Person zusammenfasst (siehe `08_Governance`).
6. **KI-Ersteinschätzungen werden als solche geführt.** Spalten, die ein Agent befüllt, sind als „KI-Ersteinschätzung“ gekennzeichnet. Verbindliche Felder setzt nur ein Mensch (Gremium oder Ideenmanagement).
7. **Vorläufige Punktwerte aus dem Gespräch werden nicht gespeichert.** Nora darf auf Wunsch eine vorläufige Einschätzung (Neuartigkeit, Wert, Machbarkeit) im Dialog nennen. In die Liste geht sie nicht. Das hält KI-Scores aus den Datensätzen heraus, die mit einer Person verknüpft sind.

## 2. Spalten

Legende Schreiber: **A** = Agent über Flow (F1/F3/F4), **S** = System bzw. Flow automatisch, **G** = Gremium/Ideenmanagement direkt in der Liste.

„Pflicht“ ist fachlich gemeint und wird von den Flows durchgesetzt. In SharePoint selbst ist nur `Title` als Pflichtfeld markiert; weitere Pflichtfelder würden „Update item“ zwingen, bei jeder Änderung alle Pflichtwerte neu zu senden.

### 2.1 Inhalt der Idee

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Titel | `Title` | Einzeltext (255) | ja | A | max. 80 Zeichen empfohlen, in den Worten der Person |
| Typ | `Typ` | Auswahl | ja | A | `Idee` · `UseCase` (Standard `Idee`) |
| Kurzbeschreibung | `Kurzbeschreibung` | Mehrzeilig, nur Text | ja | A | 1 bis 3 Sätze |
| Inhalt | `Inhalt` | Mehrzeilig, nur Text | nein | A | Ergebnis einer Ausarbeitung (Markdown als Text), max. 20.000 Zeichen |
| Bereich | `Bereich` | Einzeltext | nein | A | Organisationseinheit oder Ablauf, z. B. „Labor Elektro“, „Auftragsannahme“ |
| Quelle | `Quelle` | Auswahl | ja | A | `Schnellerfassung` · `Ideenfindung` · `Ausarbeitung` · `Prozess-Scan` · `Business Case` |
| Workshop | `Workshop` | Einzeltext | nein | A | Name einer moderierten Ideenfindung, falls zutreffend |

### 2.2 KI-Ersteinschätzung (Agent, vorläufig)

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| KI-Bezug | `KIBezug` | Auswahl | ja | A | `KI` · `Automation` · `Hybrid` · `Keiner` · `Offen` (Standard `Offen`) |
| KI-Bezug Begründung | `KIBegruendung` | Mehrzeilig, nur Text | nein | A | ein Satz: woran die Einschätzung festgemacht ist |
| Umsetzungsklasse | `Umsetzungsklasse` | Auswahl | nein | A | `Quick Win` · `Pilot` · `Strategisch` · leer |
| Nutzenindikation | `Nutzenindikation` | Auswahl | nein | A | `gering` · `mittel` · `hoch` · leer |
| Business-Case-Ergebnis | `BusinessCase` | Mehrzeilig, nur Text | nein | A | nur ECHO: kompaktes Ergebnis (z. B. Go/No-Go, Machbarkeit/Wert/Risiko 1–5, Kernaussage) |
| Empfehlung | `Empfehlung` | Auswahl | nein | A (nur ECHO) / G | `Umsetzen` · `Pilotieren` · `Vertiefen` · `Verwerfen` · leer |

Bedeutung der Umsetzungsklasse (in Nutzersprache): `Quick Win` = mit vorhandenen Werkzeugen in etwa 2 bis 4 Wochen machbar; `Pilot` = erst ausprobieren, etwa 6 bis 12 Wochen; `Strategisch` = größeres Vorhaben mit Integration, etwa 3 bis 6 Monate.

Bedeutung KI-Bezug: `KI` = Kern ist Verstehen, Bewerten oder Erzeugen von Inhalten; `Automation` = regelbasierte Abläufe ohne KI-Urteil; `Hybrid` = Automatisierung mit KI-Entscheidungspunkten; `Keiner` = organisatorische oder fachliche Verbesserung ohne Technikschwerpunkt; `Offen` = noch nicht einschätzbar.

### 2.3 Prozess und Rückmeldung

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Status | `Status` | Auswahl | ja | S / A (F4) / G | `Eingereicht` · `In Prüfung` · `In Bearbeitung` · `Pilot` · `Umgesetzt` · `Pausiert` · `Zurückgezogen` · `Nicht weiterverfolgt` (Standard `Eingereicht`) |
| Status vor Pause | `StatusVorPause` | Einzeltext | nein | S (F4) | technisch: merkt den Status beim Pausieren, damit „Fortsetzen“ ihn wiederherstellt. In Ansichten ausblenden |
| Verantwortlich | `Verantwortlicher` | Einzeltext | nein | S / G | Rolle oder Stelle für den nächsten Schritt; F1 setzt den Konfigurationswert `Sichtungsstelle` |
| Nächster Schritt | `NaechsterSchritt` | Mehrzeilig, nur Text | nein | S / G | F1 setzt „Erstsichtung durch <Sichtungsstelle>“ |
| Rückmeldung | `Rueckmeldung` | Mehrzeilig, nur Text | nein | G | Rückmeldung an die einreichende Person. **Pflicht** (Prozessregel), wenn Status `Nicht weiterverfolgt` oder Einstufung `nicht bestätigt` gesetzt wird |

### 2.4 Bewertung durch das Gremium (verbindlich, nur Menschen)

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Innovationseinstufung | `Innovationseinstufung` | Auswahl | ja | S / G | `offen` · `bestätigt` · `nicht bestätigt` (Standard `offen`) |
| Bewertung Neuartigkeit | `GremiumNeuartigkeit` | Zahl (0 Dezimalen, 1–5) | nein | G | verankerte Skala siehe `06_Bewertung/Reviewer-Pfad.md` |
| Bewertung Wert | `GremiumWert` | Zahl (1–5) | nein | G | dto. |
| Bewertung Machbarkeit | `GremiumMachbarkeit` | Zahl (1–5) | nein | G | dto. |
| Bewertet am | `BewertetAm` | Datum | nein | G | Datum der Einstufung |
| Erfindungsprüfung | `Erfindungspruefung` | Ja/Nein | nein | G | `Ja`, wenn das Gremium eine mögliche Diensterfindung sieht und den Meldeweg angestoßen hat. Setzt nie ein Agent |

### 2.5 Identität

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Einreicher-ID | `EinreicherId` | Einzeltext (36) | ja | S (F1) | **Eigentümerschlüssel:** Entra-Objekt-ID der angemeldeten Person, kleingeschrieben. Der Flow löst sie serverseitig auf (Flow-Spezifikation 2.3). **Indiziert.** Kommt nie vom Sprachmodell |
| Einreicher | `Einreicher` | Einzeltext | ja | S (F1) | UPN zum Zeitpunkt der Einreichung, kleingeschrieben. Nur zur Kontaktaufnahme, **nicht** für Berechtigungen |
| Einreicher Name | `EinreicherName` | Einzeltext | nein | S (F1) | Anzeigename aus dem Profil, nur zur Kontaktaufnahme durch das Ideenmanagement |

Systemspalten von SharePoint, die genutzt werden: `ID` (Eintragsnummer, wird Nutzenden als „Nummer 42“ genannt), `Created`, `Modified` (Anzeige „zuletzt geändert“), Versionsverlauf.

Bewusst **nicht** enthalten:
- **Personenspalte** für den Einreicher. Der Abgleich läuft über die Entra-Objekt-ID als Text. Microsoft rät davon ab, Berechtigungen an E-Mail oder UPN zu knüpfen, weil sich beide ändern und neu vergeben werden können; die Objekt-ID bleibt bei Namenswechsel gleich und wird nicht wiederverwendet. Text statt Personenspalte hält Filter und Ownership-Prüfung einfach und macht einen späteren Wechsel auf Dataverse leichter.
- **Mitwirkende.** Namen weiterer Personen sind Daten Dritter. Gruppeneinreichungen werden über `Workshop` und den Bereich zugeordnet. Wie Miturheberschaft (Prämien, ArbnErfG) erfasst wird, entscheidet der Auftraggeber (Entscheidungsregister E-14).
- **Vorläufige KI-Punktwerte** (siehe Grundsatz 7).
- **Stimmungs- oder Engagementwerte** jeglicher Art.

## 3. Statusübergänge

Nutzende können über Nora (Flow F4) nur diese Übergänge auslösen. Der Flow prüft sie serverseitig, unabhängig davon, was das Modell übergibt.

| Aktion | Erlaubt aus Status | Ergebnis |
|---|---|---|
| `Pausieren` | `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot` | Status `Pausiert`, `StatusVorPause` = bisheriger Status |
| `Fortsetzen` | `Pausiert` | Status = `StatusVorPause` (leer → `Eingereicht`), `StatusVorPause` geleert |
| `Zurueckziehen` | `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot`, `Pausiert` | Status `Zurückgezogen` |
| `Reaktivieren` | `Zurückgezogen` | Status `Eingereicht` |
| `Loeschen` | `Eingereicht`, `Pausiert`, `Zurückgezogen`, **und** `Innovationseinstufung` = `offen` **und** `BewertetAm` leer | Eintrag wird gelöscht (Papierkorb der Site) |

Alle anderen Übergänge (`In Prüfung`, `In Bearbeitung`, `Pilot`, `Umgesetzt`, `Nicht weiterverfolgt`) setzt ausschließlich das Gremium bzw. Ideenmanagement in der Liste. Aus `Umgesetzt` und `Nicht weiterverfolgt` gibt es keine Nutzeraktion; Nora verweist auf die verantwortliche Stelle.

Ergänzen (Flow F3) ist erlaubt, solange der Status nicht `Umgesetzt` oder `Nicht weiterverfolgt` ist.

## 4. Listeneinstellungen

| Einstellung | Wert | Grund |
|---|---|---|
| Versionsverlauf | an, 50 Hauptversionen | Nachvollziehbarkeit: Änderungen über Nora erscheinen mit dem Dienstkonto als Bearbeiter und sind immer Aktionen der einreichenden Person (nur sie darf über die Flows ändern); Änderungen des Gremiums erscheinen mit dem Namen des Mitglieds |
| Inhaltsgenehmigung | aus | Flows schreiben direkt |
| Anlagen | aus | Dateien gehören nicht in die Liste; Ausarbeitungen stehen in `Inhalt` |
| Elementebene-Berechtigungen | nur bei Variante C2 (siehe `02_Architektur`) | sonst nicht nötig |
| Index | `EinreicherId`, `Status` | Filter der Flows und der Gremiumsansicht |
| Navigation | Liste nicht im Schnellstart | Mitarbeitende greifen nur über Nora zu |
| Mehrzeilige Felder | „Änderungen anhängen“ aus, nur Text (kein Rich Text) | saubere Übergabe an Flows |

### 4.1 Ansichten

| Ansicht | Filter | Spalten | Zweck |
|---|---|---|---|
| `Zu bewerten` | `Innovationseinstufung` = `offen` und `Status` ≠ `Zurückgezogen` | Titel, Typ, KI-Bezug, Kurzbeschreibung, Umsetzungsklasse, Nutzenindikation, Status, Bereich, Created | Arbeitsliste des Gremiums. **Ohne** Einreicher-Spalten (Bewertung der Idee, nicht der Person) |
| `Alle Einträge` | keiner | alle außer `StatusVorPause` | Ideenmanagement |
| `Rückmeldung fehlt` | (`Status` = `Nicht weiterverfolgt` oder `Innovationseinstufung` = `nicht bestätigt`) und `Rueckmeldung` leer | Titel, Status, Innovationseinstufung, Rueckmeldung | Prozesskontrolle Rückmeldepflicht |

Nicht angelegt werden Ansichten, die nach Einreicher gruppieren oder zählen.

## 5. Berechtigungen

| Rolle | Recht auf die Liste | Umsetzung |
|---|---|---|
| Mitarbeitende | **keins** (Variante S und C1); nur eigene Elemente (Variante C2) | Zugriff ausschließlich über Nora und Flows |
| Dienstkonto der Flows | Bearbeiten nur auf dieser Liste (inkl. Löschen für F4 `Loeschen`) | eigene Berechtigungsstufe auf Listenebene, Vererbung unterbrochen |
| Gremium (AI Council) | eigene Berechtigungsstufe „Bewerten“: Elemente anzeigen und bearbeiten, **nicht löschen** | Sicherheitsgruppe `{{GREMIUM_GRUPPE}}` |
| Ideenmanagement / Pipeline-Pflege | Bearbeiten | Sicherheitsgruppe `{{IDEENMANAGEMENT_GRUPPE}}` |
| Führungskräfte | kein Standardzugriff | Auswertungen nur aggregiert und ohne Personenbezug (BV-Regel) |
| Administration | Vollzugriff | Site-Besitzer |

Löschfristen und Anonymisierung regelt das Löschkonzept (`08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`, Abschnitt Löschkonzept). Die Umsetzung erfolgt als geplanter Flow; die Fristen sind Konfigurationswerte des Auftraggebers.

## 6. Wissensbibliothek „Nora-Wissen“

Eigene Dokumentbibliothek auf derselben Site (oder einer eigenen Site), getrennt von der Liste. Inhalte als DOCX oder PDF, keine Excel-Dateien. Die Pipeline-Liste wird **nicht** als Wissensquelle eingebunden: Wissensquellen werden mit den Rechten der Nutzenden abgefragt, und die Liste enthält personenbezogene Daten. Mindestinhalt siehe `05_Wissensbasis/Wissensbasis-Mindestumfang.md`.

## 7. Konfigurationswerte (vom Auftraggeber zu setzen)

| Schlüssel | Bedeutung | Beispiel (fiktiv) | Ablage |
|---|---|---|---|
| `SharePointSite` | Site der Liste | `https://contoso.sharepoint.com/sites/innovation` | Umgebungsvariable (Data source) |
| `PipelineListe` | Liste | `Innovations-Pipeline` | Umgebungsvariable (Data source) |
| `WissensUrl` | Bibliothek für Wissensquelle | `https://contoso.sharepoint.com/sites/innovation/Nora-Wissen` | Umgebungsvariable (Text), sofern im Harness verfügbar |
| `Sichtungsstelle` | wer neue Einträge sichtet | `Team Ideenmanagement` | Umgebungsvariable (Text) |
| `SichtungsfristText` | Servicezusage in Worten | `innerhalb von zwei Wochen` | Umgebungsvariable (Text) und Prompt-Platzhalter |
| `KontaktInnovation` | Rückfallkontakt | `ideen@contoso.example` | Prompt-Platzhalter |
| `MaxEintraegeStatus` | max. Zeilen in F2 | `30` | Umgebungsvariable (Zahl/Decimal) |

Die vollständige Liste der Prompt-Platzhalter steht in `03_Agenten/Nora/Konfigurationswerte.md`.

## 8. Übernahme einer bestehenden v1-Liste

Existiert im Zieltenant bereits eine Liste nach dem v1-Schema, wird sie nicht umgebaut, sondern eine neue v2-Liste per Skript angelegt und der Bestand einmalig übertragen (Flow oder PnP-Skript des Dienstleisters, Leistungsposition „Kann“). Zuordnung:

| v1 (intern) | v2 (intern) | Regel |
|---|---|---|
| `Title`, `Typ`, `Kurzbeschreibung`, `Inhalt`, `Verantwortlicher`, `NaechsterSchritt` | gleich | unverändert |
| `AIBezug` | `KIBezug` | Wert unverändert; leer → `Offen` |
| `Prioritaet` | `Umsetzungsklasse` | Wert unverändert |
| `Empfehlung` | `Empfehlung` | unverändert |
| `Bewertung` | `BusinessCase` bzw. `Inhalt` | Ergebnisse aus ECHO nach `BusinessCase`; alle anderen Bewertungstexte (z. B. Business-Value-Score aus QWEN) als Abschnitt „Bewertung (v1)“ an `Inhalt` anhängen |
| `Status` | `Status` | `Abgelehnt` → `Nicht weiterverfolgt`; ASCII-Schreibweisen wie `In Pruefung` → `In Prüfung` |
| `Innovationseinstufung` | `Innovationseinstufung` | `abgelehnt` → `nicht bestätigt` |
| `Einreicher` (E-Mail) | `Einreicher`, `EinreicherId`, `EinreicherName` | E-Mail per Office 365 Users auflösen: UPN, Objekt-ID, Anzeigename. Nicht auflösbar (ausgeschieden) → `EinreicherId` leer, Eintrag nur für das Ideenmanagement sichtbar; Löschkonzept beachten |
| `LetzteAktualisierung` | entfällt | `Modified` der neuen Liste |
| – | `Quelle` | leer lassen |

Vor der Übernahme mit Datenschutz klären, ob Altbestände nach dem Löschkonzept zuerst bereinigt werden.
