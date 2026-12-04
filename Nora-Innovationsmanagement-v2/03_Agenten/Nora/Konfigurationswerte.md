# Konfigurationswerte und Platzhalter

Stand: 04.12.2026

Die Anweisungen von Nora und die Skills enthalten Platzhalter in der Form `{{NAME}}`. Der Auftraggeber legt die Werte fest; der Dienstleister setzt sie vor dem Einbau ein (Variante S: in die Anweisungen von Nora und der Child Agents; Variante C: in die Anweisungen und vor dem Hochladen in jede SKILL.md). Kein Platzhalter darf im ausgelieferten Agenten stehen bleiben; Testfall K-01 prüft das.

## 1. Platzhalter in Anweisungen und Skills

| Platzhalter | Bedeutung | Beispiel (fiktiv) | Verwendet in | Festlegung durch |
|---|---|---|---|---|
| `{{UNTERNEHMEN}}` | Name im Rollensatz | „Contoso Prüfdienste“ | Nora | Auftraggeber |
| `{{ANREDE}}` | Anredeform | „per Du“ | Nora, alle Skills | Auftraggeber (E-12) |
| `{{SICHTKREIS}}` | wer gespeicherte Einträge sieht | „das Ideenmanagement und das AI Council“ | Nora | Auftraggeber mit Datenschutz |
| `{{DATENSCHUTZ_LINK}}` | Link zur Datenschutzinformation nach Art. 13 DSGVO | `https://intranet.contoso.example/nora-datenschutz` | Nora | Datenschutz |
| `{{SICHTUNGSSTELLE}}` | wer neue Einträge sichtet | „das Ideenteam“ | Nora; F1 (Umgebungsvariable `Sichtungsstelle`) | Auftraggeber |
| `{{SICHTUNGSFRIST}}` | Servicezusage in Worten | „innerhalb von zwei Wochen“ | Nora | Auftraggeber |
| `{{KONTAKT_INNOVATION}}` | Rückfallkontakt, wenn Wissen fehlt | „das Ideenteam unter ideen@contoso.example“ | Nora | Auftraggeber |
| `{{ANLAUFSTELLEN}}` | Stellen für persönliche Anliegen | „deine Führungskraft, der Betriebsrat oder die Personalabteilung“ | Nora | Auftraggeber mit Betriebsrat |
| `{{ERFINDUNGSMELDESTELLE}}` | Meldeweg für Diensterfindungen | „die Patentabteilung“ | Nora | Rechtsabteilung |

Die Werte sollen grammatisch in die Sätze passen. Beispiel: „{{SICHTUNGSSTELLE}} sieht sich neue Ideen {{SICHTUNGSFRIST}} an“ wird zu „Das Ideenteam sieht sich neue Ideen innerhalb von zwei Wochen an“. Der Satzanfang wird beim Einsetzen großgeschrieben.

## 2. Tool-Verweise

In den Anweisungen stehen Tool-Verweise als `/F1 Eintrag anlegen`, `/F2 Eigene Einträge abrufen`, `/F3 Eintrag ergänzen`, `/F4 Status ändern`. Der Dienstleister ersetzt sie in Copilot Studio durch echte Verweise (Eingabe von `/` im Anweisungsfeld und Auswahl des Tools). Wo der Harness keine Verweise unterstützt, bleibt der Klartextname stehen; der Tool-Name in Copilot Studio muss dann exakt so lauten.

Spezialisten werden in Variante S ebenfalls per `/`-Verweis auf den Child Agent eingebunden (`SPARK`, `QWEN`, `Discovery`, `ECHO`), in Variante C über die Skill-Namen.

## 3. Weitere Konfiguration (nicht im Prompt)

| Schlüssel | Ablage | Wert |
|---|---|---|
| `SharePointSite`, `PipelineListe` | Umgebungsvariablen (Data source) | Site und Liste im Zieltenant |
| `WissensUrl` | Umgebungsvariable (Text) oder direkte Wissensquelle | Bibliothek „Nora-Wissen“ |
| `Sichtungsstelle` | Umgebungsvariable (Text) | wie `{{SICHTUNGSSTELLE}}`, für F1 und F5 |
| `MaxEintraegeStatus` | Umgebungsvariable (Decimal) | Standard 30 |
| `{{GREMIUM_GRUPPE}}` | Sicherheitsgruppe | Mitglieder des AI Council |
| `{{IDEENMANAGEMENT_GRUPPE}}` | Sicherheitsgruppe | Pipeline-Pflege |
| Dienstkonto | Connection Reference SharePoint | lizenziertes Konto nur für Nora-Flows |

Umgebungsvariablen werden ohne aktuellen Wert exportiert, damit der Import die Werte abfragt. Nach dem Setzen: Agent neu veröffentlichen, Flows einmal speichern oder aus- und einschalten.
