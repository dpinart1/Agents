# Änderungsprotokoll

## Version 2.0 (04.12.2026): Übergabepaket für den Dienstleister

Version 2.0 ersetzt das v1-Paket („Nora-Innovationsmanagement“, Stand Juni 2026) vollständig. Grundlage war eine Prüfung des v1-Pakets mit mehreren unabhängigen Prüfdurchläufen und eine Recherche zum aktuellen Stand von Copilot Studio (Stand 04.12.2026).

### Ziel und Struktur

| Änderung | Grund |
|---|---|
| Paket für einen externen Dienstleister aufgebaut: Leistungsbeschreibung, Machbarkeits-Spike, Entscheidungsregister, Testkatalog, Abnahmeprotokoll, Import- und Betriebsanleitung | v1 war eine Bauanleitung für den Eigenbau, keine Grundlage für Angebot, Abnahme und Übergabe zwischen zwei Tenants |
| Zwei Harness-Varianten gleichwertig beschrieben (S: Standard-Harness, C: Microsoft-Copilot-Harness), Entscheidung nach Spike | v1 kannte nur den Standard-Harness; die Wahl ist nach dem Bau nicht mehr umkehrbar |
| Lieferung als Solution mit Publisher des Auftraggebers, Umgebungsvariablen und Connection References | v1 legte Flows ohne Solution-Vorgaben an; ein Transport in einen anderen Tenant war nicht beschrieben |

### Sicherheit der Flows

| Änderung | Grund |
|---|---|
| Eigentümerschlüssel ist die Entra-Objekt-ID (`EinreicherId`), aufgelöst im Flow | v1 nutzte die E-Mail-Adresse. E-Mail und UPN können sich ändern und neu vergeben werden; Microsoft rät davon ab, Berechtigungen daran zu knüpfen |
| Statusübergänge serverseitig verbindlich geprüft (Tabelle in `Datenmodell.md`, Abschnitt 3) | In v1 war die Prüfung des Zielstatus im Steuerungs-Flow nur als optionale Härtung beschrieben; ohne sie hätte eine Person über den Agenten jeden Status setzen können |
| Einheitliche Meldung „Eintrag nicht gefunden oder nicht zugänglich.“ | v1 meldete bei fremden Einträgen „gehört nicht zu deinem Profil“ und bestätigte damit, dass der Eintrag existiert |
| Scopes mit Fehlerpfad, jeder Pfad endet mit einer Antwort an den Agenten | In v1 endete der Flow bei einer ungültigen Nummer ohne Antwort |
| Eingabeprüfung aller Auswahlwerte, Secure inputs/outputs, feste ASCII-Aktionsnamen | ungültige Werte und Freitexte im Ausführungsverlauf waren in v1 nicht behandelt |
| Gremium ohne Löschrecht; Mitarbeitende ohne direkten Listenzugriff (S, C1) | Berechtigungen waren in v1 nur grob beschrieben |

### Funktionen

| Änderung | Grund |
|---|---|
| Neuer Flow F3 „Eintrag ergänzen“ | Das v1-Konzept sah vor, dass derselbe Eintrag von der Idee zur Ausarbeitung reift. Es gab dafür aber nur einen Flow zum Anlegen; eine Ausarbeitung hätte einen zweiten Eintrag erzeugt |
| F4 mit Fortsetzen, Reaktivieren und Löschen (nur unbewertet) | v1 kannte nur Pausieren und Zurückziehen; Löschen auf Wunsch fehlte (Betroffenenrechte) |
| Neuer Flow F5: Nachricht an die einreichende Person bei Status- oder Einstufungsänderung, Feld `Rueckmeldung` | in v1 erfuhr die Person nur auf Nachfrage, was aus ihrer Idee wurde |
| Schnellerfassung: gespeichert nach höchstens zwei Nachrichten, Nora formuliert Titel und Beschreibung selbst | Kernziel „niederschwellig“; v1 führte über vier Modi, die Nora auch im Gespräch nannte („Modus 3“) |
| KI-Bezug um `Keiner` und `Offen` erweitert, mit Begründung in `KIBegruendung` | in v1 musste jede Idee KI, Automation oder Hybrid sein; organisatorische Ideen passten nicht |
| Gesprächsführung in Nora selbst (Gesprächsleitfaden, gemeinsamer Abschnitt in allen Spezialisten) | Motivation ohne Druck muss in jeder Antwort wirken, nicht in einem eigenen Teilgespräch |
| Schnittstellenvertrag mit Datensatz-Format für alle Spezialisten | v1 hatte kein einheitliches Rückgabeformat; Speichern hing vom jeweiligen Prompt ab |
| Spezialisten als `SKILL.md` (für Child Agents und Skills nutzbar) | eine Quelle für beide Varianten |
| QWEN ohne Score, ROI und Empfehlung; Business Case und Empfehlung nur aus ECHO | Doppelungen und widersprüchliche Bewertungen zwischen QWEN und ECHO vermeiden |
| ECHO als markierter Platzhalter mit verbindlicher Schnittstelle | die ECHO-Fassung aus v1 ist veraltet; die aktuelle Version entwickelt der Auftraggeber separat |

### Datenmodell

| v1 | v2 | Grund |
|---|---|---|
| `AIBezug` | `KIBezug` (+ `Keiner`, `Offen`) | deutsche Bezeichnung, siehe oben |
| `Prioritaet` | `Umsetzungsklasse` | beschreibt den Umsetzungsweg, nicht eine Rangfolge von Ideen |
| `Bewertung` (Freitext mit Punktwerten) | `BusinessCase` (nur ECHO); vorläufige Punktwerte werden nicht gespeichert | gespeicherte KI-Punktwerte wirken wie eine Bewertung, die nur das Gremium vornehmen soll |
| Status `Abgelehnt`, Einstufung `abgelehnt` | `Nicht weiterverfolgt`, `nicht bestätigt`, mit Pflicht zur Rückmeldung | auch nicht bestätigte Ideen können umgesetzt werden; Begründung für die Person |
| `Einreicher` (E-Mail) | `EinreicherId` (Objekt-ID) + `Einreicher` (UPN) + `EinreicherName` | siehe Sicherheit |
| `LetzteAktualisierung` | entfällt (`Modified`) | Systemspalte genügt |
| – | `Quelle`, `Workshop`, `Bereich`, `Nutzenindikation`, `StatusVorPause`, `Rueckmeldung`, Gremiumsfelder 1 bis 5, `BewertetAm`, `Erfindungspruefung` | Nachvollziehbarkeit, Fortsetzen nach Pause, Gremiumsbewertung, Erfindungsweiche |

Übernahme eines v1-Bestands: `04_Daten-und-Flows/Datenmodell.md`, Abschnitt 8.

### Setup und Testdaten

| Änderung | Grund |
|---|---|
| Liste nur per Skript; Excel-Importweg entfällt | ein Import aus Excel erzeugt abweichende interne Spaltennamen |
| Skript mit Indizes, Ansichten, Berechtigungsstufe „Nora Bewerten“, Option für Elementebene-Berechtigungen, UTF-8 mit BOM | vollständige und wiederholbare Einrichtung |
| Testdaten synthetisch mit Platzhaltern für Testpersonen | die v1-Beispieldatei enthielt eine personenbezogene Beispieladresse |

### Governance

| Änderung | Grund |
|---|---|
| Ordner `08_Governance` mit Vorlagen für Datenschutzhinweis, VVT, DSFA-Schwellwert, Eckpunkte Betriebsvereinbarung, Löschkonzept, KI-Verordnung und Admin-Checkliste | v1 enthielt dazu keine Unterlagen |
| Keine Bewertung von Personen als Grundsatz in Datenmodell, Prompts und Ansichten; Gremiumsansicht ohne Einreicher | Mitbestimmung und Einordnung nach KI-Verordnung |
| Recherche-Prompt nur für interne, freigegebene Werkzeuge; Ansprechstellen als Rollen | v1 sah die Recherche mit internen Dokumenten in beliebigen Werkzeugen vor |

### Nicht übernommen

Das v1-Konzeptdokument (`00_Konzept-Nora.md`) und die Deployment-Anleitung sind durch `02_Architektur`, `04_Daten-und-Flows` und `09_Uebergabe` ersetzt.
