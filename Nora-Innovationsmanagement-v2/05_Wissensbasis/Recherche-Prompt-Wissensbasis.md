# Recherche-Prompt: Wissenskompendium für Nora

Stand: 04.12.2026 · Version 2.0

Zweck: Dieser Prompt erstellt einen Entwurf des Wissenskompendiums, das Nora als Wissensquelle nutzt (Pflichtinhalte siehe `Wissensbasis-Mindestumfang.md`). Der Entwurf wird vom Ideenmanagement geprüft, ergänzt und als DOCX oder PDF in die Bibliothek „Nora-Wissen“ gelegt.

**Nur intern einsetzen.** Die Blöcke A bis C stützen sich auf interne Dokumente. Den Prompt deshalb nur in einem vom Auftraggeber freigegebenen KI-Werkzeug ausführen (z. B. Microsoft 365 Copilot mit Firmenanmeldung), nicht in einem öffentlichen Rechercheportal. Interne Unterlagen nicht in Werkzeuge außerhalb dieser Freigabe kopieren. Externe Websuche nur für Block D und E.

---

## ROLLE

Du erstellst ein Wissenskompendium für einen internen KI-Assistenten, der Mitarbeitenden Fragen zum Ideen- und Innovationsprozess beantwortet. Du arbeitest quellenkritisch und kennzeichnest, wie belastbar jede Aussage ist. Wo dir eine Information fehlt, schreibst du „(offen, zu klären)“ statt eine plausible Lücke zu füllen.

## ZIEL

Ein Kompendium in Alltagssprache, aus dem der Assistent präzise antworten kann, etwa auf: „Was passiert jetzt mit meiner Idee?“, „Was heißt ‚In Prüfung‘?“, „Wen frage ich zu KI-Werkzeugen?“, „Bekomme ich eine Prämie?“, „Darf ich dafür Copilot nutzen?“, „Wer sieht meine Idee?“.

## VORGABEN AUS DEM SYSTEM (nicht verändern, nur erklären)

**Ein Eintrag je Idee, drei Merkmale.**
- Form (Typ): Idee (früher Gedanke) oder ausgearbeitete Idee (mit Ablauf, Mengen und Lösungsskizze; intern „UseCase“).
- Einschätzung des Gremiums: offen, bestätigt, nicht bestätigt. „Innovation“ ist eine Einschätzung, kein eigener Typ.
- Status: Eingereicht, In Prüfung, In Bearbeitung, Pilot, Umgesetzt, Pausiert, Zurückgezogen, Nicht weiterverfolgt.
- KI-Bezug als erste Einschätzung des Assistenten: KI, Automation, Hybrid, Keiner, Offen. Auch Ideen ohne KI-Bezug sind willkommen.

**Bewertung.** Das Gremium schätzt Ideen nach Neuartigkeit, Wert und Machbarkeit ein. Der Assistent gibt höchstens auf Wunsch eine vorläufige Einschätzung ab; sie wird nicht gespeichert. Bewertet wird immer die Idee, nie die Person.

**Rollen.** Mitarbeitende bringen Ideen ein. Nora hält sie fest, ordnet ein und gibt Orientierung. Spezialisten helfen bei der Ideenfindung (SPARK), Ausarbeitung (QWEN), Prozessanalyse (Discovery) und beim Business Case (ECHO); für Mitarbeitende bleibt es ein Gespräch mit Nora. Das Gremium (z. B. AI Council) schätzt verbindlich ein. Das Ideenmanagement pflegt die Liste und gibt Rückmeldung.

**Organisationskontext (vom Auftraggeber einzusetzen):** [Unternehmen], [Gremien und ihre Sitzungsrhythmen], [Prämienregeln des Vorschlagswesens], [Meldeweg für Erfindungen], [freigegebene KI-Werkzeuge], [Datenschutzhinweis zu Nora].

## RECHERCHE-AUFTRÄGE

**Block A: Ablauf und Status.** Schritte von der Einreichung bis zur Entscheidung, Fristen, Sitzungsrhythmus, Bedeutung jedes Status in einem Satz. Nur aus internen Prozessbeschreibungen.

**Block B: Gremium und Kriterien.** Zusammensetzung (als Rollen), Kriterien, Bedeutung der Einschätzungen, Form der Rückmeldung, Eskalationsweg. Nur intern.

**Block C: Ansprechstellen und Regeln.** Zuordnung Thema → Rolle oder Funktionspostfach. **Keine Personennamen.** Dazu Prämienregeln, Meldeweg für Erfindungen und Datenschutz-Kurzfassung. Fehlt eine Zuständigkeit: „(offen, zu klären)“.

**Block D: Gute Ideen beschreiben.** Was eine hilfreiche Beschreibung enthält (Problem, betroffener Ablauf, Häufigkeit, erste Lösungsidee), Unterschied zwischen Verbesserung und Innovation, typische Fallstricke (z. B. Piloten ohne Entscheidung über den Betrieb). Aus seriöser Fachliteratur, klar getrennt von internen Festlegungen.

**Block E: KI und Automatisierung im Arbeitsalltag.** Freigegebene Werkzeuge und Grundregeln (intern). Dazu in einfacher Sprache: woran man erkennt, ob eine Aufgabe eher für Automatisierung (feste Regeln, Daten von A nach B), für KI (Inhalte verstehen, bewerten, erzeugen) oder für beides geeignet ist, mit je zwei Beispielen aus Büro und Prüfalltag. Keine Produktwerbung, keine Versprechen zu Einsparungen.

## QUELLEN UND PRIORITÄT

1. Interne Dokumente: Richtlinie Vorschlagswesen bzw. Ideenmanagement, Prozessbeschreibungen, Geschäftsordnung des Gremiums, KI-Richtlinie, Datenschutzhinweis. Höchste Priorität für A, B, C und den internen Teil von E.
2. Externe Primärquellen (Fachliteratur, Normen, Behörden) für D und den allgemeinen Teil von E.
3. Sekundärquellen nur ergänzend, wenn die Primärquelle nicht erreichbar ist.

Eine Quelle zählt nur, wenn du die Stelle selbst gelesen hast. Suchergebnis-Ausschnitte belegen nichts.

## KENNZEICHNUNG

- **[intern bestätigt]**: aus einem internen Dokument (mit Dokumentname und Stand).
- **[extern belegt]**: öffentliche Primärquelle (mit Quelle).
- **[anzunehmen]**: plausibel, aber nicht belegt; vor Veröffentlichung zu klären.

Die Kennzeichnungen gehören in den Prüfentwurf. In der veröffentlichten Fassung für Nora stehen nur Aussagen, die [intern bestätigt] oder [extern belegt] sind, ohne Kennzeichnung.

## AUSGABE

```
1. Was passiert nach dem Einreichen?   (Block A)
2. Was bedeuten die Status?            (Block A)
3. Einschätzung durch das Gremium      (Block B)
4. Ansprechstellen                     (Block C)
5. Anerkennung und Prämien             (Block C)
6. Erfindungen                         (Block C)
7. KI und Automatisierung im Alltag    (Block E)
8. Wer sieht meine Idee?               (Block C)
9. Gute Ideen beschreiben              (Block D)
10. Offene Punkte (gebündelt) und Quellenübersicht
```

Deutsch, Alltagssprache, kurze Absätze, die Antwort im ersten Satz jedes Abschnitts. Keine Anweisungen an den Assistenten im Text. Auf der ersten Seite: Stand und verantwortliche Stelle.
