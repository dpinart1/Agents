# Architektur-Erläuterung

Stand: 04.12.2026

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
| F5 (Cloud Flow) | einreichende Person benachrichtigen, wenn das Gremium Status oder Einstufung ändert | schreibt nicht in die Liste |
| Liste „Innovations-Pipeline“ | ein Eintrag je Idee, alle Felder nach `04_Daten-und-Flows/Datenmodell.md` | ist keine Wissensquelle des Agenten |
| Bibliothek „Nora-Wissen“ | Wissensquelle für Prozessfragen, Ansprechstellen und KI im Alltag | enthält keine personenbezogenen Ideendaten |
| Gremium (AI Council) | verbindliche Einstufung, Bewertung 1 bis 5, Rückmeldung, direkt in der Liste | nutzt Nora nicht für die Bewertung (siehe `06_Bewertung/Reviewer-Pfad.md`) |

## 2. Abläufe

### 2.1 Schnellerfassung

1. Die Person beschreibt eine Idee oder ein Problem im Arbeitsablauf.
2. Nora formuliert Titel und Kurzbeschreibung, nennt die KI-Ersteinschätzung und fragt einmal, ob sie das so festhalten soll.
3. Vor dem Vorschlag ruft Nora F2 auf und prüft, ob es bei der Person schon eine ähnliche Idee gibt.
4. Nach Zustimmung ruft Nora F1 auf. F1 ermittelt die Identität, prüft die Werte, legt den Eintrag mit Status „Eingereicht“ und Einstufung „offen“ an und gibt die Nummer zurück.
5. Nora bestätigt mit Nummer, Sichtungsstelle und Frist.

Ziel: gespeichert nach höchstens zwei Nachrichten der Person.

### 2.2 Vertiefung

- **Variante S:** Nora übergibt einen `scopedRequest` an den Child Agent. Der Child Agent führt das Gespräch und gibt `answered`, `interactionSummary`, `openQuestions` und `Datensatz` zurück. Nora wiederholt das Ergebnis nicht, sondern speichert nach Zustimmung über F1 (neue Idee) oder F3 (bestehende Nummer).
- **Variante C:** Nora lädt den passenden Skill und führt das Gespräch selbst nach dessen Anweisungen. Gespeichert wird ebenfalls über F1 oder F3.

Der Datensatz ist Text mit einer Zeile `Feldname: Wert` je Feld, weil Agent Flows nur Text-, Zahl- und Ja/Nein-Parameter annehmen.

### 2.3 Status und Steuerung

F2 liefert die eigenen Einträge als kompakte Textzeilen oder einen Eintrag im Detail. F4 ändert den Status nach den Übergangsregeln in `Datenmodell.md`, Abschnitt 3. Gelöscht wird nur, was noch nicht bewertet ist.

### 2.4 Rückmeldung

Ändert ein Mitglied des Gremiums Status oder Einstufung, sendet F5 eine Teams-Nachricht an die einreichende Person. Änderungen über die Flows selbst (Bearbeiter = Dienstkonto) lösen keine Nachricht aus.

## 3. Identität und Zugriff

Der Eigentümerschlüssel ist die Entra-Objekt-ID (`EinreicherId`). Sie bleibt bei Namenswechsel gleich und wird nicht neu vergeben. E-Mail und UPN dienen nur der Auflösung und der Kontaktaufnahme. Das Sprachmodell setzt die Identität in keinem Fall: In Variante S ist die Tool-Eingabe fest mit dem UPN der angemeldeten Person belegt, und der Flow löst daraus die Objekt-ID auf. In Variante C ermittelt der Workflow sie über das eigene Profil der Person. Details: `04_Daten-und-Flows/Flow-Spezifikation.md`, Abschnitt 2.3.

### 3.1 Schreibwege und Restrisiken

| Weg | Funktionsweise | Restrisiko | Gegenmaßnahme |
|---|---|---|---|
| **S** | Flows schreiben mit Dienstkonto, Mitarbeitende haben keine Rechte auf die Liste | Dienstkonto ist ein privilegiertes Konto; „Safe sharing enforced“ kann den Publish blockieren | Rechte nur auf diese Liste, Conditional Access, kein Postfach; Spike S-2 |
| **C1** | Workflow ermittelt die Identität mit der Verbindung der Person und ruft einen Child Flow mit Dienstkonto auf | wie S; zusätzlich: Child Flow darf für Mitarbeitende nicht startbar sein | Child Flow nur in der Solution, nicht geteilt; Spike C-3 |
| **C2** | Workflows schreiben mit der Verbindung der Person, die Liste erlaubt nur eigene Elemente | siehe unten | nur mit ausdrücklicher Akzeptanz (E-03) |

Restrisiken bei C2 im Einzelnen:

1. Die Person kann ihre eigenen Einträge direkt in SharePoint öffnen und ändern, auch `Status`, `Innovationseinstufung` und die Bewertungsfelder des Gremiums. Die Flows sind dann nicht mehr die einzige Schnittstelle. Gegenmaßnahme: ein Wächter-Flow, der Änderungen an Gremiumsfeldern durch andere Personen als Gremium oder Ideenmanagement zurücksetzt und meldet; der Versionsverlauf zeigt jede Änderung.
2. Die Berechtigungsstufe „Mitwirken“ erlaubt auch das Löschen eigener Elemente, auch nach einer Bewertung. Gegenmaßnahme: eigene Berechtigungsstufe ohne Löschen; F4 `Loeschen` entfällt dann und wird durch Zurückziehen mit Löschbitte an das Ideenmanagement ersetzt.
3. Die Person sieht in der Liste alle Felder ihres Eintrags, auch die Bewertungszahlen des Gremiums. Das widerspricht der Vorbelegung von E-10, solange dort „nein“ gilt.
4. Beim ersten Aufruf fragt jeder Kanal nach der Verbindung der Person. Das muss im Onboarding erklärt werden.

## 4. Speicherorte personenbezogener Daten

| Ort | Inhalt | Dauer | Steuerung |
|---|---|---|---|
| Liste „Innovations-Pipeline“ | Ideeninhalt, Objekt-ID, UPN, Anzeigename, Bewertung | nach Löschkonzept (E-05) | Berechtigungen nach Datenmodell 5; optional F6 |
| Versionsverlauf der Liste | frühere Feldwerte | bis zu 50 Versionen je Eintrag | wird mit dem Eintrag gelöscht |
| Gesprächstranskripte in Dataverse (Variante S) | Gesprächsinhalt und Metadaten | Standard 30 Tage, änderbar | Admin-Einstellung, E-06 |
| Sitzungsdaten im Copilot-Studio-Speicher | Gesprächsinhalt | bis zu 28 Tage, laut Microsoft nicht änderbar | Löschkonzept dokumentiert es |
| Gesprächsverlauf im Microsoft-Copilot-Harness | laut Dokumentation keine Dataverse-Transkripte; Speicherort und Dauer im Spike klären | offen | Spike C-7 |
| Memory (nur Variante C) | Gedächtnisinhalte je Person und Agent | Löschung nach 28 Tagen Inaktivität | aus (E-07) |
| Ausführungsverlauf der Flows | Metadaten; Inhalte durch „Secure inputs/outputs“ verborgen | nach Plattformvorgabe | FL-11 |
| Teams-Chat (F5) | Benachrichtigungstext | nach Teams-Aufbewahrungsrichtlinie | Richtlinie des Auftraggebers |

Speicherfristen und Formulierungen für den Datenschutzhinweis: `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`.

## 5. Nicht-funktionale Anforderungen

| Thema | Anforderung |
|---|---|
| Antwortzeit | Flow-Antwort unter 100 s (Plattformgrenze), Median unter 10 s |
| Datenmenge | Indizes auf `EinreicherId` und `Status`; F2 begrenzt die Rückgabe über `MaxEintraegeStatus`. Damit bleiben Filter auch über 5.000 Einträge hinaus wirksam |
| Robustheit | jeder Flow-Pfad endet mit einer Antwort an den Agenten; Fehler werden der Person offen gemeldet |
| Nachvollziehbarkeit | Versionsverlauf in der Liste; Änderungen über Nora erscheinen mit dem Dienstkonto als Bearbeiter (S, C1) |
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
