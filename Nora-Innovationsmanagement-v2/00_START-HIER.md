# Nora: Übergabepaket für den Aufbau in Microsoft Copilot Studio

Version 2.0 · Stand 04.12.2026

## Worum es geht

Nora ist ein KI-Assistent für Ideen und Verbesserungen. Mitarbeitende halten mit Nora in wenigen Sätzen eine Idee fest, erfahren, ob KI oder Automatisierung helfen könnte, und sehen, wo ihre Ideen stehen. Für Vertiefungen gibt es vier Spezialisten: SPARK (Ideen finden), QWEN (ausarbeiten), Discovery (Ablauf durchleuchten) und ECHO (Business Case). Die Ideen liegen in einer SharePoint-Liste. Das Gremium (AI Council) bewertet sie dort und gibt Rückmeldung.

Ein Dienstleister baut Nora in seinem Tenant und liefert eine Solution, die der Auftraggeber in seinen Tenant importiert.

## Lesereihenfolge

| Rolle | Zuerst | Dann |
|---|---|---|
| Dienstleister (Angebot) | `01_Auftrag/Leistungsbeschreibung.md` | `01_Auftrag/Machbarkeits-Spike.md`, `02_Architektur/Architektur-Erlaeuterung.md`, `01_Auftrag/Entscheidungsregister.md` |
| Dienstleister (Bau) | `04_Daten-und-Flows/Datenmodell.md`, `Flow-Spezifikation.md` | `03_Agenten/Einrichtung-Agent-Tools-Spezialisten.md`, `Schnittstellenvertrag.md`, Anweisungen und Skills, `07_Test-und-Abnahme/Testfaelle.md` |
| Auftraggeber (Entscheidungen) | `01_Auftrag/Entscheidungsregister.md` | `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`, `03_Agenten/Nora/Konfigurationswerte.md` |
| Power-Platform-Admin | `09_Uebergabe/Import-und-Inbetriebnahme.md` | `08_Governance`, Abschnitt 9 (Admin-Checkliste), `09_Uebergabe/Betrieb-und-Pflege.md` |
| Ideenmanagement und Gremium | `06_Bewertung/Reviewer-Pfad.md` | `05_Wissensbasis/Wissensbasis-Mindestumfang.md` |

## Ordner

| Ordner | Inhalt |
|---|---|
| `01_Auftrag` | Leistungsbeschreibung, Machbarkeits-Spike, Entscheidungsregister |
| `02_Architektur` | drei Architekturbilder (PNG, SVG) mit Erläuterung; Quelle der Bilder in `Quelle/` |
| `03_Agenten` | Anweisungen für Nora (Variante S und C), Beschreibung und Gesprächsstarter, Konfigurationswerte, Gesprächsleitfaden, Schnittstellenvertrag, Einrichtung, vier Spezialisten als `SKILL.md` |
| `04_Daten-und-Flows` | Datenmodell (verbindlich für Spalten und Werte), Flow-Spezifikation F1 bis F7 (F6 optional, F7 nur Schreibweg C2), Setup-Skript für Liste und Bibliothek, synthetische Testdaten mit Einspiel-Skript |
| `05_Wissensbasis` | Mindestumfang des Wissenskompendiums, Recherche-Prompt, fiktives Testkompendium und Testdokument für die Tests |
| `06_Bewertung` | Bewertung durch das Gremium mit verankerter Skala; Reviewer-Agent als Ausbaustufe |
| `07_Test-und-Abnahme` | Testfälle, Evaluations-Testset (CSV), Abnahmeprotokoll |
| `08_Governance` | Vorlagen Datenschutz, Mitbestimmung, KI-Verordnung, Löschkonzept, Admin-Checkliste |
| `09_Uebergabe` | Import und Inbetriebnahme, Betrieb und Pflege |
| `tools` | `pruefe_paket.py` (Konsistenzprüfung), `erzeuge_nora_anweisungen.py` (erzeugt beide Anweisungsvarianten aus einer Vorlage) |

## Was festgelegt ist

- **Beide Harnesses sind gleichwertig beschrieben.** Variante S (Standard-Harness: Child Agents, Agent Flows) und Variante C (Microsoft-Copilot-Harness: Skills, Workflows). Der Dienstleister prüft im Spike, was im Zieltenant funktioniert, und empfiehlt; der Auftraggeber entscheidet (E-01).
- **Die Flows sind die Sicherheitsgrenze.** Identität aus der Anmeldung (Entra-Objekt-ID), nie vom Sprachmodell; jede Person sieht und ändert nur eigene Einträge.
- **Nur Nora speichert**, immer nach Zustimmung der Person. Spezialisten liefern einen Datensatz nach Schnittstellenvertrag.
- **Motivierend, nicht aufdringlich:** Die Gesprächsführung liegt in Nora selbst und gilt in allen Spezialisten.
- **Bewertet wird die Idee, nie die Person.** Keine vorläufigen KI-Punktwerte in der Liste, keine Auswertungen je Person.
- **Ein Dienstkonto in jeder Variante** für die Benachrichtigung F5 und je nach Schreibweg für F1 bis F4 bzw. F7; Rechte nur auf die Liste.
- **Nach der Übergabe ist die DEV-Umgebung des Auftraggebers führend.** TEST und PROD erhalten Änderungen nur als neue Version der managed Solution.

## Was noch offen ist

- **ECHO** ist ein Platzhalter. Die aktuelle Version entwickelt der Auftraggeber separat; Einbindung nach Spike X-1 und Entscheidung E-04.
- **Platzhalterwerte** (`{{…}}`) setzt der Auftraggeber (`03_Agenten/Nora/Konfigurationswerte.md`).
- **Entscheidungen** im Entscheidungsregister, vor allem Variante, Publisher, Löschfristen und Rechtsgrundlage.
- **Rechtsangaben** in `08_Governance` sind mit „vor Zitat prüfen“ markiert, wo der Wortlaut nicht im Volltext geprüft werden konnte.
- **PowerShell-Skripte** (`Innovations-Pipeline-Setup.ps1`, `Testdaten-einspielen.ps1`) wurden für dieses Paket nicht ausgeführt. Der Dienstleister führt sie zu Beginn des Spikes in seiner DEV-Umgebung aus und meldet Abweichungen (L8).
- **Plattformstand:** Aussagen zu Copilot Studio, Power Platform und SharePoint beruhen auf Microsoft Learn, Stand 04.12.2026. Der Spike bestätigt sie im Zieltenant.

## Prüfung vor jeder Weitergabe

```
python3 tools/pruefe_paket.py .
python3 tools/pruefe_paket.py . --werte meine-werte.json   # mit den echten Platzhalterwerten
```

Das Skript prüft Kodierung, Längengrenzen, Platzhalter, Auswahlwerte und Spaltennamen über alle Dateien sowie Verweise auf Dateien, Testfälle, Spike-Prüfpunkte und Entscheidungen.

Noras Anweisungen werden aus einer gemeinsamen Vorlage erzeugt: Änderungen in `tools/erzeuge_nora_anweisungen.py` vornehmen und mit `python3 tools/erzeuge_nora_anweisungen.py 03_Agenten/Nora` neu schreiben, damit beide Varianten gleich bleiben.

## Änderungen gegenüber v1

`CHANGELOG.md`
