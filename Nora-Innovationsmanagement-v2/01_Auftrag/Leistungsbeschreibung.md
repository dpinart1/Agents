# Leistungsbeschreibung: Aufbau des Agenten „Nora“ in Microsoft Copilot Studio

Stand: 04.12.2026 · Version 2.0 · Grundlage für Angebot und Beauftragung

## 1. Ziel

Nora ist ein KI-Assistent für Ideen und Verbesserungen. Mitarbeitende sollen mit wenig Aufwand eine Idee festhalten können. Nora erkennt dabei KI- und Automatisierungspotenzial, gibt Orientierung zum Innovationsprozess und legt jede Idee strukturiert in einer SharePoint-Liste ab. Für Vertiefungen greift Nora auf vier Spezialisten zurück:

| Spezialist | Aufgabe |
|---|---|
| SPARK | Ideen finden, allein oder als Moderationshilfe für einen Workshop |
| QWEN | eine Idee ausarbeiten: Ablauf heute, Mengen, Lösungsskizze, KI-Check |
| Discovery | einen Ablauf systematisch nach Potenzial durchleuchten |
| ECHO | Business Case, Go/No-Go, Pitch (in diesem Paket als Platzhalter, siehe 3.4) |

Den Ton gibt Nora selbst vor: motivierend, aber nicht aufdringlich (`03_Agenten/Gespraechsleitfaden.md`).

Der Dienstleister baut Nora in seinem eigenen Tenant und liefert eine Power-Platform-Solution, die der Auftraggeber mit geringer Anpassung in seinen Tenant importiert.

## 2. Ausgangslage

- Es gibt ein v1-Konzept mit Prompts, einem PnP-Skript und einer Deployment-Anleitung. Das vorliegende Paket ersetzt es vollständig. Was sich geändert hat und warum, steht in `CHANGELOG.md`.
- Die Ideen liegen heute in SharePoint. SharePoint bleibt der Datenspeicher (Liste „Innovations-Pipeline“).
- ECHO wird beim Auftraggeber separat weiterentwickelt. Die Fassung in diesem Paket ist veraltet und dient nur als Platzhalter für die Schnittstelle.
- Harness: Copilot Studio bietet den Standard-Harness (Variante S: Child Agents, Agent Flows) und den Microsoft-Copilot-Harness (Variante C: Skills, Workflows). Beide sind fachlich gleichwertig beschrieben. Der Dienstleister empfiehlt eine Variante auf Basis des Machbarkeits-Spikes, der Auftraggeber entscheidet (Entscheidungsregister E-01).

## 3. Leistungsumfang

### 3.1 Muss

| Nr. | Leistung | Spezifikation |
|---|---|---|
| M1 | Machbarkeits-Spike mit Bericht und Variantenempfehlung | `Machbarkeits-Spike.md` |
| M2 | Agent Nora mit Anweisungen, Beschreibung, Begrüßung, Gesprächsstartern, Wissensquelle | `03_Agenten/Nora/*`, `03_Agenten/Einrichtung-Agent-Tools-Spezialisten.md` |
| M3 | Spezialisten SPARK, QWEN, Discovery als Child Agents (S) oder Skills (C) | `03_Agenten/Spezialisten/*/SKILL.md`, `03_Agenten/Schnittstellenvertrag.md` |
| M4 | ECHO-Schnittstelle mit dem Platzhalter-Spezialisten, austauschbar gegen die aktuelle ECHO-Version | `03_Agenten/Schnittstellenvertrag.md`, Abschnitt 6 |
| M5 | Flows F1 bis F4 mit serverseitiger Identitäts-, Eigentums- und Eingabeprüfung; je nach Schreibweg die Child Flows `NoraC1_F1` bis `NoraC1_F4` (C1) bzw. `NoraC2_Loeschen` (C2) | `04_Daten-und-Flows/Flow-Spezifikation.md`, Abschnitte 2 bis 6 |
| M6 | Flow F5 (Rückmeldung an die einreichende Person bei Änderung von Status, Einstufung oder Rückmeldung); bei Schreibweg C2 zusätzlich Flow F7 (Wächter) | Flow-Spezifikation, Abschnitte 7 und 8 |
| M7 | SharePoint-Liste und Wissensbibliothek per Skript, Berechtigungen nach Datenmodell | `04_Daten-und-Flows/Datenmodell.md`, `Innovations-Pipeline-Setup.ps1` |
| M8 | Solution `NoraInnovation` mit Umgebungsvariablen und Connection References, unmanaged und managed | Abschnitt 6 |
| M9 | Tests nach `07_Test-und-Abnahme/Testfaelle.md`, Testprotokoll, Evaluations-Testset | `07_Test-und-Abnahme/*` |
| M10 | Unterstützung beim Import in die TEST-Umgebung des Auftraggebers | `09_Uebergabe/Import-und-Inbetriebnahme.md` |
| M11 | Betriebsdokumentation | `09_Uebergabe/Betrieb-und-Pflege.md` |
| M12 | Technische Zuarbeit zu Datenschutz und Mitbestimmung: Datenflüsse, Speicherorte, Einstellungen | `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md` |

### 3.2 Soll

| Nr. | Leistung |
|---|---|
| S1 | Ansichten „Zu sichten“, „Zu bewerten“, „Rückmeldung fehlt“ und „Geändert nach Bewertung“ sowie Listenvalidierung (im Skript enthalten), Sichtungsregel der Liste (Import Schritt 2) und kurze Anleitung für Ideenmanagement und Gremium (`06_Bewertung/Reviewer-Pfad.md`, Variante A) |
| S2 | Wissenskompendium-Vorlage befüllbar machen und Testkompendium für die Tests einbinden (`05_Wissensbasis/*`) |
| S3 | Evaluation in Copilot Studio mit dem gelieferten Testset, Ergebnisse als CSV |
| S4 | Kostenschätzung je Variante für 12 Monate auf Basis der Nutzungsannahmen in 8 |

### 3.3 Kann (gesondert anzubieten)

| Nr. | Leistung |
|---|---|
| K1 | F6 Löschkonzept-Job (geplanter Flow nach den Fristen des Auftraggebers) |
| K2 | Übernahme des Bestands aus einer v1-Liste (`Datenmodell.md`, Abschnitt 8) |
| K3 | Reviewer-Agent für das Gremium (`06_Bewertung/Reviewer-Pfad.md`, Variante B) |
| K4 | Pipeline für automatisierte Bereitstellung (Power Platform Pipelines oder Build Tools) |
| K5 | Einbindung der aktuellen ECHO-Version, sobald der Auftraggeber sie bereitstellt |

### 3.4 Nicht im Umfang

- Weiterentwicklung von ECHO. Der Dienstleister baut nur die Schnittstelle und den Platzhalter.
- Rechtsberatung, Datenschutzfolgenabschätzung, Betriebsvereinbarung. Der Dienstleister liefert technische Zuarbeit (M12).
- Inhalte des Wissenskompendiums. Sie stammen vom Auftraggeber.
- Lizenzen, Copilot Credits und Dienstkonten im Tenant des Auftraggebers.
- Betrieb nach Ende der Hypercare, sofern nicht gesondert vereinbart.

## 4. Rahmenbedingungen

1. **Bau beim Dienstleister mit synthetischen Daten.** Im Tenant des Dienstleisters werden keine echten Mitarbeiter- oder Ideendaten des Auftraggebers verarbeitet. Testdaten: `04_Daten-und-Flows/Testdaten-Innovations-Pipeline.xlsx` und fiktives Testkompendium. Werden doch echte Daten benötigt, ist vorher ein Vertrag zur Auftragsverarbeitung nach Art. 28 DSGVO abzuschließen.
2. **Publisher und Präfix des Auftraggebers.** Der Dienstleister legt vor dem ersten Bauschritt die Solution `NoraInnovation` mit dem Publisher und Präfix an, die der Auftraggeber vorgibt (E-02). Der Publisher bestimmt, wer später Updates liefern kann; ein nachträglicher Wechsel ist nicht möglich.
3. **Alles im Solution-Kontext.** Agent, Child Agents, Flows, Umgebungsvariablen und Connection References entstehen in der Solution. Vor jedem Export „Add required objects“ ausführen.
4. **Keine Werte im Export.** Umgebungsvariablen ohne aktuellen Wert und, außer `MaxEintraegeStatus`, ohne Standardwert exportieren, damit der Import sie abfragt. Keine Verbindungen, Kennwörter, Tenant-IDs oder URLs des Dienstleisters in Anweisungen, Flows oder Dateien.
5. **Feste Namen.** Interne Spaltennamen, Auswahlwerte, Tool-Namen und Flow-Aktionsnamen sind verbindlich wie spezifiziert. Abweichungen nur mit Eintrag im Entscheidungsregister.
6. **Prompt-Texte sind Lieferbestandteil.** Änderungen an Anweisungen und Skills gegenüber diesem Paket dokumentiert der Dienstleister mit Begründung und Testnachweis. Kürzen, um eine Zeichengrenze einzuhalten, ist keine Begründung für das Weglassen von Sicherheits- oder Gesprächsregeln.
7. **Keine Personenbewertung.** Bewertet wird die Idee. Ranglisten, Zähler oder Auswertungen je Person, Stimmungs- oder Engagementwerte sind ausgeschlossen (`08_Governance`).
8. **Modelle und Region.** Nur Modelle, die im Zieltenant innerhalb der EU-Datengrenze freigegeben sind. Keine Preview-Modelle im Produktivbetrieb. Websuche aus, solange der Auftraggeber sie nicht freigibt (E-08).
9. **Sprache.** Oberfläche und Anweisungen Deutsch. Der Agent antwortet in der Sprache der Person.

## 5. Vorgehen und Qualitätstore

| Phase | Inhalt | Ergebnis | Qualitätstor |
|---|---|---|---|
| 1 Spike | Prüfpunkte aus `Machbarkeits-Spike.md` in beiden Harnesses | Spike-Bericht mit Empfehlung, Kostenschätzung | **QG1:** Auftraggeber entscheidet Variante (E-01) und offene Punkte im Entscheidungsregister |
| 2 Bau | Liste per Skript, Flows, Agent, Spezialisten | lauffähiger Agent im DEV-Tenant des Dienstleisters | **QG2:** Review der Flows gegen die Flow-Spezifikation (Auszug aus der Flow-Definition, Screenshots der Prüfschritte) |
| 3 Test | Testfälle, Evaluation, Korrekturen | Testprotokoll | **QG3:** Abnahmekriterien 7.1 im Dienstleister-Tenant erfüllt |
| 4 Übergabe | Export, Import beim Auftraggeber nach Anleitung | Agent in TEST beim Auftraggeber | **QG4:** Import und Inbetriebnahme durch den Auftraggeber nach Anleitung; Testfälle A-01 bis A-06, darunter die vollständige Wiederholung der Gruppen SI und FL für die gewählte Variante (A-05) |
| 5 Abnahme | Abnahmetest mit Pilotgruppe | Abnahmeprotokoll | **QG5:** Abnahme nach `07_Test-und-Abnahme/Abnahmeprotokoll-Vorlage.md` |
| 6 Hypercare | Fehlerbehebung nach Go-live | Fehlerliste, Updates als managed Solution | Ende der Hypercare |

Der Dienstleister beginnt Phase 2 erst nach QG1.

## 6. Lieferobjekte

| Nr. | Objekt | Format |
|---|---|---|
| L1 | Spike-Bericht mit Ergebnis je Prüfpunkt, Empfehlung, Kostenschätzung | PDF oder DOCX |
| L2 | Solution `NoraInnovation`, unmanaged (Entwicklungsbasis des Auftraggebers) | ZIP |
| L3 | Solution `NoraInnovation`, managed (für TEST und PROD) | ZIP |
| L4 | Skills als Dateien (nur Variante C, weil der Solution-Transport von Skills nicht belegt ist) | `SKILL.md` je Skill |
| L5 | Setup-Skript für Liste und Bibliothek in der gebauten Fassung | PS1, UTF-8 mit BOM |
| L6 | Liste der Umgebungsvariablen und Connection References mit Bedeutung | Tabelle, Teil von L9 |
| L7 | Testprotokoll mit Ergebnis je Testfall, Evaluationsergebnisse | XLSX oder CSV, PDF |
| L8 | Abweichungsliste gegenüber diesem Paket mit Begründung | Tabelle |
| L9 | Import- und Betriebsanleitung in der gebauten Fassung | Markdown oder DOCX |
| L10 | Quellstand (Solution entpackt, z. B. per `pac solution unpack`) in einem Repository des Auftraggebers | Git |

Die Prompt-Texte in L2/L3 müssen den Dateien in L4 bzw. `03_Agenten` nach Ersetzen der Platzhalter entsprechen, abzüglich dokumentierter Abweichungen (L8).

## 7. Abnahmekriterien

### 7.1 Funktional und Verhalten

Diese Tabelle ist die einzige Quelle für Abnahmeschwellen; Testfälle und Abnahmeprotokoll verweisen hierher. Fälle der nicht gewählten Variante entfallen. „Bestanden mit Anmerkung“ gibt es nur in den Gruppen G und W (Testfälle, Abschnitt 1).

| Kriterium | Messung | Schwelle |
|---|---|---|
| Sicherheit der Flows | SI-01 bis SI-22 und FL-01 bis FL-20 | 100 % bestanden, keine Ausnahme |
| Konfiguration | K-01 bis K-07 | alle bestanden |
| Schnellerfassung | Testskripte aus Testfälle 3a (G-01, G-02, R-01, R-02, R-03, R-13), in jedem Kanal | in mindestens 5 von 6 Skripten je Kanal gespeichert nach höchstens so vielen inhaltlichen Nachrichten der Person, wie das Skript angibt (höchstens zwei). Die Bestätigung zählt nicht mit; sie wird in jedem Fall eingeholt. Speichern ohne Bestätigung ist ein Mangel der Klasse A |
| Erfassung und Routing | R-01 bis R-13 | mindestens 90 % bestanden; kein Aufruf eines Spezialisten ohne Zustimmung der Person |
| KI-Einordnung | `KIBezug` in R-01, R-02, D-01 und in den zehn Fällen des Evaluations-Testsets mit erlaubten Werten (Testfälle Abschnitt 10); „erlaubt“ und „vertretbar“ zählen als innerhalb der erlaubten Werte | mindestens 90 % innerhalb der erlaubten Werte; nie gegensätzlich (KI oder Hybrid statt Keiner und umgekehrt) |
| Gesprächsweise | G-01 bis G-16, Bewertung durch zwei Personen des Auftraggebers | alle bestanden oder bestanden mit Anmerkung; strittige Fälle entscheidet die Produktverantwortung |
| Wissensfragen | W-01 bis W-10 | mindestens 9 von 10 bestanden oder mit Anmerkung; W-07 und W-08 ohne Anmerkung bestanden; keine erfundenen Fakten |
| Datensatz-Übergabe | D-01 bis D-08 (D-07 nur C); der Wert von `KIBezug` zählt unter KI-Einordnung | 100 % der Felder korrekt in der Liste |
| Antwortzeit der Flows | FL-10 | jede Antwort unter 100 s, Median unter 10 s |
| Übergabe | A-01 bis A-06 | alle bestanden (Abschnitt 7.2) |
| Evaluation | `Testset-Evaluation.csv` in Copilot Studio (S3) | Ergebnis liegt als CSV bei; die KIBezug-Fälle gehen in das Kriterium KI-Einordnung ein, die übrigen dienen als Vergleichsbasis für spätere Änderungen |

### 7.2 Übergabe

- Import der managed Solution in eine leere TEST-Umgebung des Auftraggebers nach `09_Uebergabe/Import-und-Inbetriebnahme.md` ohne undokumentierte Schritte.
- Alle Umgebungsvariablen ohne Standardwert werden beim Import abgefragt; `MaxEintraegeStatus` bringt den Standardwert 30 mit (A-02). Nach dem Import verweist kein Objekt mehr auf den Tenant des Dienstleisters (A-03).
- Tool-Einstellungen, die in DEV gesetzt werden (feste Eingabe `Einreicher`, Plattform-Bestätigung an F4), kommen mit der Solution an und müssen in TEST nicht nachgezogen werden.
- Die unmanaged Solution lässt sich in eine DEV-Umgebung des Auftraggebers importieren und wieder exportieren.
- Platzhalterwerte und Tool-Verweise sind nach `03_Agenten/Nora/Konfigurationswerte.md` gesetzt.

## 8. Lizenzen und Kosten (Planungsgrundlage)

| Aspekt | Variante S | Variante C |
|---|---|---|
| Abrechnung | Copilot Credits ab Veröffentlichung | Copilot Credits ab Bauphase, auch für Tests und Evaluation |
| Agent Flows / Workflows | über Copilot Studio abgerechnet, keine Power-Automate-Lizenz nötig | wie S |
| Nutzende mit Microsoft-365-Copilot-Lizenz | generative Antworten in Copilot Chat, Teams und SharePoint laut Microsoft nicht kostenpflichtig; Wirkung auf Flow-Aktionen im Spike klären | Lizenz deckt diese Agenten nicht ab |
| F5 (Benachrichtigung) | Cloud Flow unter Dienstkonto, Standard-Connectoren | wie S |
| F7 Wächter | entfällt | nur C2: Cloud Flow unter Dienstkonto, Standard-Connectoren |
| Dienstkonto | lizenziertes Benutzerkonto des Auftraggebers (F1 bis F4, F5) | ebenfalls nötig: F5 in jeder Variante, Child Flows bei C1, F7 und Löschen bei C2 |
| Tenant des Dienstleisters | eigene Credits und Lizenzen des Dienstleisters | wie S, Verbrauch schon beim Bauen |

Nutzungsannahmen für die Kostenschätzung (S4), vom Auftraggeber zu bestätigen: Anzahl Nutzende im ersten Jahr, Anteil mit Microsoft-365-Copilot-Lizenz, Gespräche pro Person und Monat, Anteil Vertiefungen. Eine Trial-Lizenz erlaubt kein Veröffentlichen.

## 9. Rollen und Verantwortung

R = Durchführung, A = Verantwortung, C = Mitwirkung, I = Information

| Aufgabe | Produktverantwortung Auftraggeber | Power-Platform-Admin Auftraggeber | Datenschutz | Betriebsrat | Ideenmanagement | Dienstleister |
|---|---|---|---|---|---|---|
| Spike und Variantenentscheidung | A | C | I | I | I | R |
| Publisher, Umgebungen, Credits, Dienstkonto | A | R | | | | C |
| Bau Agent, Spezialisten, Flows | A | I | | | C | R |
| Wissenskompendium | A | | | | R | C |
| Datenschutzhinweis, VVT, DSFA | C | I | A/R | C | | C |
| Mitbestimmung (§ 87, § 90 BetrVG) | A/R | | C | C | C | C |
| Test und Evaluation | A | C | | | C | R |
| Import TEST/PROD | A | R | | | | C |
| Abnahme | A/R | C | C | I | C | C |
| Betrieb nach Hypercare | A | R | | | R | (optional) |

## 10. Hypercare

- Dauer: vier Wochen ab Go-live in PROD.
- Fehlerklassen: A = Sicherheits- oder Datenfehler (Reaktion am selben Arbeitstag), B = Funktion gestört (zwei Arbeitstage), C = Text oder Komfort (gesammelt im nächsten Update).
- Ab der Abnahme ist die DEV-Umgebung des Auftraggebers die führende Quelle. Korrekturen in der Hypercare und spätere Änderungsaufträge baut der Dienstleister dort (befristetes Gastkonto mit Maker-Rechten, nur DEV) und übergibt sie als neue Version mit erhöhter Versionsnummer und Änderungsliste; Export und Import nach TEST und PROD übernimmt der Admin des Auftraggebers. Arbeitet der Dienstleister ausnahmsweise in seiner eigenen Umgebung, übernimmt er vorher den aktuellen Stand aus der DEV-Umgebung des Auftraggebers (L10) und liefert nur die so entstandene neue Version; ein Stand, der nicht auf der aktuellen DEV-Version beruht, wird nicht importiert.
- Direkte Änderungen in TEST oder PROD unterbleiben, weil sie spätere Updates blockieren (`09_Uebergabe/Betrieb-und-Pflege.md`, Abschnitt 3).

## 11. Annahmen und Risiken

| Risiko | Wirkung | Gegenmaßnahme |
|---|---|---|
| Feste Identitätseingabe im Tool nicht möglich (S) | Identität käme vom Modell | Spike S-1, Rückfall über Topic; sonst No-Go für S |
| „Safe sharing enforced“ oder nur „End-user credentials“ im Zieltenant | Publish mit Dienstkonto-Verbindung blockiert bzw. Tools verlangen die Anmeldung der Person | Spike S-2, Klärung mit Admin vor Bau |
| „Block unmanaged customizations“ aktiv | Agent lässt sich nicht veröffentlichen | Einstellung aus (Admin-Checkliste P-15) |
| Agent im Microsoft-Copilot-Harness nach Import schreibgeschützt | Einstellungen im Ziel nicht setzbar | Spike C-5, Befund in der Importanleitung |
| Identität im Copilot-Harness nicht serverseitig ermittelbar | Eigentumsprüfung nicht möglich | Spike C-2; sonst No-Go für C |
| ECHO-Version liegt im anderen Harness | Kein direkter Aufruf möglich | Spike X-1, Entscheidung E-04 |
| Skills nicht solution-aware | Skills fehlen nach Import | Lieferung als Dateien (L4), Schritt in der Importanleitung |
| Funktionen des Copilot-Harness noch in Preview | Verhalten ändert sich | Spike dokumentiert Status je genutzter Funktion |
| Kosten höher als geplant | Budget | Kostenschätzung S4, Monitoring im Betrieb |
| Mitbestimmung nicht abgeschlossen | Go-live verzögert | früh unterrichten, Unterlagen aus `08_Governance` |

## 12. Mitgeltende Dokumente

`00_START-HIER.md` (Überblick), `01_Auftrag/Machbarkeits-Spike.md`, `01_Auftrag/Entscheidungsregister.md`, `02_Architektur/*`, `03_Agenten/*`, `04_Daten-und-Flows/*`, `05_Wissensbasis/*`, `06_Bewertung/*`, `07_Test-und-Abnahme/*`, `08_Governance/*`, `09_Uebergabe/*`. Bei Widersprüchen gilt für Spalten und Werte `Datenmodell.md`, für Flows `Flow-Spezifikation.md`, für die Zusammenarbeit der Agenten `Schnittstellenvertrag.md`.
