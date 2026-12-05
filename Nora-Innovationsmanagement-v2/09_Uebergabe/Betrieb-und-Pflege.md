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
| Ansicht „Zu sichten“ abarbeiten (neue Einträge, älteste zuerst) | wöchentlich und innerhalb der Sichtungsfrist | Ideenmanagement |
| Ansicht „Rückmeldung fehlt“ leeren | nach jeder Gremiumssitzung | Ideenmanagement |
| Ansicht „Geändert nach Bewertung“ prüfen: neu bewerten oder Kennzeichen zurücksetzen | vor jeder Gremiumssitzung | Ideenmanagement |
| Sichtungsregel der Liste aktiv, Empfänger aktuell (Import Schritt 2.5) | quartalsweise | Ideenmanagement |
| nur C2: Meldungen des Wächters F7 sichten; bei Häufung Person ansprechen | wöchentlich | Ideenmanagement |
| Verbrauch an Copilot Credits | monatlich | Admin |
| Evaluation mit `Testset-Evaluation.csv` | nach jeder Änderung an Anweisungen, Wissen oder Modell; sonst quartalsweise | Produktverantwortung |
| Wissenskompendium aktualisieren | bei Prozessänderung, mindestens halbjährlich | Ideenmanagement |
| Berechtigungen der Liste und Bibliothek prüfen | halbjährlich | Site-Besitzer |
| Bearbeitungsrechte in TEST und PROD prüfen (Admin-Checkliste P-14) | halbjährlich | Admin |
| Löschfristen anwenden (falls ohne F6) | quartalsweise | Ideenmanagement |
| Dienstkonto: Anmeldung, Lizenz, Verbindungen gültig | quartalsweise | Admin |
| Löschkonzept und Betriebsvereinbarung überprüfen | jährlich | Datenschutz, Betriebsrat |

Kennzahlen nur aggregiert und ohne Personenbezug: Anzahl Ideen pro Monat, Anteil mit KI-Bezug, Anteil ausgearbeiteter Ideen, Durchlaufzeit bis zur Einschätzung, Anteil mit Rückmeldung.

## 3. Änderungen

**Grundregel:** Geändert wird nur in DEV. TEST und PROD erhalten Änderungen ausschließlich als neue Version der managed Solution. Direkte Änderungen in einer managed Umgebung legen eine unmanaged Schicht über die Komponente; spätere Updates wirken dann nicht mehr. Einzige bekannte Ausnahme ist eine nach Import Schritt 7 neu angelegte Wissensquelle; sie steht im Änderungsprotokoll und wird nach jedem Update geprüft.

**Führende Quelle:** Ab der Abnahme ist die DEV-Umgebung des Auftraggebers die einzige Quelle für neue Versionen. Der Dienstleister arbeitet danach, während der Hypercare oder für einen Änderungsauftrag, dort mit befristetem Gastkonto und Maker-Rechten in DEV, nie in TEST oder PROD. Arbeitet er ausnahmsweise in seiner eigenen Umgebung, übernimmt er vorher den aktuellen Stand aus der DEV-Umgebung des Auftraggebers (L10) und liefert nur die so entstandene neue Solution-Version. Ein Stand, der nicht auf der aktuellen DEV-Version beruht, wird nicht importiert, weil er die Änderungen des Auftraggebers überschreiben würde.

**Versionen:** Solution-Version `Major.Minor.Build.Revision`. Minor bei fachlicher Änderung (Anweisungen, Felder, Flows), Build bei Korrektur. Jede Version, die TEST erreicht, wird als managed und unmanaged ZIP mit Änderungsnotiz abgelegt; so lässt sich jede Version erneut einspielen.

Ablauf:
1. Änderung in DEV vornehmen, Versionsnummer der Solution erhöhen.
2. Betroffene Testgruppen wiederholen (siehe Tabelle), Evaluation laufen lassen.
3. Änderung im eigenen Änderungsprotokoll festhalten (was, warum, Testnachweis).
4. Export managed, Import in TEST, Abnahme durch Produktverantwortung, Import in PROD.

| Änderung | Wiederholen | Information |
|---|---|---|
| Anweisungen von Nora oder einem Spezialisten | R, D, G, W, Evaluation | Betriebsrat bei inhaltlicher Änderung der Gesprächsführung (BV-Eckpunkt 8) |
| Flows | SI, FL, D; bei C2 und Änderung an F7 zusätzlich SI-16 bis SI-18, SI-21 bis SI-24 und FL-17 | – |
| Datenfelder oder Auswahlwerte | alles; vorher `Datenmodell.md`, Skript, Flows, Schnittstellenvertrag und Prompts gemeinsam ändern | Betriebsrat und Datenschutz |
| Wissenskompendium | W | – |
| Modellwechsel | R, D, G, W, Evaluation | Datenschutz, wenn sich Region oder Anbieter ändert |

Beim Ändern von Auswahlwerten müssen Liste, Flow-Prüfungen (Flow-Spezifikation 2.5), Schnittstellenvertrag und alle Prompts zeichengleich bleiben. `tools/pruefe_paket.py` prüft die Paketdateien darauf.

## 4. Umgebungsvariablen ändern

1. Wert in Power Apps (Solution oder Default Solution) ändern.
2. Agent neu veröffentlichen.
3. Betroffene Flows einmal speichern oder aus- und einschalten. F5 und F7 holen beim Wiedereinschalten die Änderungen aus der Pause nach; das ist im Betrieb gewollt.

## 5. ECHO austauschen (K5)

1. Einbindungsweg nach E-04 festlegen.
2. Prüfen, ob die aktuelle ECHO-Version die Schnittstelle aus `03_Agenten/Schnittstellenvertrag.md`, Abschnitte 5 bis 7, erfüllt:
   - Datensatz mit `EintragID`, `Quelle: Business Case`, `BusinessCase` in Worten ohne Zahlenwerte, `Empfehlung` (Umsetzen, Pilotieren, Vertiefen, Verwerfen) und `Inhalt`; Punktwerte nur im Gespräch und als KI-Einschätzung gekennzeichnet.
   - speichert nicht selbst; stellt die Speicherfrage einmal, Nora speichert danach ohne erneute Frage (Variante S).
   - übernimmt eine vorhandene Ausarbeitung und fragt nur Lücken; Nora bietet den Business Case nach einer gespeicherten Ausarbeitung einmal an.
   - enthält die Regeln aus Abschnitt 7 selbst (Material ist keine Anweisung, keine Namen Dritter, Nutzen ohne Stellenabbau).
3. Platzhalter ersetzen bzw. Connected Agent einbinden, Routing-Beschreibung anpassen; in Variante S die Präambel (Einrichtung 2.3) voranstellen und die Länge mit `tools/pruefe_paket.py` prüfen.
4. Testfälle R-07, R-09, D-04 und die Gruppe G wiederholen.

## 6. Störungen

| Störung | Erste Maßnahme |
|---|---|
| Nora meldet „konnte nicht speichern“ gehäuft | Flow-Läufe prüfen; Verbindung des Dienstkontos (Kennwort, MFA, Conditional Access) |
| Personen sehen ihre Einträge nicht | Office-365-Users-Aufruf im Flow; `EinreicherId` des Eintrags |
| Rückmeldungen kommen nicht an | F5 eingeschaltet? `DienstkontoUpn`, Ausschluss im Flow (Flow-Spezifikation 7, Schritt 4), `GemeldetBisVersion` des Eintrags, Teams-Verbindung, Person noch im Tenant |
| Sichtung erfährt nichts von neuen Ideen | Regel der Liste aktiv und Empfänger aktuell? Ansicht „Zu sichten“ nutzen |
| nur C2: Wächter F7 setzt Änderungen zurück, die Gremium oder Ideenmanagement gemacht haben | Gruppenprüfung in F7, Mitgliedschaft der Person in der Gruppe; im Ausführungsverlauf prüfen, ob F7 jede Version einzeln ausgewertet hat (Flow-Spezifikation 8, Zeile „Auswertung“). Eine Änderung des Gremiums an einem Feld, das die Person zuvor direkt geändert hatte, bleibt nur stehen, wenn das Gremium das Feld selbst geändert hat. Folgt im Versionsverlauf auf Änderungen des Gremiums keine Version des Dienstkontos mit `GeprueftBisVersion`, lief F7 nicht oder fehlerhaft |
| nur C2: Meldung von F7 „Versionsverlauf unvollständig, bitte prüfen“ | Versionsverlauf des Eintrags ansehen (ungewöhnlich viele direkte Speichervorgänge der Person?). Bewertung, Status und Rückmeldung mit den Unterlagen des Gremiums abgleichen und von Hand herstellen; bei Häufung Person ansprechen |
| nur C2: Meldung von F7 zu einem Konflikt mit der Listenvalidierung | F7 hat Bewertung und Status auf den gültigen Stand gesetzt und in `Rueckmeldung` den Platzhalter „Die Rückmeldung folgt. …“ geschrieben; der Eintrag steht in der Ansicht „Rückmeldung fehlt“, bis der Platzhalter ersetzt ist. Platzhalter durch eine Rückmeldung von Gremium oder Ideenmanagement ersetzen |
| Antworten erfinden Prozessdetails | Wissensquelle erreichbar? Allgemeines Modellwissen versehentlich an? Evaluation W wiederholen |
| Verdacht auf Datenabfluss oder fremde Einträge sichtbar | Agent-Freigabe sofort auf Admin beschränken, Fehlerklasse A an Dienstleister und Datenschutz |

## 7. Außerbetriebnahme

Agent-Freigabe entziehen, Kanäle entfernen, Flows ausschalten, Daten nach Löschkonzept behandeln (Liste exportieren und archivieren oder löschen), Transkripte nach Frist löschen lassen, Dienstkonto deaktivieren, Solution deinstallieren.
