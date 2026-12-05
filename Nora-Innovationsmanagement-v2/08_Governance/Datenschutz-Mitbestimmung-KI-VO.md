# Datenschutz, Mitbestimmung und KI-Verordnung: Vorlagen und Admin-Checkliste

Stand: 05.12.2026

**Keine Rechtsberatung.** Dieses Dokument bündelt die technischen Fakten zu Nora und Vorlagen, die Datenschutz, Betriebsrat und Rechtsabteilung des Auftraggebers prüfen und anpassen. Die Rechtsangaben beruhen auf einer Recherche vom 04.12.2026. Volltexte von Gesetzen und Urteilen konnten dabei nicht abgerufen werden; Stellen mit **[vor Zitat prüfen]** vor einer Verwendung im Wortlaut nachlesen.

## 1. Rollen

| Rolle | Wer | Anmerkung |
|---|---|---|
| Verantwortlicher (DSGVO) | Auftraggeber | legt Zweck, Rechtsgrundlage und Fristen fest |
| Auftragsverarbeiter | Microsoft (Copilot Studio, Power Platform, SharePoint, Teams) | über die bestehenden Microsoft-Verträge des Auftraggebers |
| Dienstleister | baut mit synthetischen Daten im eigenen Tenant | verarbeitet keine personenbezogenen Daten des Auftraggebers; sonst vorher Vertrag nach Art. 28 DSGVO |
| Anbieter im Sinne der KI-Verordnung | voraussichtlich der Auftraggeber: Anbieter ist auch, wer ein KI-System entwickeln lässt und unter eigenem Namen in Betrieb nimmt (Art. 3 Nr. 3) **[vor Zitat prüfen]** | Pflichten nach Art. 50 Abs. 1 liegen damit beim Auftraggeber |

## 2. Welche Daten Nora verarbeitet

| Kategorie | Beispiele | Ort |
|---|---|---|
| Identität | Entra-Objekt-ID, UPN, Anzeigename | Liste (`EinreicherId`, `Einreicher`, `EinreicherName`) |
| Ideeninhalt | Titel, Beschreibung, Ausarbeitung, Business Case | Liste |
| Bewertung der Idee | Einstufung, Bewertung 1 bis 5, Rückmeldung | Liste |
| Gesprächsinhalt | alles, was im Chat geschrieben wird, auch Uploads | Transkripte, Sitzungsspeicher (siehe Architektur-Erläuterung 4) |
| Daten Dritter | Namen von Kolleginnen, Kunden, falls die Person sie nennt | Nora schlägt vor dem Speichern eine neutrale Fassung vor; im Gespräch kann der Inhalt trotzdem anfallen |

Nicht verarbeitet bzw. nicht gespeichert: Stimmungs- oder Engagementwerte, vorläufige KI-Punktwerte, Auswertungen je Person, biometrische Daten.

## 3. Vorlage: Datenschutzhinweis nach Art. 13 DSGVO

**Kurzfassung (Datenhinweis in Nora, Abschnitt „Einstieg“ der Anweisungen, und in der Präambel der Child Agents, `03_Agenten/Einrichtung-Agent-Tools-Spezialisten.md` 2.3, jeweils wortgleich):** „Kurz zur Einordnung: Gespeichert werden deine Idee mit meiner ersten Einschätzung und einer etwaigen Ausarbeitung, dein Name und deine Anmeldekennung. Das Gespräch selbst wird {{TRANSKRIPT_FRIST}} protokolliert. Sehen können die Idee {{SICHTKREIS}}. Eingeschätzt wird die Idee, nicht du. Mehr: {{DATENSCHUTZ_LINK}}“

Nora gibt den Hinweis einmal im Gespräch, direkt vor ihrer ersten Speicher- oder Vertiefungsfrage, also vor jeder Zustimmung (Testfall G-11). Hat Nora ihn noch nicht gegeben, etwa weil die Person gleich eine Vertiefung verlangt, gibt ihn der Spezialist im selben Wortlaut vor seiner Speicherfrage: in Variante S als Child Agent über die Präambel (`03_Agenten/Einrichtung-Agent-Tools-Spezialisten.md` 2.3), als Connected Agent (S oder C) nach `03_Agenten/Schnittstellenvertrag.md` Abschnitt 6. Ändert sich die Kurzfassung, wird sie hier, in `tools/erzeuge_nora_anweisungen.py` und in der Präambel geändert, beide Anweisungsvarianten werden neu erzeugt, und `tools/pruefe_paket.py` vergleicht die Fassungen.

**Langfassung (Seite hinter `{{DATENSCHUTZ_LINK}}`), Gliederung:**

1. Verantwortlicher und Kontakt des Datenschutzbeauftragten: [einsetzen]
2. Was Nora ist: ein KI-Assistent für Ideen und Verbesserungen. Antworten werden von einem Sprachmodell erzeugt und können Fehler enthalten.
3. Zweck: Erfassung, Bearbeitung und Bewertung von Ideen im Ideen- und Innovationsmanagement; Rückmeldung an die einreichende Person.
4. Rechtsgrundlage: [nach E-15, z. B. Art. 6 Abs. 1 lit. f DSGVO mit dem berechtigten Interesse an einem funktionierenden Ideenmanagement, oder Betriebsvereinbarung]
5. Daten: Kennung (Entra-Objekt-ID, Benutzername, Anzeigename), Inhalte der Idee mit der ersten KI-Einschätzung von Nora und einer etwaigen Ausarbeitung oder Business-Case-Zusammenfassung, Gesprächsinhalte (Protokollierung {{TRANSKRIPT_FRIST}}).
6. Empfänger: {{SICHTKREIS}}; Microsoft als Auftragsverarbeiter. Keine Auswertungen einzelner Personen für Führungskräfte.
7. Verarbeitung außerhalb der EU: [nach Admin-Checkliste, Abschnitt 9: EU-Datengrenze, Ausnahmen wie Websuche oder Flex Routing benennen oder ausschließen]
8. Speicherdauer: [nach Löschkonzept, Abschnitt 8]. Gelöschte Einträge liegen bis zu 93 Tage im Papierkorb der SharePoint-Site. Danach werden sie gelöscht; in Sicherungskopien von Microsoft bleiben sie höchstens weitere 14 Tage erhalten und sind danach nicht mehr wiederherstellbar.
9. Rechte: Auskunft, Berichtigung, Löschung, Einschränkung, Widerspruch (Art. 21), Beschwerde bei der Aufsichtsbehörde. Eigene Einträge lassen sich über Nora einsehen, ergänzen, pausieren und zurückziehen. Löschen über Nora geht, solange die Idee nicht bewertet ist und nicht in Bearbeitung oder im Pilot war; danach und für alles Weitere über [Kontakt].
10. Freiwilligkeit: Die Nutzung von Nora ist freiwillig. Ideen können auch über [anderer Weg] eingereicht werden.
11. Keine automatisierte Entscheidung: Über Ideen entscheidet das Gremium. Die Einschätzungen von Nora sind als KI-Einschätzung gekennzeichnet und nicht verbindlich (Art. 22 DSGVO).
12. Erfindungen: Die Erfassung ersetzt nicht die Meldung einer Diensterfindung an [Stelle].

Art. 14 DSGVO kann greifen, wenn Daten Dritter in Freitexten gespeichert werden **[vor Zitat prüfen]**. Die Neutralisierungsregel in Nora soll das vermeiden; Datenschutz entscheidet, ob ein zusätzlicher Hinweis nötig ist.

## 4. Vorlage: Eintrag im Verzeichnis der Verarbeitungstätigkeiten (Art. 30)

| Feld | Eintrag |
|---|---|
| Bezeichnung | Ideen- und Innovationsmanagement mit dem KI-Assistenten Nora |
| Verantwortliche Stelle | [Ideenmanagement] |
| Zweck | siehe 3, Punkt 3 |
| Rechtsgrundlage | [E-15] |
| Betroffene | Beschäftigte, die Nora nutzen; ggf. in Freitexten genannte Dritte |
| Datenkategorien | siehe Abschnitt 2 |
| Empfänger | {{SICHTKREIS}}; IT-Betrieb; Microsoft als Auftragsverarbeiter |
| Drittlandtransfer | [nach Abschnitt 9] |
| Löschfristen | [nach Abschnitt 8] |
| Technische und organisatorische Maßnahmen | Anmeldung über Entra ID; Zugriff nur über Flows mit Eigentümerprüfung; keine direkten Listenrechte für Mitarbeitende (S, C1); bei C2 Elementebene-Berechtigungen ohne Löschrecht und Wächter-Flow F7; Gremium ohne Löschrecht; Dienstkonto mit Rechten nur auf die Liste; Versionsverlauf; Secure inputs/outputs; Gremiumsansichten ohne Einreicher-Spalten; nach E-19 Liste aus Suche und Microsoft-365-Copilot-Grounding genommen; Berechtigungen nach `04_Daten-und-Flows/Datenmodell.md`, Abschnitt 5; Admin-Checkliste Abschnitt 9 |

## 5. Schwellwertprüfung Datenschutz-Folgenabschätzung

Die Muss-Liste der Datenschutzkonferenz für den nicht-öffentlichen Bereich (Version 1.1) nennt unter Nr. 11 den Einsatz von KI zur Verarbeitung personenbezogener Daten, um die Interaktion mit Betroffenen zu steuern oder persönliche Aspekte zu bewerten **[vor Zitat prüfen]**. Nora steuert die Interaktion mit Beschäftigten über ein Sprachmodell. Empfehlung: DSFA durchführen. Sie kann schlank ausfallen, weil keine Personen bewertet werden und die Speicherung begrenzt ist. Inhalte für die DSFA liefern dieses Dokument, `02_Architektur/Architektur-Erlaeuterung.md` und die Flow-Spezifikation.

## 6. Rechtsgrundlage (Entscheidung E-15)

| Option | Hinweis |
|---|---|
| Art. 6 Abs. 1 lit. f DSGVO | berechtigtes Interesse am Ideenmanagement; Interessenabwägung dokumentieren |
| Art. 6 Abs. 1 lit. b DSGVO | denkbar, wenn Prämienregeln einen vertragsähnlichen Bezug herstellen |
| Betriebsvereinbarung nach Art. 88 DSGVO | muss trotzdem Art. 5, Art. 6 Abs. 1 und ggf. Art. 9 DSGVO einhalten (EuGH C-65/23) **[vor Zitat prüfen]**; zu § 26 Abs. 1 BDSG siehe EuGH C-34/21 **[vor Zitat prüfen]** |
| Einwilligung | zweite Wahl im Beschäftigungsverhältnis, Freiwilligkeit nach § 26 Abs. 2 BDSG zu beurteilen **[vor Zitat prüfen]** |

Ein Beschäftigtendatengesetz ist am 04.12.2026 nicht in Kraft. Vor Go-live erneut prüfen.

## 7. Mitbestimmung

### 7.1 Einschlägige Regelungen [vor Zitat prüfen]

| Regelung | Bezug zu Nora |
|---|---|
| § 87 Abs. 1 Nr. 12 BetrVG | Grundsätze über das betriebliche Vorschlagswesen. Nora ist ein Kanal dafür; eine bestehende Betriebsvereinbarung zum Vorschlagswesen ist ggf. anzupassen |
| § 87 Abs. 1 Nr. 6 BetrVG | technische Einrichtung, die objektiv geeignet ist, Verhalten oder Leistung zu überwachen. Nach Rechtsprechung des BAG genügt die objektive Eignung, eine Absicht ist nicht nötig. Nora speichert personenbezogene Einreichungen und Gesprächsverläufe, das Mitbestimmungsrecht ist deshalb anzunehmen |
| § 90 Abs. 1 Nr. 3 BetrVG | rechtzeitige Unterrichtung über die Planung von Arbeitsverfahren einschließlich des Einsatzes von KI |
| § 80 Abs. 3 BetrVG | Hinzuziehung eines Sachverständigen bei der Beurteilung von KI |
| Zuständigkeit | bei zentral administrierten Microsoft-365-Anwendungen nach BAG (1 ABR 20/21) in der Regel der Gesamtbetriebsrat; bei konzernweiten Systemen ggf. der Konzernbetriebsrat |

### 7.2 Eckpunkte für eine Betriebsvereinbarung oder Regelungsabrede

1. **Zweck:** ausschließlich Ideen- und Innovationsmanagement.
2. **Keine Leistungs- und Verhaltenskontrolle:** keine Auswertung von Einreichungen, Gesprächen oder Bewertungen je Person; keine Ranglisten, Zähler, Durchschnittswerte je Person; keine Nutzung für Beurteilung, Zielvereinbarung oder Bonus.
3. **Auswertungen** nur aggregiert ohne Personenbezug (z. B. Anzahl Ideen je Monat, Anteil mit KI-Bezug, Durchlaufzeit).
4. **Rollen und Zugriff** nach Datenmodell 5; Führungskräfte ohne Standardzugriff.
5. **Gesprächsinhalte:** Speicherdauer der Transkripte, Personenkreis mit Einsicht (Rolle „Bot Transcript Viewer“), Zweck nur Fehleranalyse.
6. **Löschfristen** nach Abschnitt 8.
7. **Freiwilligkeit** und alternativer Einreichweg.
8. **Änderungen** an Anweisungen, Bewertungslogik und Datenfeldern nur nach Information des Betriebsrats; wesentliche Änderungen nach Zustimmung.
9. **Transparenz:** KI-Hinweis, Datenschutzhinweis, Schulungsangebot.
10. **Memory** (Variante C) und Websuche nur nach Zustimmung.

## 8. Löschkonzept (Muster, Werte nach E-05)

| Datenart | Frist | Umsetzung |
|---|---|---|
| Eintrag „Zurückgezogen“ | [X Monate] nach letzter Änderung löschen | F6 (Kann) oder manuell durch Ideenmanagement |
| Eintrag „Nicht weiterverfolgt“ | nach [Y Monaten] Identitätsfelder leeren (`EinreicherId`, `Einreicher`, `EinreicherName`), Idee als Wissen behalten | F6 oder manuell; Versionsverlauf beachten (alte Versionen enthalten die Identität) |
| Eintrag „Umgesetzt“ | Urheberschaft halten, solange Prämien- oder Vergütungsansprüche bestehen können; danach wie oben | Abstimmung mit Rechtsabteilung |
| Eintrag „Eingereicht“, „Pausiert“ ohne Aktivität | Erinnerung an die Person nach [Z Monaten], Löschung nach [Z + n Monaten] | optional |
| Löschwunsch der Person | über Nora (F4), solange die Idee nicht bewertet ist und nicht in Bearbeitung oder im Pilot war; sonst über das Ideenmanagement | Datenmodell 3 |
| Gelöschte Einträge | bis zu 93 Tage im Papierkorb der Site (erste und zweite Stufe zusammen), danach gelöscht; Sicherungen von Microsoft höchstens weitere 14 Tage (Wiederherstellung dann nur für die ganze Websitesammlung über den Microsoft-Support) | Wiederherstellung aus dem Papierkorb nur durch Site-Besitzer bzw. Websitesammlungsadministratoren; bei einem Löschverlangen nach Art. 17 DSGVO auf Wunsch zusätzlich aus dem Papierkorb entfernen (E-05); auch danach bestehen Sicherungen noch bis zu 14 Tage |
| Ausgeschiedene Personen | `EinreicherId` nicht mehr auflösbar: F5 sendet nicht; Identitätsfelder nach [Frist] leeren | F6 oder manuell |
| Transkripte in Dataverse (Variante S) | Standard 30 Tage, Frist änderbar, oder Speichern aus (E-06); Wert in `{{TRANSKRIPT_FRIST}}` übernehmen | Admin |
| Gesprächsverlauf im Microsoft-Copilot-Harness (Variante C) | nach Befund aus Spike C-7 | Admin; `{{TRANSKRIPT_FRIST}}` danach anpassen |
| Sitzungsdaten Copilot Studio | bis zu 28 Tage, laut Microsoft nicht änderbar | im Datenschutzhinweis nennen |
| Memory (C) | aus; falls an: Löschung nach 28 Tagen Inaktivität | E-07 |
| Nachrichten aus F5, F7 und der Sichtungsregel | nach Aufbewahrungsrichtlinie für Teams bzw. E-Mail | bestehende Richtlinie |

Hinweis: Ob SharePoint- oder Purview-Aufbewahrungsbezeichnungen das Leeren einzelner Felder abbilden, ist nicht geprüft. F6 ist deshalb als geplanter Flow vorgesehen.

## 9. Admin-Checkliste Plattform

| Nr. | Einstellung | Vorgabe | erledigt |
|---|---|---|---|
| P-01 | Umgebung | Produktionsumgebung mit Dataverse, nicht Default, als Managed Environment | |
| P-02 | Region und Modell | Umgebung in der EU-Region; Modell innerhalb der EU-Datengrenze. Modelle anderer Anbieter, die außerhalb der EU-Datengrenze verarbeitet werden, nur nach Freigabe durch Datenschutz | |
| P-03 | Flex Routing | Status prüfen: Bei aktivem Flex Routing kann Inferenz bei Lastspitzen außerhalb der EU-Datengrenze laufen. Vorgabe nach E-08 | |
| P-04 | Websuche (Bing) | aus, solange nicht freigegeben; Bing-Suche wird laut Microsoft in den USA verarbeitet | |
| P-05 | Allgemeines Modellwissen | nach E-08 (Vorschlag: aus) | |
| P-06 | Transkripte | Speichern in Dataverse und Frist nach E-06; Rolle „Bot Transcript Viewer“ eng vergeben | |
| P-07 | Memory (C) | aus (E-07) | |
| P-08 | DLP-Richtlinie | SharePoint, Office 365 Users, Microsoft Teams und die Copilot-Studio-Connectoren in derselben Datengruppe (Business) | |
| P-09 | Maker-Credentials | „Sharing agents with embedded maker credentials“ und „Control maker credential options“ geprüft (Spike S-2); liegt die Umgebung in einer Umgebungsgruppe, gilt deren Einstellung. Für Variante S müssen beide Maker-Credentials erlauben; ebenso für C1 (Child Flows `NoraC1_F1` bis `NoraC1_F4`) und in C2 für `NoraC2_Loeschen`, soweit Spike C-3 zeigt, dass die Einstellungen diese Flows betreffen | |
| P-10 | Restricted SharePoint Search | beeinträchtigt die Wissensquelle nicht bzw. Site ist zugelassen | |
| P-11 | Application Insights | falls genutzt: keine Gesprächsinhalte protokollieren, Zugriff eng | |
| P-12 | Dienstkonto | lizenziert, Rechte nur auf die Liste, kein Postfach, Conditional Access nach IT-Vorgabe, Verantwortliche Person benannt | |
| P-13 | Freigabe des Agenten | nur Pilotgruppe bzw. Zielgruppe (E-16), keine Freigabe für „Jeder“ vor Go-live; Mitarbeitende nur als Nutzende, nicht als Miteigentümer | |
| P-14 | Bearbeitungsrechte TEST und PROD | Umgebung mit Sicherheitsgruppe; Rollen Environment Maker und System Customizer sowie Miteigentum an Agent, Flows und Connection References nur für den Betrieb; halbjährlich prüfen. Schützt in Variante S den Parameter `Einreicher` (Flow-Spezifikation 2.3, Testfall SI-19) | |
| P-15 | „Block unmanaged customizations“ | in Umgebungen, in denen Nora veröffentlicht wird, aus: Bei aktiver Einstellung lässt sich laut Microsoft kein Copilot-Studio-Agent veröffentlichen. Schutz vor Änderungen über managed Solution, P-14 und die Betriebsregel „Änderungen nur in DEV“ (`09_Uebergabe/Betrieb-und-Pflege.md`) | |
| P-16 | Suchindex der Liste | nach E-19: Liste mit `-NoCrawl` aus Suche und Microsoft-365-Copilot-Grounding genommen oder Entscheidung dagegen dokumentiert (Testfall SI-20) | |

## 10. KI-Verordnung

### 10.1 Transparenz (Art. 50 Abs. 1) [vor Zitat prüfen]

KI-Systeme, die direkt mit Menschen interagieren, müssen so gestaltet sein, dass die Personen wissen, dass sie mit einer KI sprechen. Die Pflicht gilt seit 02.08.2026. Umsetzung in Nora:

| Stelle | Umsetzung |
|---|---|
| Name und Beschreibung | „KI-Assistent“ im ersten Satz |
| Begrüßung (Teams, Variante S) | „Hallo, ich bin Nora, ein KI-Assistent …“ mit Hinweis auf mögliche Fehler |
| Anweisungen | Begrüßung, wenn die Person ohne Anliegen beginnt; Kennzeichnung von Einschätzungen als „erste Einschätzung“ bzw. „KI-Einschätzung“ |
| Variante C | Ergebnis Spike C-6 (Start-Hook) |

### 10.2 KI-Kompetenz (Art. 4) [vor Zitat prüfen]

Art. 4 wurde durch die Verordnung (EU) 2026/1744 neu gefasst: Anbieter und Betreiber ergreifen Maßnahmen, die die KI-Kompetenz ihres Personals unterstützen. Vorschlag für Nora:

- Kurzanleitung für Mitarbeitende (was Nora kann, wo Grenzen liegen, warum Einschätzungen nicht verbindlich sind).
- Einweisung für Gremium und Ideenmanagement (Bewertungsskala, Umgang mit KI-Ersteinschätzungen, Rückmeldung).
- Einweisung für Betrieb (Transkripte, Änderungsprozess für Anweisungen).

### 10.3 Risikoeinstufung

Nora ist kein Hochrisiko-System im Sinne von Anhang III Nr. 4 lit. b, solange sie weder Entscheidungen über Arbeitsverhältnisse trifft noch Leistung oder Verhalten von Beschäftigten überwacht oder bewertet **[vor Zitat prüfen]**. Die Pflichten für Anhang-III-Systeme gelten nach der Verordnung (EU) 2026/1744 ab 02.12.2027. Die Einstufung bleibt nur gültig, wenn die Regeln aus 7.2 eingehalten werden. Wird Nora je für Beurteilung, Zielvereinbarung oder Bonus genutzt, ist die Einstufung neu vorzunehmen.

Empfehlung: Einstufung mit Begründung schriftlich festhalten (eine Seite), zusammen mit der DSFA.

### 10.4 Verbotene Praktiken

Emotionserkennung am Arbeitsplatz ist nach Art. 5 Abs. 1 lit. f verboten, soweit sie auf biometrischen Daten beruht **[vor Zitat prüfen]**. Nora verarbeitet keine biometrischen Daten und speichert keine Stimmungseinschätzungen. Der Gesprächsleitfaden passt den Ton an das an, was im laufenden Gespräch geschrieben wird; daraus entsteht keine gespeicherte Einschätzung.

## 11. Arbeitnehmererfindungen

Diensterfindungen sind nach § 5 ArbnErfG unverzüglich, gesondert und in Textform zu melden **[vor Zitat prüfen]**. Nora weist bei Ideen, die nach technischer Erfindung klingen, einmal darauf hin; die Erfassung ersetzt die Meldung nicht. Das Feld `Erfindungspruefung` setzt nur ein Mensch.

## 12. Zuordnung Anforderung → Umsetzung

| Anforderung | Umsetzung im Paket |
|---|---|
| Keine Personenbewertung | Datenmodell Grundsatz und 2.5; keine Personenfelder in „Zu bewerten“; Nora-Anweisungen „Du begleitest Ideen, nicht Personen“ |
| Mensch entscheidet | Einstufung und Status nur durch Gremium; F3 schreibt keine Gremiumsfelder |
| Transparenz | 10.1 |
| Datensparsamkeit | keine vorläufigen Punktwerte, Secure inputs/outputs, Neutralisierung von Namen Dritter |
| Betroffenenrechte | F2 (Auskunft eigener Einträge), F3 (Berichtigung, nach der Bewertung nur Ergänzung), F4 (Pausieren, Zurückziehen, Löschen nach Datenmodell 3), Kontakt für alles Weitere |
| Zugriffsbeschränkung | Flows mit Eigentümerprüfung, Objekt-ID, Berechtigungen nach Datenmodell 5, Admin-Checkliste P-12 bis P-16 |
