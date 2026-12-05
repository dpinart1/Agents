# Änderungsprotokoll

## Version 2.0 (04.12.2026): Übergabepaket für den Dienstleister

Version 2.0 ersetzt das v1-Paket („Nora-Innovationsmanagement“, Stand Juni 2026) vollständig. Grundlage war eine Prüfung des v1-Pakets mit mehreren unabhängigen Prüfdurchläufen und eine Recherche zum aktuellen Stand von Copilot Studio (Stand 04.12.2026). Der Entwurf von v2 wurde danach ein zweites Mal unabhängig gegengeprüft; die Ergebnisse stehen im Abschnitt „Gegenprüfung des v2-Entwurfs“.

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
| Dienstkonto in allen Varianten, Anmeldename als Umgebungsvariable `DienstkontoUpn` | F5 (und in C2 F7) müssen alle Einträge lesen; der SharePoint-Connector kennt keinen Service Principal |

### Funktionen

| Änderung | Grund |
|---|---|
| Neuer Flow F3 „Eintrag ergänzen“ | Das v1-Konzept sah vor, dass derselbe Eintrag von der Idee zur Ausarbeitung reift. Es gab dafür aber nur einen Flow zum Anlegen; eine Ausarbeitung hätte einen zweiten Eintrag erzeugt |
| F4 mit Fortsetzen, Reaktivieren und Löschen; Löschen, solange die Idee nicht bewertet ist und nicht in Bearbeitung oder im Pilot war | v1 kannte nur Pausieren und Zurückziehen; Löschen auf Wunsch fehlte (Betroffenenrechte) |
| Neuer Flow F5: eine Nachricht an die einreichende Person, wenn Gremium oder Ideenmanagement Status, Einstufung oder Rückmeldung ändern; Feld `Rueckmeldung` | in v1 erfuhr die Person nur auf Nachfrage, was aus ihrer Idee wurde |
| Neuer Flow F7 (nur Schreibweg C2): Wächter für direkte Änderungen in der Liste | in C2 können Mitarbeitende eigene Einträge an den Flows vorbei ändern |
| Schnellerfassung: gespeichert nach höchstens zwei inhaltlichen Nachrichten der Person (die Bestätigung zählt nicht mit und entfällt nie), Nora formuliert Titel und Beschreibung selbst | Kernziel „niederschwellig“; v1 führte über vier Modi, die Nora auch im Gespräch nannte („Modus 3“) |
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
| – | `Quelle` (Herkunft des aktuellen Stands: F1 setzt die Erfassung, F3 die letzte Vertiefung), `Workshop`, `Bereich`, `Nutzenindikation`, `StatusVorher`, `GeaendertNachBewertung`, `Rueckmeldung`, Gremiumsfelder 1 bis 5, `BewertetAm`, `Erfindungspruefung` | Nachvollziehbarkeit, Wiederherstellen des Status nach Pause oder Zurückziehen, Ergänzungen nach der Bewertung sichtbar machen, Gremiumsbewertung, Erfindungsweiche |

Übernahme eines v1-Bestands: `04_Daten-und-Flows/Datenmodell.md`, Abschnitt 8.

### Setup und Testdaten

| Änderung | Grund |
|---|---|
| Liste nur per Skript; Excel-Importweg entfällt | ein Import aus Excel erzeugt abweichende interne Spaltennamen |
| Skript mit Indizes, fünf Ansichten („Alle Einträge“, „Zu sichten“, „Zu bewerten“, „Rückmeldung fehlt“, „Geändert nach Bewertung“), Listenvalidierung für die Rückmeldepflicht, Berechtigungsstufen „Nora Bewerten“ und für C2 „Nora Mitwirken“, „Nora Pflege“, „Nora Dienstkonto“, Option für Elementebene-Berechtigungen und Suchausschluss (`-NoCrawl`, E-19), UTF-8 mit BOM | vollständige und wiederholbare Einrichtung |
| Testdaten synthetisch mit Platzhaltern für Testpersonen | die v1-Beispieldatei enthielt eine personenbezogene Beispieladresse |

### Governance

| Änderung | Grund |
|---|---|
| Ordner `08_Governance` mit Vorlagen für Datenschutzhinweis, VVT, DSFA-Schwellwert, Eckpunkte Betriebsvereinbarung, Löschkonzept, KI-Verordnung und Admin-Checkliste | v1 enthielt dazu keine Unterlagen |
| Keine Bewertung von Personen als Grundsatz in Datenmodell, Prompts und Ansichten; Gremiumsansicht ohne Einreicher | Mitbestimmung und Einordnung nach KI-Verordnung |
| Recherche-Prompt nur für interne, freigegebene Werkzeuge; Ansprechstellen als Rollen | v1 sah die Recherche mit internen Dokumenten in beliebigen Werkzeugen vor |

### Gegenprüfung des v2-Entwurfs

Der v2-Entwurf wurde von mehreren unabhängigen Prüfdurchläufen gegengelesen, getrennt nach Flows und Sicherheit, Prompts und Gesprächsführung, Daten und Setup, Übergabe und Governance. Plattformaussagen wurden gegen Microsoft Learn geprüft (Stand 04.12.2026). Wesentliche Korrekturen:

| Befund | Korrektur |
|---|---|
| Ein „Pre tool use“-Hook im Microsoft-Copilot-Harness kann die Identität nicht sicher liefern (keine garantierten Metadaten, Fehlermodus „Continue“) | Identität in Variante C ausschließlich im Workflow über „Get my profile (V2)“ (Flow-Spezifikation 2.3, Spike C-2) |
| Neben „Sharing agents with embedded maker credentials“ kann auch „Control maker credential options“ Maker-Credentials verhindern | beide Einstellungen in Spike S-2, Admin-Checkliste P-09 und Importanleitung |
| „Block unmanaged customizations“ war als Schutz gegen Änderungen in TEST und PROD vorgesehen; laut Microsoft lässt sich dann kein Copilot-Studio-Agent veröffentlichen | Einstellung aus (P-15); Schutz über managed Solution und eng vergebene Bearbeitungsrechte (P-14, SI-19) |
| Klassische SharePoint-Benachrichtigungen („Alerts“) hat Microsoft ab Juli 2026 abgeschaltet | Sichtung über eine SharePoint-Regel der Liste oder einen kleinen Flow, dazu die Ansicht „Zu sichten“ |
| C2: Mitarbeitende konnten mit „Mitwirken“ löschen; Gremium, Ideenmanagement und Dienstkonto sahen ohne „Override List Behaviors“ fremde Einträge nicht | Stufe „Nora Mitwirken“ ohne Löschen, Stufen mit „Override List Behaviors“, Löschen über Child Flow `NoraC2_Loeschen`, Wächter F7 |
| Löschen nach einer Bewertung war über Pausieren oder Zurückziehen erreichbar; Fortsetzen stellte nur den Status vor einer Pause wieder her | `StatusVorher` für Pausieren und Zurückziehen, Löschprüfung schließt ihn ein; Papierkorb (93 Tage) im Löschkonzept |
| F3 konnte bewertete Ideen ändern, ohne dass das Gremium es bemerkt | nach der Bewertung nur Anhängen, Kennzeichen `GeaendertNachBewertung`, Ansicht „Geändert nach Bewertung“ |
| F5 schickte bei Einstufung, Status und Rückmeldung bis zu drei Nachrichten | Bündelung über fünf Minuten, eine Nachricht mit dem Endstand (FL-12, FL-13) |
| Speicherfrage doppelt (Spezialist und Nora) | Spezialist fragt einmal; kommt ein Datensatz zurück, speichert Nora ohne erneute Frage (Schnittstellenvertrag, Spike S-3) |
| Datenhinweis kam erst nach der Zustimmung und nannte die Protokollierung nicht | Hinweis vor der ersten Speicher- oder Vertiefungsfrage, wortgleich in Nora und `08_Governance`, mit `{{TRANSKRIPT_FRIST}}` (G-11) |
| ECHO-Punktwerte wären im Datensatz gelandet | `BusinessCase` in Worten ohne Zahlenwerte; Punktwerte nur im Gespräch als KI-Einschätzung |
| Abnahmeschwellen standen an mehreren Stellen mit abweichenden Werten | eine Schwellentabelle in Leistungsbeschreibung 7.1; Testskripte für die Schnellerfassung (Testfälle 3a); KI-Einordnung mit erlaubten Werten im Evaluations-Testset |
| Umgebungsvariablen mit Standardwert fragt der Import nicht ab | Export ohne Standardwert außer `MaxEintraegeStatus` (Konfigurationswerte, A-02) |
| Nach der Übergabe war offen, wo Änderungen entstehen | DEV-Umgebung des Auftraggebers ist führend; Dienstleister arbeitet dort oder übernimmt vorher deren Stand (Leistungsbeschreibung 10, Betrieb 3) |
| Testdaten kollidierten mit den Erfassungstests | Testdaten so gewählt, dass R-01 bis R-03 und D-01 keinen Eintrag treffen; R-09 nutzt einen nicht ausgearbeiteten Eintrag |

Eine Schlussprüfung des fertigen Pakets (vier Prüfcluster, jeder Befund von einem zweiten, anderen Modell gegengeprüft) ergab weitere Korrekturen:

| Befund | Korrektur |
|---|---|
| C2: Die Person konnte `StatusVorher` direkt setzen oder direkt pausieren (`StatusVorher` leer) und so Löschregel und Fortsetzen umgehen | F7 schützt `StatusVorher` und setzt es selbst wie F4; F4 und `NoraC2_Loeschen` werten nur `Eingereicht`, `In Prüfung`, `In Bearbeitung`, `Pilot` aus (Flow-Spezifikation 6 und 8, SI-21) |
| C2: F7 setzte die Markierung `GeaendertNachBewertung` aus F3 zurück; direkte Änderungen an Inhalt oder Business Case nach der Bewertung blieben unmarkiert | Wechsel auf Ja bleibt, Ja → Nein durch die Person wird zurückgesetzt; jede inhaltliche Änderung nach der Bewertung setzt Ja (FL-17 gilt auch für C2) |
| Listenvalidierung verwies auf den internen Namen `[Rueckmeldung]`; Formeln lösen Anzeigenamen auf, das Skript wäre vor den Berechtigungen abgebrochen | Formel mit `[Rückmeldung]`; ein Fehler dort bricht das Skript nicht mehr ab (Setup-Skript, Reviewer-Pfad) |
| C2: Testeinträge gehörten dem einspielenden Konto; F7 hätte Import und v1-Übernahme als neue Einträge überschrieben | Schalter `-C2` in `Testdaten-einspielen.ps1` setzt nur den Ersteller (Testperson); Import und Übernahme laufen unter einem Konto der Besitzergruppe, deren Versionen F7 nicht auswertet. F7 bleibt eingeschaltet: Sein Polling-Trigger holt nach dem Wiedereinschalten alle Änderungen nach, Ausschalten schützt einen Import also nicht |
| Bereich und Workshop wurden erst bei 500 Zeichen gekürzt, die Spalten fassen 255 | Längen in Flow-Spezifikation 2.5 und Datenmodell 2.1 angeglichen |
| Testdaten prüften die Löschbedingungen nicht getrennt; kein positiver Löschfall | zwei Testeinträge ergänzt (bewertet in Prüfung; in Bearbeitung ohne Bewertung), FL-19 für erfolgreiches Löschen und `NoraC2_Loeschen` |
| F5: Eine spätere Änderung der Person oder des Dienstkontos konnte die Nachricht zu einer Gremiumsänderung verschlucken; Parallelität 1 hätte Nachrichten stundenlang verzögert; der C2-Ausschluss verglich den UPN | Auswertung je Version, nur Änderungen nicht ausgeschlossener Bearbeiter zählen (FL-20); Parallelität Standard; Vergleich über die Objekt-ID |
| v1-Übernahme: abgelehnte Altideen ohne Rückmeldung wären an der Listenvalidierung gescheitert | Rückmeldung übernehmen oder Standardtext des Ideenmanagements (Datenmodell 8) |
| Versionsverlauf: Aussage galt nur für S und C1 | je Variante beschrieben (Datenmodell 4) |
| ALM nach der Übergabe in Betrieb und Leistungsbeschreibung unterschiedlich | eine Regel: Arbeit in der DEV des Auftraggebers, ausnahmsweise eigene Umgebung nur auf Basis des aktuellen DEV-Stands |
| Importanleitung: Office-365-Users-Verbindung mit Dienstkonto für F1 bis F4 in Variante S fehlte | Verbindungstabelle und Diagramm 3 ergänzt |
| Einrichtungsanleitung ließ den Dienstleister die Variante entscheiden | Auftraggeber entscheidet nach Empfehlung (E-01, QG1) |
| Maker-Credentials in P-09 nur für S verlangt | auch C1 und, für `NoraC2_Loeschen`, C2 |
| Löschkonzept nannte das Ende des Papierkorbs „endgültig“; Microsoft hält Sicherungen noch 14 Tage | Datenschutzhinweis, Löschkonzept, Architektur und Testkompendium ergänzt |
| Verlangte die Person gleich eine Vertiefung, gab der Spezialist (S) nur eine Kurzfassung des Datenhinweises ohne Protokollierung | Präambel mit dem vollständigen Wortlaut; G-11 mit zweitem Lauf |
| ECHO-Schnittstelle (Schnittstellenvertrag 6) nannte nicht alle Felder aus 3.1, etwa `Quelle: Business Case` | Ausgabe vollständig; Längenbudget für die neue ECHO-Version genannt |
| „Dort ergänzen“ nach der Ähnlichkeitsfrage hätte Titel und Kurzbeschreibung überschrieben | Nora übergibt nur Nummer und neuen Gedanken als Inhalt; R-10 mit Listenergebnis |
| Nora durfte wörtlich keine E-Mail-Adressen nennen, auch nicht die Kontaktadressen von Stellen | Verbot auf Adressen von Personen begrenzt (Nora, Schnittstellenvertrag 7) |
| v1-Übernahme hätte Scores und Punktwerte gespeichert | nur Texte in Worten, Scores nicht übernehmen (Datenmodell 8, E-17) |
| KI-Einordnung in R-01, R-02 und D-01 ohne festen Wertesatz, R-02 widersprach dem Testset | erlaubte, vertretbare und nicht erlaubte Werte wie im Testset |
| Testset erwartete bei Wissensfragen ein Angebot, Nora antwortet dort ohne Angebot | Erwartungen angeglichen |
| ECHO-Platzhalter: Treiberbaum mit Punktwerten im Ergebnis; QWEN speicherte einen Zwischenstand als UseCase | Einfluss in Worten, D-04 prüft `Inhalt`; Zwischenstand ohne `Typ`, D-08 prüft den Typ |
| Bei Frust bot Nora die Erfassung nicht an (G-03); Beispielwert der Anlaufstellen nannte die Führungskraft (G-09); Umstellung auf „Sie“ nicht beschrieben | Nora, Leitfaden P6 und Konfigurationswerte ergänzt |

Eine dritte Prüfrunde auf diese Korrekturen (gleiches Verfahren) ergab:

| Befund | Korrektur |
|---|---|
| F5 und F7 entschieden nach dem Bearbeiter der auslösenden Version. Der SharePoint-Trigger fasst aber die Änderungen eines Abfrageintervalls zu einem Lauf zusammen: F5 konnte die Nachricht zu einer Gremiumsänderung verlieren, F7 eine Gremiumsbewertung zurücksetzen oder eine direkte Änderung stehen lassen | F5 und F7 werten jede Version einzeln aus. Die technischen Spalten `GemeldetBisVersion` (F5) und `GeprueftBisVersion` (F7, nur C2) halten fest, bis zu welcher Version verarbeitet ist, weil der Connector die Fenstergrenzen nicht als Versionen ausgibt (Datenmodell 2.6, Flow-Spezifikation 7 und 8, SI-17, SI-22, FL-20) |
| C2: Löschen oder Fortsetzen unmittelbar nach einer direkten Änderung, bevor F7 lief, prüfte nur die aktuellen Werte | `NoraC2_Loeschen` prüft zusätzlich den Versionsverlauf; das kurze Restrisiko beim Fortsetzen ist benannt, F7 setzt es danach zurück (Architektur 3.1, Datenmodell 3, SI-21) |
| Namenstabelle der Aktionen (Flow-Spezifikation 2.3a) führte eine nicht mehr genutzte Aktion, neue fehlten | Tabelle angeglichen |
| Versionsverlauf C2: Löschungen erzeugen keine Version, F7 schreibt nicht nur Rücksetzungen | Datenmodell 4 korrigiert |
| KI-Einordnung wurde unterschiedlich gezählt (acht oder zehn Testset-Fälle; D-01 unter der 100-%-Schwelle der Datensätze) | zehn Fälle, „erlaubt“ und „vertretbar“ einheitlich; D-01 prüft nur, ob `KIBezug` gefüllt ist (Testfälle 10, Leistungsbeschreibung 7.1) |
| G-03 erwartete ein Erfassungsangebot auch bei Frust ohne Idee | Erwartung an Nora und P6 angeglichen, zweiter Lauf mit enthaltener Idee |
| Als Connected Agent eingebundenes ECHO hätte den Datenhinweis nicht gegeben | Schnittstellenvertrag 6 verlangt den Präambel-Inhalt samt Hinweis; Governance 3 angeglichen |
| Schnittstellenvertrag nannte für QWEN pauschal `UseCase`, auch beim Zwischenstand | Zwischenstand ohne `Typ` |
| Änderungsregel für den Datenhinweis nannte die Präambel nicht | Governance 3 ergänzt; `tools/pruefe_paket.py` vergleicht den Wortlaut an allen fünf Stellen |
| Anleitung für die Anrede „Sie“ ließ Flow-Meldungen und weitere Du-Texte aus | Konfigurationswerte ergänzt |
| A-05 verlangte SI und FL in TEST, die Testdaten waren nur für den Tenant des Dienstleisters freigegeben | Einspielen in die Testliste der TEST-Umgebung zugelassen, danach löschen |
| Regressionstabelle (Betrieb 3) ohne SI-21 und FL-17; Testfälle nannten die XLSX statt der eingespielten CSV | ergänzt bzw. korrigiert |

Eine vierte Prüfrunde auf diese Korrekturen (gleiches Verfahren) ergab:

| Befund | Korrektur |
|---|---|
| F7 schrieb `GeprueftBisVersion` nur nach Läufen mit einer Personenversion. Versionen von Gremium, Ideenmanagement oder Import blieben bis zur nächsten Änderung der Person ungeprüft und wurden dann mit der späteren Gruppenmitgliedschaft bewertet; nach dem Austritt eines Gremiumsmitglieds oder des Importkontos hätte F7 Bewertungen zurückgesetzt oder Startwerte gesetzt | F7 schreibt den Marker in jedem Lauf mit einer Version, die nicht vom Dienstkonto stammt; Importkonto erst nach gefülltem Marker aus der Besitzergruppe entfernen (Datenmodell 8, Import 5.4, Testdaten-Skript); Testfall SI-23 |
| Keine Regel, wenn die Ausgangsversion von F7 wegen des Versionslimits fehlt; der Rückfall hätte Startwerte gesetzt oder eine manipulierte Version als Ausgangspunkt genommen | Zeile „Unvollständiger Verlauf“ in Flow-Spezifikation 8: Ausgangspunkt ist die letzte Version eines ausgenommenen Bearbeiters vor der ersten Personenversion, sonst nur Marker; Meldung an das Ideenmanagement. Versionslimit 500 statt 50; Testfall SI-24 |
| Die Versionsprüfung in `NoraC2_Loeschen` sperrte das Löschen dauerhaft, sobald irgendeine Version einen Bewertungs- oder Arbeitsstatus zeigte, und war über das Versionslimit umgehbar | Ablehnung nur, solange F7 noch nicht alle Versionen geprüft hat oder die Markerversion fehlt, mit der Bitte, es in einigen Minuten erneut zu versuchen; danach zählen die aktuellen Werte wie bei F4. Datenmodell 3 und Architektur 3.1 angeglichen; FL-19 und SI-21 auf benannten Testdaten-Einträgen (drei neue Einträge von A) |
| Läufe mit mehreren Versionen hingen von Zeitbedingungen ab, die die Testperson nicht steuern kann („vor dem nächsten F7-Lauf“); einige bestanden auch ohne den geprüften Weg, SI-21 Lauf 2 und 4 waren nicht stabil | Testfälle 8: F7 bzw. F5 vor dem Testschritt aus- und danach einschalten, Nachweis über den Versionsverlauf bzw. den Ausführungsverlauf; SI-21 Lauf 1 und 2 warten auf den F7-Lauf |
| FL-13 scheiterte, obwohl F5 wie spezifiziert arbeitete: Das Bündelungsfenster umfasst Abfrageintervall plus 5 Minuten, nicht 5 Minuten | FL-13 nach Eingang der ersten Nachricht, FL-12 innerhalb von 2 Minuten; Bündelungsfenster in Flow-Spezifikation 7 und Architektur 2.4 beschrieben |
| Der aus mehreren Versionen gebildete gültige Stand von F7 konnte gegen die Listenvalidierung verstoßen („Nicht weiterverfolgt“ ohne Rückmeldung); der Schreibzugriff wäre bei jedem Lauf gescheitert | F7 prüft vor dem Schreiben gegen die Validierung, lässt dann die aktuelle Rückmeldung stehen und meldet den Konflikt; SI-22 dritter Lauf |

Bei der Einarbeitung zusätzlich korrigiert: Die Folgeantwort in R-03 („Lieferscheine …“) lag nah am Testdaten-Eintrag „Lieferscheine zentral ablegen“ und konnte die Dublettenfrage auslösen; sie nennt jetzt die Eingangskontrolle.

Eine fünfte Prüfrunde auf diese Korrekturen (gleiches Verfahren) ergab:

| Befund | Korrektur |
|---|---|
| `NoraC2_Loeschen` hätte für jede ungeprüfte Version die Gruppenprüfung von F7 gebraucht; Verbindung und `DienstkontoUpn` waren dafür in Import und Konfigurationswerten nicht vorgesehen | Regel vereinfacht: Ablehnung, solange nach `GeprueftBisVersion` eine Version liegt, die nicht vom Dienstkonto stammt; `DienstkontoUpn` für `NoraC2_Loeschen` in Import Schritt 4 und 5 und in den Konfigurationswerten ergänzt |
| Testfälle 1 ordnete SI-23 vollständig den über Nora angelegten Einträgen zu, der zweite Lauf nutzt aber einen Testdaten-Eintrag | Zuordnung je Lauf genannt |
| Nachweis „Version des Dienstkontos“ in SI-23 und in der Regel für Mehr-Versionen-Läufe unterschied F7 nicht vom Marker von F5 | Merkmal auf die Änderung von `GeprueftBisVersion` bezogen |
| SI-22 Lauf 3 hätte auf dem Eintrag aus Lauf 2 (mit Rückmeldung von G) keinen Validierungskonflikt erzeugt | je Lauf ein eigener Eintrag ohne Rückmeldung; Rücksetzwert `offen` genannt |
| FL-19 (C2) nannte für den Aufruf mit fremder Objekt-ID keinen Eintrag und keine Wartezeit auf F7; der Test hätte auch ohne Eigentumsprüfung bestehen können | löschbarer Eintrag „Kalibriertermine im Teamkalender“, erwartete Meldung, F7-Lauf vorher abwarten |
| Diagramm 1 (Laufzeit) nannte noch 50 Versionen | Quelle geändert, Bild neu erzeugt |
| Aussage zum Verhalten des SharePoint-Triggers nach dem Wiedereinschalten war der Quelle zugeschrieben, ohne dort zu stehen | Satz geteilt, Quelle für das Zusammenfassen (SharePoint-Connector, Known limitations) ergänzt, Auswertungsregel als Absicherung benannt |

Zusätzlich präzisiert: Die Kurzfassung der Löschregel in Datenmodell 3 nennt dieselben Status wie die Übergangstabelle.

Eine Schlussprüfung dieser Korrekturen ergab:

| Befund | Korrektur |
|---|---|
| Bei einem Konflikt mit der Listenvalidierung und leerer aktueller Rückmeldung schrieb F7 nur `GeprueftBisVersion`; direkte Änderungen der Person (z. B. Einstufung zurück auf `offen`, `BewertetAm` geleert) blieben stehen, und `NoraC2_Loeschen` hätte eine bewertete Idee gelöscht | F7 schreibt bei jedem Validierungskonflikt den gültigen Stand und in `Rueckmeldung` einen festen Platzhalter mit der Sichtungsstelle; SI-22 dritter Lauf angepasst, vierter Lauf neu |
| `DienstkontoUpn` in Datenmodell 7 ohne `NoraC2_Loeschen`; Folge eines falschen Werts für das Löschen in C2 nicht beschrieben | Datenmodell 7, Import Schritt 5 und Störungstabelle ergänzt |
| Nachprüfung: Mit dem Platzhalter fiel der Eintrag aus der Ansicht „Rückmeldung fehlt“, die Reviewer-Pfad und Betrieb als vollständige Kontrolle nutzen | Ansicht zeigt auch Einträge mit dem Platzhalter (Setup-Skript, Datenmodell 4.1, Reviewer-Pfad, Betrieb); SI-22 prüft das |

Zusätzlich präzisiert: Die Zeile „Ausgenommene Bearbeiter“ von F7 nennt ausdrücklich, dass Läufe nur mit Versionen des Dienstkontos nicht schreiben (zweimal von Prüfern als missverständlich angemerkt); die Kurzfassung der Löschregel in Architektur 2.3 folgt der Übergangstabelle; die Angaben, welche Flows `Sichtungsstelle` nutzen, nennen F3 und F4 statt F5.

Neu hinzugekommene Testfälle: R-13, D-07, D-08, G-16, SI-16 bis SI-24, FL-12 bis FL-20 sowie acht Fälle zur KI-Einordnung im Evaluations-Testset.

Nicht geprüft: Die PowerShell-Skripte wurden nicht ausgeführt und nicht mit einem PowerShell-Parser geprüft. Der Dienstleister führt sie zu Beginn des Spikes in seiner DEV-Umgebung aus.

### Nicht übernommen

Das v1-Konzeptdokument (`00_Konzept-Nora.md`) und die Deployment-Anleitung sind durch `02_Architektur`, `04_Daten-und-Flows` und `09_Uebergabe` ersetzt.
