# Einrichtung: Agent, Tools und Spezialisten je Harness-Variante

Stand: 04.12.2026

Dieses Dokument beschreibt, wie die Bausteine aus `03_Agenten` in Copilot Studio eingerichtet werden. Variante S nutzt den Standard-Harness (Child Agents, Agent Flows). Variante C nutzt den Microsoft-Copilot-Harness (Skills, Workflows). Welche Variante gebaut wird, entscheidet der Dienstleister nach dem Machbarkeits-Spike (`01_Auftrag/Machbarkeits-Spike.md`). Ein Agent im Microsoft-Copilot-Harness lässt sich nicht in den Standard-Harness zurückführen.

## 1. Gemeinsam für beide Varianten

### 1.1 Agent

| Einstellung | Wert |
|---|---|
| Name | `Nora` |
| Beschreibung | `Nora/Nora-Beschreibung-und-Starter.md`, Abschnitt 1 |
| Anweisungen | `Nora/Nora-Anweisungen-Variante-S.md` bzw. `-Variante-C.md`, Platzhalter ersetzt (`Nora/Konfigurationswerte.md`) |
| Sprache | Deutsch (primär) |
| Authentifizierung | „Authenticate with Microsoft“ (Entra ID). Ohne Anmeldung keine Identität, also keine Flows |
| Kanäle | Microsoft Teams (nur 1:1-Chat) und Microsoft 365 Copilot. Gruppen- und Besprechungschats **aus**, Team-Kanäle **aus** |
| Wissensquelle | SharePoint-Bibliothek „Nora-Wissen“ (DOCX/PDF). Nicht die Pipeline-Liste |
| Allgemeines Modellwissen | Standard **aus**. Abweichung nur mit Begründung im Spike-Bericht und bestandenen Testfällen der Gruppe W |
| Datei- und Bild-Upload | an (für Whiteboard-Fotos, Prozessbilder) |
| Inhaltsmoderation | Standard oder höher |
| Modell | im Zieltenant freigegebenes Modell innerhalb der EU-Datengrenze; keine Preview- oder experimentellen Modelle produktiv (siehe `08_Governance`) |
| Gesprächsstarter | `Nora/Nora-Beschreibung-und-Starter.md`, Abschnitt 3 |

### 1.2 Tools (F1 bis F4)

Die Tool-Beschreibungen steuern die Orchestrierung. Sie werden wörtlich übernommen.

| Tool-Name | Beschreibung |
|---|---|
| `F1 Eintrag anlegen` | Speichert eine neue Idee der angemeldeten Person in der Ideenliste. Nur aufrufen, nachdem die Person dem gezeigten Titel und der Beschreibung ausdrücklich zugestimmt hat und es zu dieser Idee noch keinen Eintrag gibt. |
| `F2 Eigene Einträge abrufen` | Liefert die Einträge der angemeldeten Person (ohne EintragID) oder die Details eines eigenen Eintrags (mit EintragID). Für Statusfragen, für den Abgleich mit ähnlichen eigenen Ideen vor dem Speichern und um eine gespeicherte Idee für eine Ausarbeitung zu laden. |
| `F3 Eintrag ergänzen` | Aktualisiert einen bestehenden eigenen Eintrag, etwa nach einer Ausarbeitung oder Korrektur. Nur nach ausdrücklicher Zustimmung der Person. Status und Bewertung lassen sich hier nicht ändern. |
| `F4 Status ändern` | Pausiert, setzt fort, zieht zurück, reaktiviert oder löscht einen eigenen Eintrag. Nur nach ausdrücklicher Bestätigung von Nummer und Aktion durch die Person. |

Eingabebeschreibungen (für Parameter, die die Orchestrierung füllt):

| Parameter | Beschreibung |
|---|---|
| `Titel` | Kurzer Titel der Idee, höchstens acht Wörter, in den Worten der Person. |
| `Kurzbeschreibung` | Ein bis drei Sätze: Problem und Idee. |
| `Typ` | `Idee` oder `UseCase` (nach einer Ausarbeitung). |
| `KIBezug` | `KI`, `Automation`, `Hybrid`, `Keiner` oder `Offen`. |
| `KIBegruendung` | Ein Satz, woran die KI-Einschätzung festgemacht ist. |
| `Quelle` | `Schnellerfassung`, `Ideenfindung`, `Ausarbeitung`, `Prozess-Scan` oder `Business Case`. |
| `Bereich` | Organisationseinheit oder Ablauf, falls genannt. |
| `Workshop` | Name des Workshops, nur bei moderierter Ideenfindung. |
| `Inhalt` | Ergebnisdokument einer Vertiefung als Text. |
| `InhaltModus` | `anhaengen` (Standard) oder `ersetzen`. |
| `Umsetzungsklasse` | `Quick Win`, `Pilot` oder `Strategisch`, nur aus einer Vertiefung. |
| `Nutzenindikation` | `gering`, `mittel` oder `hoch`, nur aus einer Vertiefung. |
| `BusinessCase` | Kompaktes Business-Case-Ergebnis, nur aus der Business-Case-Vertiefung. |
| `Empfehlung` | `Umsetzen`, `Pilotieren`, `Vertiefen` oder `Verwerfen`, nur aus der Business-Case-Vertiefung. |
| `EintragID` | Nummer eines eigenen Eintrags aus F2 oder aus dem Gespräch. |
| `Aktion` | `Pausieren`, `Fortsetzen`, `Zurueckziehen`, `Reaktivieren` oder `Loeschen`. |

## 2. Variante S: Standard-Harness

### 2.1 Identität in den Tools

| Tool-Eingabe | Einstellung |
|---|---|
| `Einreicher` | **fester Wert** (nicht „Dynamically fill with AI“): Systemvariable `User.PrincipalName`, in allen vier Tools |

Der Flow löst aus dem UPN serverseitig Objekt-ID und Anzeigename auf (Flow-Spezifikation 2.3); gespeichert und geprüft wird die Objekt-ID. Ist eine feste Belegung im Tool-Dialog nicht möglich, ruft ein Topic den Flow auf und übergibt `System.User.PrincipalName`; die inhaltlichen Felder kommen als Topic-Eingaben aus der Orchestrierung (Spike S-1). Zusätzlich gilt: Verbindung der Flows „Maker-provided credentials“ mit dem Dienstkonto (Spike S-2). F4 mit „Ask the end user before running“.

### 2.2 Child Agents

Alle vier Spezialisten als Child Agents in derselben Solution wie Nora. Keine Tools und keine eigenen Wissensquellen an den Child Agents; gespeichert wird nur über Noras Tools.

| Child Agent | Name (max. 42 Zeichen) | Beschreibung (= `description` der SKILL.md) | Anweisungen |
|---|---|---|---|
| SPARK | `SPARK Ideenfindung` | aus `Spezialisten/spark-ideenfindung/SKILL.md` | Präambel (2.3) + Text der SKILL.md ab der ersten Überschrift |
| QWEN | `QWEN Ausarbeitung` | aus `Spezialisten/qwen-ausarbeitung/SKILL.md` | dto. |
| Discovery | `Discovery Prozess-Scan` | aus `Spezialisten/discovery-prozess-scan/SKILL.md` | dto. |
| ECHO | `ECHO Business Case` | aus `Spezialisten/echo-business-case/SKILL.md` | dto., ohne den HTML-Kommentar; **Platzhalter**, siehe Schnittstellenvertrag 6 |

Für alle Child Agents:

| Einstellung | Wert |
|---|---|
| When will this be used? | The agent chooses (based on description) |
| Input `scopedRequest` | Text; Beschreibung: „Konkreter Auftrag mit bekanntem Kontext und ggf. Eintragsnummer“; aus dem Kontext füllen, nicht bei der Person nachfragen |
| Output `answered` | Boolean; „true, wenn das Ergebnis der Person bereits vollständig gezeigt wurde“ |
| Output `interactionSummary` | Text; „Zwei bis vier Sätze: was erarbeitet wurde und was die Person entschieden hat“ |
| Output `openQuestions` | Text; „Offene Punkte, sonst leer“ |
| Output `Datensatz` | Text; „Datensatz-Block(e): eine Zeile je Feld `Feldname: Wert`, mehrere Ideen durch `---` getrennt“ |
| After running | Don't respond |
| Länge der Anweisungen | max. 8.000 Zeichen inkl. Präambel; `tools/pruefe_paket.py` prüft das nach dem Ersetzen der Platzhalter |

### 2.3 Präambel für jeden Child Agent

```
Du arbeitest als Spezialist im Auftrag von Nora, dem KI-Assistenten für Ideen und Verbesserungen. Du sprichst direkt mit der Person; für sie bleibt es ein Gespräch mit Nora, deshalb stellst du dich nicht mit eigenem Namen vor. Deinen Auftrag findest du in der Eingabe scopedRequest und im bisherigen Gespräch. Wenn du fertig bist, die Person pausieren möchte oder etwas anderes will, beendest du deinen Teil und gibst zurück: answered (true, wenn die Person dein Ergebnis gesehen hat), interactionSummary (zwei bis vier Sätze), openQuestions (offene Punkte oder leer) und Datensatz (Datensatz-Block oder leer). Du speicherst nichts selbst.
```

## 3. Variante C: Microsoft-Copilot-Harness

### 3.1 Identität und Schreibweg

- Workflows F1 bis F4 mit Trigger „When an agent calls the flow“. Sie laufen immer mit der Verbindung der aufrufenden Person.
- Identität: erste Aktion „Get my profile (V2)“ (Office 365 Users); Eigentümerschlüssel ist deren `id` (Entra-Objekt-ID). Alternative: „Pre tool use“-Hook mit `metadata.userAadObjectId` (Spike C-2). Kein Identitätsparameter, den das Modell füllt.
- Schreibweg C1 (Child Flow mit Dienstkonto) oder C2 (Elementebene-Berechtigungen), Entscheidung im Spike (C-3, C-4).
- Memory: **aus**, solange Datenschutz und Betriebsrat es nicht freigeben.

### 3.2 Skills

| Skill | Datei | Hochladen |
|---|---|---|
| `spark-ideenfindung` | `Spezialisten/spark-ideenfindung/SKILL.md` | als `.md` oder als ZIP mit `SKILL.md` im Stammverzeichnis |
| `qwen-ausarbeitung` | `Spezialisten/qwen-ausarbeitung/SKILL.md` | dto. |
| `discovery-prozess-scan` | `Spezialisten/discovery-prozess-scan/SKILL.md` | dto. |
| `echo-business-case` | `Spezialisten/echo-business-case/SKILL.md` | dto.; **Platzhalter**. Alternative: aktuelle ECHO-Version als Connected Agent in derselben Umgebung |

Vor dem Hochladen in jeder Datei die Platzhalter ersetzen. Dateien bleiben UTF-8 ohne BOM, der `description`-Wert bleibt einzeilig in Anführungszeichen. Skills sind laut Dokumentation nicht nachweislich Teil der Solution; sie werden deshalb zusätzlich als Dateien geliefert und im Zieltenant hochgeladen (Übergabe-Checkliste, Schritt 9).

### 3.3 Was in Variante C anders wirkt

- Skills sind Anweisungen, die Nora bei Bedarf selbst lädt; es gibt keinen getrennten Dialogpartner und kein `answered`. Die Speicherregel bleibt bei Nora.
- Skill-Auswahl erfolgt über die `description`. Die vier Beschreibungen sind bewusst überschneidungsfrei formuliert; Testgruppe R prüft das Routing.
- Kein Teams-Gruppenchat, keine Adaptive Cards, keine Topics. Begrüßung und Datenhinweis kommen aus den Anweisungen.
- Abrechnung ausschließlich über Copilot Credits, auch beim Bauen und Testen.
