# Architektur-Erläuterung

Stand: 05.12.2026

Drei Bilder gehören zu diesem Dokument (je als PNG und SVG). Ihre Quelle liegt in `Quelle/diagramme.py`; neu erzeugt werden sie mit `python3 diagramme.py <Ordner>` und `node render.js <Ordner> 2` (Playwright).

| Bild | Inhalt |
|---|---|
| `Architektur-1-Laufzeit` | Bausteine zur Laufzeit: Kanäle, Nora, Spezialisten, Flows, SharePoint, Gremium, Leitplanken |
| `Architektur-2-Lieferung-ALM` | Bau beim Dienstleister, Übergabe, DEV/TEST/PROD beim Auftraggeber, manuelle Schritte nach dem Import |
| `Architektur-3-Identitaet-Zugriff` | Identität und Schreibweg je Variante (S, C1, C2) |

## 1. Bausteine

| Baustein | Aufgabe | Was er nicht tut |
|---|---|---|
| Nora (Agent) | Gespräch, Schnellerfassung, KI-Ersteinschätzung, Wissensfragen, Angebot von Vertiefungen, Speichern nach Zustimmung, Statusauskunft | prüft keine Berechtigungen (das tun die Flows); bewertet keine Personen |
| Spezialisten SPARK, QWEN, Discovery, ECHO | Vertiefung im Gespräch mit der Person; liefern einen Datensatz nach `03_Agenten/Schnittstellenvertrag.md` | speichern nicht selbst, haben keine Tools und keine eigenen Wissensquellen |
| F1 bis F4 (Agent Flows bzw. Workflows) | Identität ermitteln, Eingaben prüfen, Eigentum prüfen, in SharePoint lesen und schreiben | treffen keine inhaltlichen Entscheidungen |
| Child Flows (nur C) | C1: `NoraC1_F1` bis `NoraC1_F4` schreiben mit Dienstkonto; C2: `NoraC2_Loeschen` löscht mit Dienstkonto | sind für Mitarbeitende nicht direkt startbar (Spike C-3) |
| F5 (Cloud Flow, Dienstkonto) | einreichende Person benachrichtigen, wenn Gremium oder Ideenmanagement Status, Einstufung oder Rückmeldung ändern; eine Nachricht je Bearbeitungsvorgang | schreibt nur die technische Spalte `GemeldetBisVersion` |
| F7 Wächter (Cloud Flow, Dienstkonto, nur C2) | direkte Änderungen der Mitarbeitenden in der Liste prüfen, geschützte Felder zurücksetzen, Ideenmanagement informieren | verhindert Änderungen nicht, sondern korrigiert sie nachträglich |
| Sichtungsregel der Liste | Ideenmanagement per E-Mail über neue Einträge informieren (SharePoint-Regel, Import Schritt 2) | enthält keine Bewertung |
| Liste „Innovations-Pipeline“ | ein Eintrag je Idee, alle Felder nach `04_Daten-und-Flows/Datenmodell.md` | ist keine Wissensquelle des Agenten |
| Bibliothek „Nora-Wissen“ | Wissensquelle für Prozessfragen, Ansprechstellen und KI im Alltag | enthält keine personenbezogenen Ideendaten |
| Gremium (AI Council) | verbindliche Einstufung, Bewertung 1 bis 5, Rückmeldung, direkt in der Liste | nutzt Nora nicht für die Bewertung (siehe `06_Bewertung/Reviewer-Pfad.md`) |

## 2. Abläufe

### 2.1 Schnellerfassung

1. Die Person beschreibt eine Idee oder ein Problem im Arbeitsablauf.
2. Nora ruft F2 auf und prüft, ob es bei der Person schon eine ähnliche Idee gibt.
3. Nora gibt in einem Satz wieder, was sie verstanden hat, schlägt Titel und Kurzbeschreibung vor und nennt die KI-Ersteinschätzung. Beim ersten Mal im Gespräch folgt der Datenhinweis, danach als einzige Frage „Soll ich das so festhalten?“.
4. Nach Zustimmung ruft Nora F1 auf. F1 ermittelt die Identität, prüft die Werte, legt den Eintrag mit Status „Eingereicht“ und Einstufung „offen“ an und gibt die Nummer zurück.
5. Nora bestätigt mit Nummer, Sichtungsstelle und Frist. Die Sichtungsregel der Liste informiert das Ideenmanagement.

Ziel: gespeichert nach höchstens zwei inhaltlichen Nachrichten der Person. Die Bestätigung zählt nicht mit und entfällt nie.

### 2.2 Vertiefung

- **Variante S:** Nora übergibt einen `scopedRequest` an den Child Agent. Der Child Agent führt das Gespräch, stellt am Ende einmal die Speicherfrage und gibt `answered`, `interactionSummary`, `openQuestions` und `Datensatz` zurück. Ein gefüllter Datensatz heißt: Die Person hat zugestimmt. Nora speichert dann ohne erneute Frage über F1 (neue Idee) oder F3 (bestehende Nummer) und wiederholt das Ergebnis nicht. Ein leerer Datensatz heißt: nichts speichern.
- **Variante C:** Nora lädt den passenden Skill und führt das Gespräch selbst nach dessen Anweisungen. Den Datensatz zeigt sie nicht im Chat, sondern eine kurze Zusammenfassung vor der Speicherfrage. Gespeichert wird ebenfalls über F1 oder F3.

Der Datensatz ist Text mit einer Zeile `Feldname: Wert` je Feld, weil Agent Flows nur Text-, Zahl- und Ja/Nein-Parameter annehmen.

### 2.3 Status und Steuerung

F2 liefert die eigenen Einträge als kompakte Textzeilen oder einen Eintrag im Detail. F4 ändert den Status nach den Übergangsregeln in `Datenmodell.md`, Abschnitt 3. Pausieren und Zurückziehen merken sich den bisherigen Status in `StatusVorher`; Fortsetzen und Reaktivieren stellen ihn wieder her. Löschen über Nora geht, solange die Idee nicht bewertet ist und eingereicht oder in Prüfung ist oder aus einem dieser Status pausiert bzw. zurückgezogen wurde; sonst über das Ideenmanagement. Gelöschte Einträge liegen bis zu 93 Tage im Papierkorb der Site. In C2 löscht der Child Flow `NoraC2_Loeschen`, weil die Person selbst kein Löschrecht hat. F3 ändert nach einer Bewertung Titel, Beschreibung und Einordnung nicht mehr, hängt nur an und setzt `GeaendertNachBewertung`.

### 2.4 Rückmeldung

Ändern Gremium oder Ideenmanagement Status, Einstufung oder Rückmeldung, sendet F5 eine Nachricht an die einreichende Person (Teams oder E-Mail, E-11). F5 wartet fünf Minuten und sendet dann eine Nachricht mit dem Endstand, auch wenn mehrere Felder nacheinander gespeichert wurden. Weil der Lauf erst beim nächsten Abfragezeitpunkt des Triggers startet, umfasst das Bündelungsfenster das Abfrageintervall plus diese fünf Minuten (bei Ausführung aus einer M365-Lizenz bis etwa zehn Minuten); später Gespeichertes ergibt eine weitere Nachricht. Welche Versionen schon gemeldet sind, hält F5 in der technischen Spalte `GemeldetBisVersion` fest, weil der SharePoint-Trigger mehrere Änderungen zu einem Lauf zusammenfassen kann.

| Variante | Wer als Bearbeiter keine Nachricht auslöst |
|---|---|
| S, C1 | das Dienstkonto (`DienstkontoUpn`), weil alle Änderungen über Nora mit ihm geschrieben werden |
| C2 | das Dienstkonto (F7, Löschen) und die einreichende Person selbst, weil ihre Workflows mit ihrer eigenen Verbindung schreiben |

F5 läuft in allen Varianten als Cloud Flow unter dem Dienstkonto. Ist die Person nicht mehr im Tenant, entfällt die Nachricht; das Ideenmanagement sieht offene Fälle in der Ansicht „Rückmeldung fehlt“. Die Listenvalidierung verhindert „Nicht weiterverfolgt“ oder „nicht bestätigt“ ohne Rückmeldung.

## 3. Identität und Zugriff

Der Eigentümerschlüssel ist die Entra-Objekt-ID (`EinreicherId`). Sie bleibt bei Namenswechsel gleich und wird nicht neu vergeben. E-Mail und UPN dienen nur der Auflösung und der Kontaktaufnahme. Das Sprachmodell setzt die Identität in keinem Fall: In Variante S ist die Tool-Eingabe fest mit dem UPN der angemeldeten Person belegt, und der Flow löst daraus die Objekt-ID auf. In Variante C ermittelt der Workflow sie über das eigene Profil der Person. Details: `04_Daten-und-Flows/Flow-Spezifikation.md`, Abschnitt 2.3.

### 3.1 Schreibwege und Restrisiken

| Weg | Funktionsweise | Restrisiko | Gegenmaßnahme |
|---|---|---|---|
| **S** | Agent Flows schreiben mit Dienstkonto, Mitarbeitende haben keine Rechte auf die Liste | 1. Der Flow vertraut dem Parameter `Einreicher` (UPN). Wer Agent oder Flow bearbeiten oder F1 in einen anderen Agenten einbinden kann, könnte unter fremder Identität handeln. 2. Das Dienstkonto ist ein privilegiertes Konto. 3. Zwei Umgebungseinstellungen können Maker-Credentials verhindern | 1. feste Tool-Eingabe (K-07), managed Solution, Bearbeitungsrechte in TEST und PROD nur für den Betrieb (P-14), Testfall SI-19. 2. Rechte nur auf diese Liste, Conditional Access, kein Postfach (P-12). 3. Spike S-2, P-09 |
| **C1** | Workflow ermittelt die Identität mit der Verbindung der Person („Get my profile (V2)“) und ruft einen Child Flow mit Dienstkonto auf | wie S Punkt 2 und 3, aber kein UPN-Parameter aus dem Gespräch; zusätzlich darf der Child Flow für Mitarbeitende nicht startbar sein | Child Flow nur in der Solution, nicht geteilt; Spike C-3 |
| **C2** | Workflows schreiben mit der Verbindung der Person; die Liste erlaubt nur eigene Elemente (Stufe „Nora Mitwirken“ ohne Löschen) | siehe unten | Wächter F7, Löschen über `NoraC2_Loeschen`; nur mit ausdrücklicher Akzeptanz (E-03, Spike C-4) |

Restrisiken bei C2 im Einzelnen:

1. **Flows umgehen.** Die Person kann eigene Einträge direkt in SharePoint öffnen und ändern, auch `Status`, `Innovationseinstufung`, Gremiumsfelder und die Identitätsfelder. F7 setzt geschützte Felder aus dem Versionsverlauf zurück, lässt Statusänderungen nur bei zulässigem Übergang stehen, setzt `StatusVorher` selbst (die Person kann es nicht setzen, damit Löschregel und Fortsetzen nicht umgangen werden; SI-21) und meldet jedes Rücksetzen dem Ideenmanagement. F7 wertet dabei jede Version einzeln aus, auch wenn ein Lauf mehrere Änderungen umfasst; Änderungen von Gremium und Ideenmanagement bleiben stehen. Die Gruppenmitgliedschaft prüft F7 im nächsten Abfrageintervall, nicht erst bei der nächsten Änderung der Person (SI-23). Restrisiko: Bis F7 gelaufen ist (ein Abfrageintervall, in der Regel wenige Minuten), sind die geänderten Werte sichtbar und wirksam. Ein in dieser Zeit über Nora ausgelöstes Fortsetzen, etwa nach einem direkt gesetzten `StatusVorher`, setzt F7 danach zurück. Löschen ist auch in dieser Zeit geschützt, weil `NoraC2_Loeschen` ablehnt, solange F7 noch nicht alle Versionen geprüft hat (SI-21). Fehlt die Ausgangsversion von F7, weil der Verlauf über das Versionslimit gekürzt wurde, setzt F7 keine Startwerte, sondern geht von der letzten Version eines ausgenommenen Bearbeiters aus und meldet den Eintrag; beginnt der vorhandene Verlauf mit Versionen der Person, übernimmt F7 den Stand ungeprüft und meldet ihn zur Prüfung. Das setzt Hunderte direkter Speichervorgänge innerhalb eines Abfrageintervalls voraus (Versionslimit 500, SI-24).
2. **Anlegen an F1 vorbei.** Die Person kann direkt in der Liste einen Eintrag anlegen, auch mit fremder `EinreicherId` oder einem Status wie `Pilot`. F7 setzt die Identitätsfelder aus dem Ersteller und die Startwerte wie F1 (SI-17).
3. **Änderung nach der Bewertung.** Ändert die Person danach einen Inhalt direkt (Titel, Beschreibung, Einordnung, Inhalt, Business Case und die übrigen inhaltlichen Felder), setzt F7 `GeaendertNachBewertung` = Ja; eine Markierung aus F3 bleibt stehen, ein Zurücksetzen auf Nein durch die Person macht F7 rückgängig. Direkt geänderte Titel oder ersetzte Inhalte setzt F7 nicht zurück; das Gremium sieht den Eintrag in der Ansicht „Geändert nach Bewertung“ und die Änderung im Versionsverlauf.
4. **Ausfall des Wächters.** Läuft F7 nicht, bleiben direkte Änderungen stehen. Gegenmaßnahme: Warnung bei Flow-Fehlern (Import Schritt 13), Versionsverlauf, wöchentliche Sichtung der F7-Meldungen (Betrieb).
5. **Sichtbare Felder.** Die Person sieht in der Liste alle Felder ihres Eintrags, auch die Bewertungszahlen des Gremiums. Das widerspricht der Vorbelegung von E-10, solange dort „nein“ gilt.
6. **Verbindung der Person.** Beim ersten Aufruf fragt jeder Kanal nach der Verbindung der Person. Das muss im Onboarding erklärt werden.

## 4. Speicherorte personenbezogener Daten

| Ort | Inhalt | Dauer | Steuerung |
|---|---|---|---|
| Liste „Innovations-Pipeline“ | Ideeninhalt, Objekt-ID, UPN, Anzeigename, Bewertung | nach Löschkonzept (E-05) | Berechtigungen nach Datenmodell 5; optional F6 |
| Versionsverlauf der Liste | frühere Feldwerte | bis zu 500 Versionen je Eintrag | wird mit dem Eintrag gelöscht |
| Papierkorb der Site | gelöschte Einträge mit Versionsverlauf | bis zu 93 Tage (erste und zweite Stufe zusammen), danach höchstens 14 Tage in Sicherungen von Microsoft | Wiederherstellung nur durch Site-Besitzer bzw. Websitesammlungsadministratoren; Löschkonzept |
| Gesprächstranskripte in Dataverse (Variante S) | Gesprächsinhalt und Metadaten | Standard 30 Tage, änderbar | Admin-Einstellung, E-06 |
| Sitzungsdaten im Copilot-Studio-Speicher | Gesprächsinhalt | bis zu 28 Tage, laut Microsoft nicht änderbar | Löschkonzept dokumentiert es |
| Gesprächsverlauf im Microsoft-Copilot-Harness | laut Dokumentation keine Dataverse-Transkripte; Speicherort und Dauer im Spike klären | offen | Spike C-7 |
| Memory (nur Variante C) | Gedächtnisinhalte je Person und Agent | Löschung nach 28 Tagen Inaktivität | aus (E-07) |
| Ausführungsverlauf der Flows | Metadaten; Inhalte durch „Secure inputs/outputs“ verborgen | nach Plattformvorgabe | FL-11 |
| Teams-Chat bzw. Postfach (F5, F7, Sichtungsregel) | Benachrichtigungstext mit Titel und Nummer; F7 ohne Freitext der Person | nach Aufbewahrungsrichtlinie für Teams bzw. E-Mail | Richtlinie des Auftraggebers |

Speicherfristen und Formulierungen für den Datenschutzhinweis: `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`.

## 5. Nicht-funktionale Anforderungen

| Thema | Anforderung |
|---|---|
| Antwortzeit | Flow-Antwort unter 100 s (Plattformgrenze), Median unter 10 s |
| Datenmenge | Indizes auf `EinreicherId` und `Status`; F2 begrenzt die Rückgabe über `MaxEintraegeStatus`. Damit bleiben Filter auch über 5.000 Einträge hinaus wirksam |
| Robustheit | jeder Flow-Pfad endet mit einer Antwort an den Agenten; Fehler werden der Person offen gemeldet |
| Nachvollziehbarkeit | Versionsverlauf in der Liste; Änderungen über Nora erscheinen mit dem Dienstkonto als Bearbeiter (S, C1) bzw. mit der Person (C2) |
| Datensparsamkeit | keine Freitexte im Ausführungsverlauf; keine vorläufigen KI-Punktwerte und keine Stimmungswerte gespeichert |
| Übertragbarkeit | alle tenantabhängigen Werte in Umgebungsvariablen und Connection References; Liste per Skript mit festen internen Namen |
| Überwachung | optional Application Insights (nicht solution-aware, im Ziel einzurichten) |

## 6. Architekturentscheidungen

| Nr. | Entscheidung | Begründung | Folge |
|---|---|---|---|
| A-1 | SharePoint-Liste bleibt Datenspeicher | Daten liegen heute dort; keine Premium-Lizenz für Dataverse-Tabellen nötig | Berechtigungen nur auf Listen- bzw. Elementebene; Dataverse als spätere Ausbaustufe |
| A-2 | Flows sind die Sicherheitsgrenze | Anweisungen im Prompt sind keine Zugriffskontrolle | jede Regel serverseitig, nachgewiesen durch Testgruppen SI und FL |
| A-3 | Entra-Objekt-ID als Eigentümerschlüssel | UPN und E-Mail können sich ändern und neu vergeben werden | Office-365-Users-Aufruf in jedem Flow |
| A-4 | Nur Nora speichert | eine Stelle für Zustimmung, Dublettenabgleich und Fehlerbehandlung | Spezialisten liefern nur Datensätze |
| A-5 | Datensatz als Text `Feldname: Wert` | Agent Flows nehmen nur einfache Parametertypen; Text ist in beiden Harnesses gleich | feste Feldnamen nach Schnittstellenvertrag |
| A-6 | Gesprächsführung in Nora selbst, kein eigener Motivations-Agent | Ton muss in jeder Antwort stimmen, nicht nur in einem Teilgespräch | gemeinsamer Abschnitt „Gesprächsweise“ in Nora und allen Skills |
| A-7 | Gremium bewertet in der Liste, nicht über Nora | Mitarbeiter-Nora sieht nur eigene Einträge; ein Bewertungszugriff wäre ein zweites, gegenläufiges Berechtigungsmodell | Reviewer-Agent nur als getrennte Ausbaustufe |
| A-8 | Dienstkonto in allen Varianten | der SharePoint-Connector kennt keinen Service Principal; F5 und F7 müssen alle Einträge lesen | lizenziertes Benutzerkonto mit Rechten nur auf die Liste; `DienstkontoUpn` als Umgebungsvariable |
