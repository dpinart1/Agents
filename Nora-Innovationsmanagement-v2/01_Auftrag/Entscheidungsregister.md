# Entscheidungsregister

Stand: 04.12.2026

Offene und getroffene Entscheidungen zu Nora. Die Spalte „bis“ nennt das Qualitätstor (Leistungsbeschreibung 5), vor dem entschieden sein muss. Der Dienstleister trägt Befunde aus dem Spike ein; entscheiden kann nur der Auftraggeber. Jede Abweichung vom Paket bekommt eine eigene Zeile.

Status: **offen**, **entschieden**, **vorbelegt** (Paket enthält einen Vorschlag, der gilt, wenn nichts anderes entschieden wird).

| Nr. | Frage | Optionen | Vorschlag im Paket | Entscheidet | bis | Status |
|---|---|---|---|---|---|---|
| E-01 | Harness-Variante | S (Standard-Harness) · C (Microsoft-Copilot-Harness) | beide gleichwertig; Empfehlung aus dem Spike | Produktverantwortung | QG1 | offen |
| E-02 | Publisher und Präfix der Solution | Publisher des Auftraggebers · des Dienstleisters | Publisher und Präfix des Auftraggebers, Solution-Name `NoraInnovation` | Power-Platform-Admin | vor Baubeginn | vorbelegt |
| E-03 | Schreibweg in Variante C und Plattform-Bestätigung für F4 | C1 Child Flow mit Dienstkonto · C2 Elementebene-Berechtigungen mit Wächter F7; fehlt im Harness eine Plattform-Bestätigung (Spike C-9): Restrisiko akzeptieren · `Loeschen` per Hook sperren und über das Ideenmanagement abwickeln | C1; C2 nur bei akzeptiertem Restrisiko (direkte Änderungen in der Liste, Anlegen an F1 vorbei, Abhängigkeit von F7; `02_Architektur/Architektur-Erlaeuterung.md` 3.1) | Produktverantwortung mit IT-Sicherheit | QG1 | offen |
| E-04 | Einbindung der aktuellen ECHO-Version | Connected Agent im selben Harness und in derselben Umgebung · Übernahme als Child Agent bzw. Skill · getrennter Aufruf durch die Person · Platzhalter bis K5 | abhängig vom Harness der aktuellen ECHO-Version (Spike X-1) | Produktverantwortung | QG1 | offen |
| E-05 | Speicher- und Löschfristen der Ideen; Umgang mit dem Papierkorb | je Status: zurückgezogen, nicht weiterverfolgt, umgesetzt; gelöschte Einträge bis zu 93 Tage im Papierkorb belassen · regelmäßig endgültig leeren | Werte des Auftraggebers; Papierkorb mit Standardfrist, im Löschkonzept genannt; Muster in `08_Governance` | Datenschutz mit Betriebsrat | QG5 | offen |
| E-06 | Gesprächstranskripte | in Dataverse speichern mit Frist · nicht speichern | speichern mit kurzer Frist für Fehleranalyse, Rolle „Bot Transcript Viewer“ eng vergeben | Datenschutz mit Admin | QG4 | offen |
| E-07 | Memory im Microsoft-Copilot-Harness | aus · an | aus | Datenschutz mit Betriebsrat | QG1 (nur Variante C) | vorbelegt |
| E-08 | Allgemeines Modellwissen, Websuche, Modell und Flex Routing | je an/aus; Modellwahl | allgemeines Wissen aus, Websuche aus, freigegebenes EU-Modell, Flex Routing nach Vorgabe der IT | Produktverantwortung mit Datenschutz | QG3 | vorbelegt |
| E-09 | Sichtkreis der gespeicherten Einträge | z. B. Ideenmanagement und Gremium | „das Ideenmanagement und das AI Council“ (fiktiv) | Produktverantwortung mit Datenschutz | QG3 | offen |
| E-10 | Sehen Einreichende die Bewertungszahlen des Gremiums? | ja · nein, nur Einstufung und Rückmeldung | nein (F2 gibt sie nicht aus) | Produktverantwortung mit Betriebsrat | QG3 | vorbelegt |
| E-11 | Kanal der Rückmeldung F5 | Teams (Flow bot) · E-Mail aus Funktionspostfach | Teams | Produktverantwortung | QG2 | vorbelegt |
| E-12 | Anrede | Du · Sie | Du | Produktverantwortung | QG2 | vorbelegt |
| E-13 | Name des Spezialisten QWEN | beibehalten · umbenennen (Verwechslung mit einer Modellfamilie gleichen Namens möglich) | beibehalten; für Nutzende unsichtbar, da Nora keine Spezialistennamen nennt | Produktverantwortung | QG2 | vorbelegt |
| E-14 | Miturheberschaft bei Gruppenideen | nicht erfassen · Freitext · eigenes Feld | nicht erfassen; Zuordnung über Workshop und Bereich, Klärung durch Ideenmanagement | Ideenmanagement mit Rechtsabteilung | QG5 | offen |
| E-15 | Rechtsgrundlage der Verarbeitung | Art. 6 Abs. 1 lit. f · lit. b · Betriebsvereinbarung nach Art. 88 DSGVO | Festlegung durch Datenschutz | Datenschutz | QG5 | offen |
| E-16 | Pilotgruppe und Ausrollen | Pilotbereich · alle | Pilot mit einem Bereich, dann schrittweise | Produktverantwortung | QG5 | offen |
| E-17 | Übernahme des Bestands aus einer v1-Liste | ja (K2) · nein | abhängig vom Bestand; vorher Bereinigung nach Löschkonzept; Scores und Punktwerte aus v1 werden nicht übernommen (Datenmodell 8) | Produktverantwortung mit Datenschutz | QG4 | offen |
| E-18 | Zugriff des Gremiums auf Einreicher-Spalten | sichtbar in „Alle Einträge“ · nur Ideenmanagement | Ansicht „Zu bewerten“ ohne Einreicher; Spalten bleiben für Berechtigte in „Alle Einträge“ sichtbar | Produktverantwortung mit Betriebsrat | QG3 | vorbelegt |
| E-19 | Liste aus Suche und Microsoft-365-Copilot-Grounding nehmen | Standard (Suche beachtet Berechtigungen) · Suchausschluss (Setup-Skript `-NoCrawl`) | Suchausschluss, wenn Konten mit Lesezugriff auf alle Einträge Auswertungen über Suche oder Copilot ausschließen sollen; sonst Standard | Produktverantwortung mit Datenschutz und Betriebsrat | QG3 | offen |
| E-20 | Ergänzen einer Idee nach der Bewertung | nur anhängen mit Markierung `GeaendertNachBewertung` · gesperrt · frei | nur anhängen; Titel, Beschreibung und Einordnung bleiben, Ideenmanagement sichtet über die Ansicht „Geändert nach Bewertung“ (Flow-Spezifikation 5) | Produktverantwortung mit Ideenmanagement | QG2 | vorbelegt |

## Protokoll der Entscheidungen

| Datum | Nr. | Entscheidung | Begründung | Entschieden von |
|---|---|---|---|---|
| | | | | |
