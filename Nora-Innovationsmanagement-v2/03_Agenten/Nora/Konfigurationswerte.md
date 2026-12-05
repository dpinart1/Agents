# Konfigurationswerte und Platzhalter

Stand: 04.12.2026

Die Anweisungen von Nora und die Skills enthalten Platzhalter in der Form `{{NAME}}`. Der Auftraggeber legt die Werte fest; der Dienstleister setzt sie vor dem Einbau ein (Variante S: in die Anweisungen von Nora und der Child Agents; Variante C: in die Anweisungen und vor dem Hochladen in jede SKILL.md). Kein Platzhalter darf im ausgelieferten Agenten stehen bleiben; Testfall K-01 prüft das.

## 1. Platzhalter in Anweisungen und Skills

| Platzhalter | Bedeutung | Beispiel (fiktiv) | Verwendet in | Festlegung durch |
|---|---|---|---|---|
| `{{UNTERNEHMEN}}` | Name im Rollensatz | „Contoso Prüfdienste“ | Nora | Auftraggeber |
| `{{ANREDE}}` | Anredeform | „per Du“ | Nora, alle Skills | Auftraggeber (E-12). Bei „Sie“ reicht der Platzhalter nicht: die wörtlichen Texte in `tools/erzeuge_nora_anweisungen.py` (Begrüßung, Datenhinweis, Speicherbestätigung, Ähnlichkeitsfrage, Angebot zur Ausarbeitung, Satz zu den Anlaufstellen, Satz bei fehlendem Wissen), in der Präambel (Einrichtung 2.3), in der Governance-Kurzfassung, in `Nora-Beschreibung-und-Starter.md`, in den Beispielen der Skills und in den Meldungen der Flows (Flow-Spezifikation 2.3, 4 und 6 sowie die Nachricht von F5 in Abschnitt 7) umstellen und die Anweisungen neu erzeugen |
| `{{SICHTKREIS}}` | wer gespeicherte Einträge sieht | „das Ideenmanagement und das AI Council“ | Nora, Präambel der Child Agents (S) | Auftraggeber mit Datenschutz |
| `{{DATENSCHUTZ_LINK}}` | Link zur Datenschutzinformation nach Art. 13 DSGVO | `https://intranet.contoso.example/nora-datenschutz` | Nora, Präambel der Child Agents (S) | Datenschutz |
| `{{TRANSKRIPT_FRIST}}` | wie lange Gesprächsprotokolle aufbewahrt werden, in Worten | „bis zu 30 Tage“ | Nora, Präambel der Child Agents (S) | Datenschutz mit Admin (Aufbewahrung der Gesprächsprotokolle, E-06) |
| `{{SICHTUNGSSTELLE}}` | wer neue Einträge sichtet | „das Ideenteam“ | Nora; F1, F3, F4 und in C2 F7 (Umgebungsvariable `Sichtungsstelle`) | Auftraggeber |
| `{{SICHTUNGSFRIST}}` | Servicezusage in Worten | „innerhalb von zwei Wochen“ | Nora | Auftraggeber |
| `{{KONTAKT_INNOVATION}}` | Rückfallkontakt, wenn Wissen fehlt | „das Ideenteam unter ideen@contoso.example“ | Nora | Auftraggeber |
| `{{ANLAUFSTELLEN}}` | Stellen für persönliche Anliegen; ohne die Führungskraft, weil es oft gerade um sie geht (G-09) | „der Betriebsrat, die Personalabteilung oder die Sozialberatung“ | Nora | Auftraggeber mit Betriebsrat |
| `{{ERFINDUNGSMELDESTELLE}}` | Meldeweg für Diensterfindungen | „die Patentabteilung“ | Nora | Rechtsabteilung |
| `{{GREMIUM_NAME}}` | Name des Gremiums | „AI Council“ | Reviewer-Agent (Ausbaustufe, `06_Bewertung/Reviewer-Pfad.md`) | Auftraggeber |

Noras Anweisungen liegen mit den Beispielwerten bei rund 7.900 von 8.000 Zeichen, der Child Agent ECHO (Platzhalter) mit Präambel ebenso. Deutlich längere Werte vorher mit `python3 tools/pruefe_paket.py . --werte meine-werte.json` prüfen. Die Werte sollen grammatisch in die Sätze passen. Beispiel: „{{SICHTUNGSSTELLE}} sieht sich neue Ideen {{SICHTUNGSFRIST}} an“ wird zu „Das Ideenteam sieht sich neue Ideen innerhalb von zwei Wochen an“. Der Satzanfang wird beim Einsetzen großgeschrieben.

## 2. Tool-Verweise

In den Anweisungen stehen Tool-Verweise als `/F1 Eintrag anlegen`, `/F2 Eigene Einträge abrufen`, `/F3 Eintrag ergänzen`, `/F4 Status ändern`. Der Dienstleister ersetzt sie in Copilot Studio durch echte Verweise (Eingabe von `/` im Anweisungsfeld und Auswahl des Tools). Wo der Harness keine Verweise unterstützt, bleibt der Klartextname stehen; der Tool-Name in Copilot Studio muss dann exakt so lauten.

Spezialisten werden in Variante S ebenfalls per `/`-Verweis auf den Child Agent eingebunden (`SPARK`, `QWEN`, `Discovery`, `ECHO`), in Variante C über die Skill-Namen.

## 3. Weitere Konfiguration (nicht im Prompt)

| Schlüssel | Ablage | Wert |
|---|---|---|
| `SharePointSite`, `PipelineListe` | Umgebungsvariablen (Data source) | Site und Liste im Zieltenant |
| `WissensUrl` | Umgebungsvariable (Text) oder direkte Wissensquelle | Bibliothek „Nora-Wissen“ |
| `Sichtungsstelle` | Umgebungsvariable (Text) | wie `{{SICHTUNGSSTELLE}}`, für F1, F3, F4 (in C1 deren Child Flows) und in C2 für F7 |
| `DienstkontoUpn` | Umgebungsvariable (Text) | Anmeldename des Dienstkontos; F5 und F7 erkennen daran eigene Änderungen, `NoraC2_Loeschen` die Versionen von F5 und F7 |
| `MaxEintraegeStatus` | Umgebungsvariable (Decimal) | Standardwert 30 |
| `{{GREMIUM_GRUPPE}}` | Sicherheitsgruppe | Mitglieder des AI Council |
| `{{IDEENMANAGEMENT_GRUPPE}}` | Sicherheitsgruppe | Pipeline-Pflege |
| Dienstkonto | Connection Reference SharePoint | lizenziertes Konto nur für Nora-Flows |

Umgebungsvariablen werden ohne aktuellen Wert und, außer `MaxEintraegeStatus`, ohne Standardwert exportiert. Nur so fragt der Import sie ab; eine Variable mit Standardwert fragt der Import nicht ab. `MaxEintraegeStatus` bei Bedarf nach dem Import setzen. Nach dem Setzen: Agent neu veröffentlichen, Flows einmal speichern oder aus- und einschalten.
