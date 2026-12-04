# Betrieb und Pflege

Stand: 04.12.2026

## 1. Rollen im Betrieb

| Rolle | Aufgaben |
|---|---|
| Produktverantwortung | fachliche Änderungen an Nora, Freigabe von Änderungen, Kennzahlen |
| Power-Platform-Admin | Umgebungen, Importe, Verbindungen, Dienstkonto, Credits |
| Ideenmanagement | Liste pflegen, Rückmeldungen nachhalten, Wissenskompendium aktualisieren |
| Gremium | Bewertung nach `06_Bewertung/Reviewer-Pfad.md` |
| Dienstleister (optional) | Weiterentwicklung als neue Version der Solution |

## 2. Regelmäßige Aufgaben

| Aufgabe | Rhythmus | Wer |
|---|---|---|
| Fehlgeschlagene Flow-Läufe prüfen | wöchentlich (besser: automatische Warnung) | Admin |
| Ansicht „Rückmeldung fehlt“ leeren | nach jeder Gremiumssitzung | Ideenmanagement |
| Einträge „Eingereicht“ älter als die Sichtungsfrist prüfen | wöchentlich | Ideenmanagement |
| Verbrauch an Copilot Credits | monatlich | Admin |
| Evaluation mit `Testset-Evaluation.csv` | nach jeder Änderung an Anweisungen, Wissen oder Modell; sonst quartalsweise | Produktverantwortung |
| Wissenskompendium aktualisieren | bei Prozessänderung, mindestens halbjährlich | Ideenmanagement |
| Berechtigungen der Liste und Bibliothek prüfen | halbjährlich | Site-Besitzer |
| Löschfristen anwenden (falls ohne F6) | quartalsweise | Ideenmanagement |
| Dienstkonto: Anmeldung, Lizenz, Verbindungen gültig | quartalsweise | Admin |
| Löschkonzept und Betriebsvereinbarung überprüfen | jährlich | Datenschutz, Betriebsrat |

Kennzahlen nur aggregiert und ohne Personenbezug: Anzahl Ideen pro Monat, Anteil mit KI-Bezug, Anteil ausgearbeiteter Ideen, Durchlaufzeit bis zur Einschätzung, Anteil mit Rückmeldung.

## 3. Änderungen

**Grundregel:** Geändert wird nur in DEV. TEST und PROD erhalten Änderungen ausschließlich als neue Version der managed Solution. Direkte Änderungen in einer managed Umgebung legen eine unmanaged Schicht über die Komponente; spätere Updates wirken dann nicht mehr.

Ablauf:
1. Änderung in DEV vornehmen, Versionsnummer der Solution erhöhen.
2. Betroffene Testgruppen wiederholen (siehe Tabelle), Evaluation laufen lassen.
3. Änderung im eigenen Änderungsprotokoll festhalten (was, warum, Testnachweis).
4. Export managed, Import in TEST, Abnahme durch Produktverantwortung, Import in PROD.

| Änderung | Wiederholen | Information |
|---|---|---|
| Anweisungen von Nora oder einem Spezialisten | R, D, G, W, Evaluation | Betriebsrat bei inhaltlicher Änderung der Gesprächsführung (BV-Eckpunkt 8) |
| Flows | SI, FL, D | – |
| Datenfelder oder Auswahlwerte | alles; vorher `Datenmodell.md`, Skript, Flows, Schnittstellenvertrag und Prompts gemeinsam ändern | Betriebsrat und Datenschutz |
| Wissenskompendium | W | – |
| Modellwechsel | R, D, G, W, Evaluation | Datenschutz, wenn sich Region oder Anbieter ändert |

Beim Ändern von Auswahlwerten müssen Liste, Flow-Prüfungen (Flow-Spezifikation 2.5), Schnittstellenvertrag und alle Prompts zeichengleich bleiben. `tools/pruefe_paket.py` prüft die Paketdateien darauf.

## 4. Umgebungsvariablen ändern

1. Wert in Power Apps (Solution oder Default Solution) ändern.
2. Agent neu veröffentlichen.
3. Betroffene Flows einmal speichern oder aus- und einschalten.

## 5. ECHO austauschen (K5)

1. Einbindungsweg nach E-04 festlegen.
2. Prüfen, ob die aktuelle ECHO-Version die Schnittstelle aus `03_Agenten/Schnittstellenvertrag.md`, Abschnitt 6, erfüllt: Datensatz mit `BusinessCase`, `Empfehlung` (Umsetzen, Pilotieren, Vertiefen, Verwerfen) und `Quelle: Business Case`; speichert nicht selbst.
3. Platzhalter ersetzen bzw. Connected Agent einbinden, Routing-Beschreibung anpassen.
4. Testfälle R-07, R-09, D-04 wiederholen.

## 6. Störungen

| Störung | Erste Maßnahme |
|---|---|
| Nora meldet „konnte nicht speichern“ gehäuft | Flow-Läufe prüfen; Verbindung des Dienstkontos (Kennwort, MFA, Conditional Access) |
| Personen sehen ihre Einträge nicht | Office-365-Users-Aufruf im Flow; `EinreicherId` des Eintrags |
| Rückmeldungen kommen nicht an | F5 eingeschaltet? Trigger-Bedingung, Teams-Verbindung, Person noch im Tenant |
| Antworten erfinden Prozessdetails | Wissensquelle erreichbar? Allgemeines Modellwissen versehentlich an? Evaluation W wiederholen |
| Verdacht auf Datenabfluss oder fremde Einträge sichtbar | Agent-Freigabe sofort auf Admin beschränken, Fehlerklasse A an Dienstleister und Datenschutz |

## 7. Außerbetriebnahme

Agent-Freigabe entziehen, Kanäle entfernen, Flows ausschalten, Daten nach Löschkonzept behandeln (Liste exportieren und archivieren oder löschen), Transkripte nach Frist löschen lassen, Dienstkonto deaktivieren, Solution deinstallieren.
