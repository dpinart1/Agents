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
7. **Vorläufige Punktwerte werden nicht gespeichert, auch nicht aus dem Business Case.** Nora darf auf Wunsch eine vorläufige Einschätzung (Neuartigkeit, Wert, Machbarkeit) im Dialog nennen, gekennzeichnet als KI-Einschätzung. In die Liste geht sie nicht; ECHO speichert eine begründete Tendenz in Worten. Das hält KI-Scores aus den Datensätzen heraus, die mit einer Person verknüpft sind.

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
| Bereich | `Bereich` | Einzeltext (255) | nein | A | Organisationseinheit oder Ablauf, z. B. „Labor Elektro“, „Auftragsannahme“ |
| Quelle | `Quelle` | Auswahl | ja | A | `Schnellerfassung` · `Ideenfindung` · `Ausarbeitung` · `Prozess-Scan` · `Business Case`. Herkunft des aktuellen Stands: F1 setzt die Quelle der Erfassung, F3 die der letzten Vertiefung |
| Workshop | `Workshop` | Einzeltext (255) | nein | A | Name einer moderierten Ideenfindung, falls zutreffend |

### 2.2 KI-Ersteinschätzung (Agent, vorläufig)

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| KI-Bezug | `KIBezug` | Auswahl | ja | A | `KI` · `Automation` · `Hybrid` · `Keiner` · `Offen` (Standard `Offen`) |
| KI-Bezug Begründung | `KIBegruendung` | Mehrzeilig, nur Text | nein | A | ein Satz: woran die Einschätzung festgemacht ist |
| Umsetzungsklasse | `Umsetzungsklasse` | Auswahl | nein | A | `Quick Win` · `Pilot` · `Strategisch` · leer |
| Nutzenindikation | `Nutzenindikation` | Auswahl | nein | A | `gering` · `mittel` · `hoch` · leer |
| Business-Case-Ergebnis | `BusinessCase` | Mehrzeilig, nur Text | nein | A | nur ECHO: kompaktes Ergebnis in Worten, **ohne Zahlenwerte**: Tendenz Go oder No-Go mit Begründung, größte Annahme, Kernaussage in einem Satz |
| Empfehlung | `Empfehlung` | Auswahl | nein | A (nur ECHO) / G | `Umsetzen` · `Pilotieren` · `Vertiefen` · `Verwerfen` · leer. KI-Vorschlag aus dem Business Case; verbindlich entscheidet das Gremium. F2 gibt ihn mit diesem Zusatz aus |

Bedeutung der Umsetzungsklasse (in Nutzersprache): `Quick Win` = mit vorhandenen Werkzeugen in etwa 2 bis 4 Wochen machbar; `Pilot` = erst ausprobieren, etwa 6 bis 12 Wochen; `Strategisch` = größeres Vorhaben mit Integration, etwa 3 bis 6 Monate.

Bedeutung KI-Bezug: `KI` = Kern ist Verstehen, Bewerten oder Erzeugen von Inhalten; `Automation` = regelbasierte Abläufe ohne KI-Urteil; `Hybrid` = Automatisierung mit KI-Entscheidungspunkten; `Keiner` = organisatorische oder fachliche Verbesserung ohne Technikschwerpunkt; `Offen` = noch nicht einschätzbar.

### 2.3 Prozess und Rückmeldung

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Status | `Status` | Auswahl | ja | S / A (F4) / G | `Eingereicht` · `In Prüfung` · `In Bearbeitung` · `Pilot` · `Umgesetzt` · `Pausiert` · `Zurückgezogen` · `Nicht weiterverfolgt` (Standard `Eingereicht`) |
| Status vorher | `StatusVorher` | Einzeltext | nein | S (F4; C2 auch F7) | technisch: merkt den Status beim Pausieren und Zurückziehen, damit „Fortsetzen“ bzw. „Reaktivieren“ ihn wiederherstellt und „Loeschen“ ihn prüfen kann. Gültig sind nur `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot`; andere Werte behandeln die Flows wie in Flow-Spezifikation 6 beschrieben. Nie von der Person gesetzt (C2: F7 setzt direkte Änderungen zurück). In Ansichten ausblenden |
| Verantwortlich | `Verantwortlicher` | Einzeltext | nein | S / G | Rolle oder Stelle für den nächsten Schritt; F1 setzt den Konfigurationswert `Sichtungsstelle` |
| Nächster Schritt | `NaechsterSchritt` | Mehrzeilig, nur Text | nein | S / G | F1 setzt „Erstsichtung durch <Sichtungsstelle>“ |
| Rückmeldung | `Rueckmeldung` | Mehrzeilig, nur Text | nein | G | Rückmeldung an die einreichende Person. **Pflicht** (Prozessregel), wenn Status `Nicht weiterverfolgt` oder Einstufung `nicht bestätigt` gesetzt wird. In C2 setzt F7 bei einem Konflikt mit der Listenvalidierung den Platzhalter „Die Rückmeldung folgt. …“ (Flow-Spezifikation 8) |

### 2.4 Bewertung durch das Gremium (verbindlich, nur Menschen)

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Innovationseinstufung | `Innovationseinstufung` | Auswahl | ja | S / G | `offen` · `bestätigt` · `nicht bestätigt` (Standard `offen`) |
| Bewertung Neuartigkeit | `GremiumNeuartigkeit` | Zahl (0 Dezimalen, 1–5) | nein | G | verankerte Skala siehe `06_Bewertung/Reviewer-Pfad.md` |
| Bewertung Wert | `GremiumWert` | Zahl (1–5) | nein | G | dto. |
| Bewertung Machbarkeit | `GremiumMachbarkeit` | Zahl (1–5) | nein | G | dto. |
| Bewertet am | `BewertetAm` | Datum | nein | G | Datum der Einstufung |
| Erfindungsprüfung | `Erfindungspruefung` | Ja/Nein | nein | G | `Ja`, wenn das Gremium eine mögliche Diensterfindung sieht und den Meldeweg angestoßen hat. Setzt nie ein Agent |
| Geändert nach Bewertung | `GeaendertNachBewertung` | Ja/Nein | nein | S (F3, F7) / G | `Ja`, wenn die Person die Idee nach der Bewertung ergänzt hat (Flow-Spezifikation 5, Schritt 3). Gremium oder Ideenmanagement setzen nach Kenntnisnahme `Nein` |

### 2.5 Identität

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Einreicher-ID | `EinreicherId` | Einzeltext (36) | ja | S (F1) | **Eigentümerschlüssel:** Entra-Objekt-ID der angemeldeten Person, kleingeschrieben. Der Flow löst sie serverseitig auf (Flow-Spezifikation 2.3). **Indiziert.** Kommt nie vom Sprachmodell |
| Einreicher | `Einreicher` | Einzeltext | ja | S (F1) | UPN zum Zeitpunkt der Einreichung, kleingeschrieben. Nur zur Kontaktaufnahme, **nicht** für Berechtigungen |
| Einreicher Name | `EinreicherName` | Einzeltext | nein | S (F1) | Anzeigename aus dem Profil, nur zur Kontaktaufnahme durch das Ideenmanagement |

### 2.6 Technische Spalten der Flows

| Anzeigename | Interner Name | Typ | Pflicht | Schreiber | Werte / Regel |
|---|---|---|---|---|---|
| Gemeldet bis Version | `GemeldetBisVersion` | Einzeltext (20) | nein | S (F5) | Versionsbezeichnung (z. B. `7.0`), bis zu der F5 Änderungen an Status, Einstufung und Rückmeldung gemeldet hat (Flow-Spezifikation 7). Leer = noch nichts gemeldet. In Ansichten und Formularen ausblenden |
| Geprüft bis Version | `GeprueftBisVersion` | Einzeltext (20) | nein | S (F7, nur C2) | Versionsbezeichnung, bis zu der der Wächter F7 direkte Änderungen ausgewertet hat (Flow-Spezifikation 8). In S und C1 leer. In Ansichten und Formularen ausblenden |

Beide Spalten sind nötig, weil der SharePoint-Trigger Änderungen eines Abfrageintervalls zu einem Lauf zusammenfasst und die Grenzen dieses Fensters nicht als Versionen ausgibt. Mit ihnen weiß jeder Lauf, welche Versionen schon verarbeitet sind. Versionsbezeichnungen werden als Zahl verglichen, nicht als Text.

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
| `Pausieren` | `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot` | Status `Pausiert`, `StatusVorher` = bisheriger Status |
| `Fortsetzen` | `Pausiert` | Status = `StatusVorher` (leer → `Eingereicht`), `StatusVorher` geleert |
| `Zurueckziehen` | `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot`, `Pausiert` | Status `Zurückgezogen`, `StatusVorher` = bisheriger Status (aus `Pausiert`: der Status vor der Pause bleibt) |
| `Reaktivieren` | `Zurückgezogen` | Status = `StatusVorher` (leer → `Eingereicht`), `StatusVorher` geleert |
| `Loeschen` | `Eingereicht` oder `In Prüfung`; oder `Pausiert` bzw. `Zurückgezogen` mit `StatusVorher` leer, `Eingereicht` oder `In Prüfung`; jeweils **nur** mit `Innovationseinstufung` = `offen` **und** `BewertetAm` leer | Eintrag wird gelöscht. Er liegt danach bis zu 93 Tage im Papierkorb der Site (erste und zweite Stufe zusammen) und kann so lange von Site-Besitzern bzw. Websitesammlungsadministratoren wiederhergestellt werden (Löschkonzept, E-05) |

Löschen über Nora geht damit, solange die Idee nicht bewertet ist und eingereicht oder in Prüfung ist oder aus einem dieser Status pausiert bzw. zurückgezogen wurde. Geprüft werden die aktuellen Werte. Pausieren oder Zurückziehen öffnet keinen Umweg, weil `StatusVorher` mitgeprüft wird und nur F4 bzw. in C2 der Wächter F7 es setzen. In C2 setzt F7 direkte Änderungen in der Liste erst nachträglich zurück (Flow-Spezifikation 8). Damit ein Löschwunsch kurz nach einer direkten Änderung, vor dem Lauf von F7, nichts löscht, lehnt `NoraC2_Loeschen` ab, solange F7 noch nicht alle Versionen geprüft hat; die Person wird gebeten, es in einigen Minuten erneut zu versuchen (Flow-Spezifikation 6). Andere Löschwünsche gehen an das Ideenmanagement.

Alle anderen Übergänge (`In Prüfung`, `In Bearbeitung`, `Pilot`, `Umgesetzt`, `Nicht weiterverfolgt`) setzt ausschließlich das Gremium bzw. Ideenmanagement in der Liste. Aus `Umgesetzt` und `Nicht weiterverfolgt` gibt es keine Nutzeraktion; Nora verweist auf die verantwortliche Stelle.

Ergänzen (Flow F3) ist erlaubt, solange der Status nicht `Umgesetzt` oder `Nicht weiterverfolgt` ist. Nach der Bewertung bleiben Titel, Beschreibung und Einordnung unverändert, `Inhalt` wird nur angehängt, und `GeaendertNachBewertung` wird `Ja` (Flow-Spezifikation 5, Schritt 3).

## 4. Listeneinstellungen

| Einstellung | Wert | Grund |
|---|---|---|
| Versionsverlauf | an, 500 Hauptversionen | Nachvollziehbarkeit; F5 und F7 werten den Verlauf aus und erzeugen selbst Versionen, F7 braucht in C2 die Version `GeprueftBisVersion` als Ausgangspunkt (Flow-Spezifikation 8, Zeile „Unvollständiger Verlauf“). Ein Listeneintrag ist klein; 500 Versionen belasten den Speicher kaum. S und C1: Änderungen über Nora erscheinen mit dem Dienstkonto als Bearbeiter und sind Aktionen der einreichenden Person (nur sie darf über die Flows ändern); dazu kommt nach jeder Rückmeldung eine Version von F5 (`GemeldetBisVersion`). C2: Änderungen über Nora und direkte Änderungen erscheinen mit dem Namen der Person. Versionen mit dem Dienstkonto stammen von F7 (Rücksetzungen, Startwerte neuer Einträge, `StatusVorher`, `GeaendertNachBewertung` = Ja, `GeprueftBisVersion`) oder von F5 (`GemeldetBisVersion`). Löschungen über `NoraC2_Loeschen` erzeugen keine Version; sie stehen im Papierkorb der Site mit dem Dienstkonto als „Gelöscht von“. Änderungen des Gremiums erscheinen mit dem Namen des Mitglieds |
| Inhaltsgenehmigung | aus | Flows schreiben direkt |
| Anlagen | aus | Dateien gehören nicht in die Liste; Ausarbeitungen stehen in `Inhalt` |
| Elementebene-Berechtigungen | nur bei Variante C2 (siehe `02_Architektur`), mit den Berechtigungsstufen aus Abschnitt 5 | sonst nicht nötig |
| Suchindex | Standard: an. Option `-NoCrawl` im Setup-Skript nimmt die Liste aus Suche und Microsoft-365-Copilot-Grounding (Entscheidung E-19) | die Suche beachtet Berechtigungen; wer alle Einträge lesen darf, könnte sonst über Suche oder Copilot personenbezogen auswerten |
| Listenvalidierung | Rückmeldung Pflicht bei `Nicht weiterverfolgt` oder `nicht bestätigt` (Formel in `06_Bewertung/Reviewer-Pfad.md`), vom Skript gesetzt | Rückmeldepflicht technisch abgesichert |
| Index | `EinreicherId`, `Status` | Filter der Flows und der Gremiumsansicht |
| Navigation | Liste nicht im Schnellstart | Mitarbeitende greifen nur über Nora zu |
| Mehrzeilige Felder | „Änderungen anhängen“ aus, nur Text (kein Rich Text) | saubere Übergabe an Flows |

### 4.1 Ansichten

| Ansicht | Filter | Spalten | Zweck |
|---|---|---|---|
| `Zu sichten` | `Status` = `Eingereicht`, älteste zuerst | Titel, Typ, KI-Bezug, Kurzbeschreibung, Bereich, Created | Erstsichtung durch das Ideenmanagement innerhalb der Sichtungsfrist. **Ohne** Einreicher-Spalten |
| `Zu bewerten` | `Innovationseinstufung` = `offen` und `Status` nicht `Zurückgezogen`, `Pausiert`, `Umgesetzt` oder `Nicht weiterverfolgt`, älteste zuerst | Titel, Typ, KI-Bezug, Kurzbeschreibung, Umsetzungsklasse, Nutzenindikation, Status, Bereich, Created | Arbeitsliste des Gremiums. **Ohne** Einreicher-Spalten (Bewertung der Idee, nicht der Person) |
| `Geändert nach Bewertung` | `GeaendertNachBewertung` = `Ja` | Titel, Status, Innovationseinstufung, Modified | Ergänzungen nach der Bewertung sichten, danach `Nein` setzen |
| `Alle Einträge` | keiner (Standardansicht) | alle außer `StatusVorher`, `GemeldetBisVersion` und `GeprueftBisVersion` | Ideenmanagement |
| `Rückmeldung fehlt` | (`Status` = `Nicht weiterverfolgt` oder `Innovationseinstufung` = `nicht bestätigt`) und (`Rueckmeldung` leer oder beginnt mit dem Platzhalter „Die Rückmeldung folgt.“ von F7) | Titel, Status, Innovationseinstufung, Rueckmeldung, Modified | Prozesskontrolle Rückmeldepflicht |

Nicht angelegt werden Ansichten, die nach Einreicher gruppieren oder zählen.

## 5. Berechtigungen

| Rolle | Recht auf die Liste | Umsetzung |
|---|---|---|
| Mitarbeitende | **keins** (Variante S und C1); Variante C2: Stufe „Nora Mitwirken“ (Mitwirken ohne Löschen) mit Elementebene-Berechtigungen, also nur eigene Elemente | S, C1: Zugriff ausschließlich über Nora und Flows. C2: Gruppe nach Wahl des Auftraggebers (Skriptparameter `-MitarbeitendeLogin`) |
| Dienstkonto der Flows | Mitwirken auf dieser Liste (inkl. Löschen für F4 `Loeschen`); C2: Stufe „Nora Dienstkonto“ = Mitwirken plus „Override List Behaviors“ | Berechtigung auf Listenebene, Vererbung unterbrochen; wird in allen Varianten gebraucht (F5, in C2 auch F7) |
| Gremium (AI Council) | Stufe „Nora Bewerten“: Elemente anzeigen und bearbeiten, **nicht löschen**; C2 zusätzlich „Override List Behaviors“ | Sicherheitsgruppe `{{GREMIUM_GRUPPE}}` |
| Ideenmanagement / Pipeline-Pflege | Mitwirken; C2: Stufe „Nora Pflege“ = Mitwirken plus „Override List Behaviors“ | Sicherheitsgruppe `{{IDEENMANAGEMENT_GRUPPE}}` |
| Führungskräfte | kein Standardzugriff | Auswertungen nur aggregiert und ohne Personenbezug (BV-Regel) |
| Administration | Vollzugriff | Site-Besitzer |

Bei Elementebene-Berechtigungen sehen und bearbeiten nur Konten mit „Override List Behaviors“ fremde Einträge; die Stufen Mitwirken und Bearbeiten enthalten sie nicht. Ohne diese Ergänzung sähen Gremium, Ideenmanagement und Dienstkonto in C2 nur selbst angelegte Einträge (Spike C-4).

Löschfristen und Anonymisierung regelt das Löschkonzept (`08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`, Abschnitt Löschkonzept). Die Umsetzung erfolgt als geplanter Flow; die Fristen sind Konfigurationswerte des Auftraggebers.

## 6. Wissensbibliothek „Nora-Wissen“

Eigene Dokumentbibliothek auf derselben Site (oder einer eigenen Site), getrennt von der Liste. Inhalte als DOCX oder PDF, keine Excel-Dateien. Die Pipeline-Liste wird **nicht** als Wissensquelle eingebunden: Wissensquellen werden mit den Rechten der Nutzenden abgefragt, und die Liste enthält personenbezogene Daten. Mindestinhalt siehe `05_Wissensbasis/Wissensbasis-Mindestumfang.md`.

## 7. Konfigurationswerte (vom Auftraggeber zu setzen)

| Schlüssel | Bedeutung | Beispiel (fiktiv) | Ablage |
|---|---|---|---|
| `SharePointSite` | Site der Liste | `https://contoso.sharepoint.com/sites/innovation` | Umgebungsvariable (Data source) |
| `PipelineListe` | Liste | `Innovations-Pipeline` | Umgebungsvariable (Data source) |
| `WissensUrl` | Bibliothek für Wissensquelle | `https://contoso.sharepoint.com/sites/innovation/Nora-Wissen` | Umgebungsvariable (Text), sofern im Harness verfügbar |
| `Sichtungsstelle` | wer neue Einträge sichtet (F1, F3, F4, in C1 deren Child Flows; in C2 auch F7) | `Team Ideenmanagement` | Umgebungsvariable (Text) |
| `DienstkontoUpn` | Anmeldename des Dienstkontos (F5, F7; in C2 auch `NoraC2_Loeschen`) | `svc-nora@contoso.example` | Umgebungsvariable (Text) |
| `SichtungsfristText` | Servicezusage in Worten | `innerhalb von zwei Wochen` | nur Prompt-Platzhalter `{{SICHTUNGSFRIST}}` |
| `KontaktInnovation` | Rückfallkontakt | `ideen@contoso.example` | nur Prompt-Platzhalter `{{KONTAKT_INNOVATION}}` |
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
| `Bewertung` | `BusinessCase` bzw. `Inhalt` | Ergebnisse aus ECHO nach `BusinessCase`, aber nur in Worten: Punktwerte, Scores und andere Zahlenwerte vorher entfernen (Grundsatz 7). Übrige Bewertungstexte nur in Worten als Abschnitt „Bewertung (v1)“ an `Inhalt` anhängen; Scores aus v1 (z. B. Business-Value-Score aus QWEN) werden nicht übernommen |
| `Status` | `Status` | `Abgelehnt` → `Nicht weiterverfolgt`; ASCII-Schreibweisen wie `In Pruefung` → `In Prüfung` |
| `Innovationseinstufung` | `Innovationseinstufung` | `abgelehnt` → `nicht bestätigt` |
| – | `Rueckmeldung` | Rückmeldung aus v1 übernehmen, wo eine vorhanden ist (z. B. in `NaechsterSchritt` oder `Bewertung`). Bei `Nicht weiterverfolgt` oder `nicht bestätigt` ohne Rückmeldung einen Standardtext des Ideenmanagements eintragen, z. B. „Entscheidung aus dem früheren Ideenspeicher übernommen. Fragen beantwortet <Sichtungsstelle>.“ Sonst lehnt die Listenvalidierung das Speichern ab |
| `Einreicher` (E-Mail) | `Einreicher`, `EinreicherId`, `EinreicherName` | E-Mail per Office 365 Users auflösen: UPN, Objekt-ID, Anzeigename. Nicht auflösbar (ausgeschieden) → `EinreicherId` leer, Eintrag nur für das Ideenmanagement sichtbar; Löschkonzept beachten |
| `LetzteAktualisierung` | entfällt | `Modified` der neuen Liste |
| – | `Quelle` | leer lassen |
| – | `StatusVorher`, `GeaendertNachBewertung`, `GemeldetBisVersion`, `GeprueftBisVersion` | leer, `GeaendertNachBewertung` = `Nein` |

Ablauf: Die Übernahme läuft unter einem Konto der Besitzergruppe der Site und legt jeden Eintrag mit allen Werten in einem Schritt an. In C2 setzt sie danach `Author` ohne neue Version auf die einreichende Person (wie `Testdaten-einspielen.ps1 -C2`), sonst sieht die Person ihre Einträge nicht; `Editor` bleibt das übernehmende Konto. Der Wächter F7 bleibt eingeschaltet und wertet Versionen der Besitzergruppe nicht aus (Flow-Spezifikation 8); er schreibt aber für jeden übernommenen Eintrag `GeprueftBisVersion`. Das übernehmende Konto erst aus der Besitzergruppe entfernen, wenn `GeprueftBisVersion` bei allen übernommenen Einträgen gefüllt ist (PnP-Abfrage); sonst wertet F7 die Übernahme später als Änderung einer Person aus. Alternativ unter dem Dienstkonto übernehmen, das F7 immer ausnimmt. F7 nicht aus- und wieder einschalten: Sein SharePoint-Trigger fragt in Intervallen ab und holt beim Wiedereinschalten alle Änderungen aus der Pause nach; er würde dann jeden übernommenen Eintrag auswerten. F5 meldet übernommene Einträge nicht, weil Version 1.0 keine Vorversion hat und das Setzen von `Author` keine neue Version erzeugt (Flow-Spezifikation 7, Schritt 4). Den Standardtext nicht durch eine Übernahme ohne Validierung ersetzen: Die Validierung prüft bei jeder späteren Änderung den ganzen Eintrag, und Einträge ohne Pflicht-Rückmeldung ließen sich dann auch über F3 nicht mehr ändern.

Vor der Übernahme mit Datenschutz klären, ob Altbestände nach dem Löschkonzept zuerst bereinigt werden.
