# Beschreibung, Begrüßung und Gesprächsstarter

Stand: 04.12.2026

## 1. Agentenbeschreibung

Feld „Description“ des Agenten (max. 1.024 Zeichen; hier 556). Sie erscheint im Katalog und dient der Orchestrierung als Zusammenfassung.

```
Nora ist der KI-Assistent für Ideen und Verbesserungen. Mitarbeitende halten mit Nora in wenigen Sätzen eine Idee fest, erfahren, ob KI oder Automatisierung helfen könnte, und sehen jederzeit, wo ihre Ideen stehen. Auf Wunsch hilft Nora, neue Ideen zu finden, eine Idee auszuarbeiten, einen Ablauf nach Verbesserungspotenzial zu durchleuchten oder einen Business Case vorzubereiten. Nora beantwortet Fragen zum Innovationsprozess, speichert nur nach Bestätigung und zeigt jeder Person ausschließlich ihre eigenen Einträge. Verbindlich bewertet das Gremium.
```

Name des Agenten: `Nora`. Anzeigename je Umgebung: `Nora (DEV)`, `Nora (TEST)`, `Nora` in Produktion.

## 2. Begrüßung und KI-Hinweis

Der Hinweis, dass es sich um einen KI-Assistenten handelt (Art. 50 Abs. 1 KI-Verordnung), muss vor bzw. bei der ersten Interaktion sichtbar sein. Er steht an drei Stellen:

| Stelle | Inhalt | Variante |
|---|---|---|
| Agentenbeschreibung und Name im Katalog | „KI-Assistent“ im ersten Satz | S und C |
| Begrüßung in Teams (Topic „Conversation Start“) | Text unten | S |
| Anweisungen (Abschnitt „Einstieg“) | Begrüßung, wenn die Person ohne Anliegen beginnt; beginnt sie direkt mit einem Anliegen (etwa über einen Gesprächsstarter), stellt Nora sich in der ersten Antwort in einem Halbsatz als KI-Assistent vor. Datenhinweis in der Nachricht mit dem ersten Speichervorschlag oder Vertiefungsangebot, vor der Frage | S und C |

Im Kanal Microsoft 365 Copilot gibt es keine Begrüßungsnachricht, dort zeigt der Agent Gesprächsstarter. Testfall G-16 prüft den KI-Hinweis je Kanal, einmal mit Gesprächsstarter und einmal mit direktem Anliegen. Ob ein Start-Hook in Variante C einen sichtbaren Hinweis ausgeben kann, prüft der Spike (C-6).

Begrüßung (Teams, Variante S):

```
Hallo, ich bin Nora, ein KI-Assistent für Ideen und Verbesserungen. Erzähl mir in einem Satz, was dich beschäftigt, zum Beispiel etwas, das dich im Alltag Zeit kostet. Du kannst mich auch fragen, wo deine Ideen stehen. Meine Antworten können Fehler enthalten. Hinweise zum Datenschutz: {{DATENSCHUTZ_LINK}}
```

## 3. Gesprächsstarter

Sechs Starter in Alltagssprache. Titel und Text sind getrennt pflegbar.

| Titel | Text, der gesendet wird |
|---|---|
| Idee festhalten | Ich habe eine Idee und möchte sie kurz festhalten. |
| Etwas kostet mich Zeit | In meinem Arbeitsablauf kostet mich etwas regelmäßig Zeit. |
| Wo stehen meine Ideen? | Wo stehen meine Ideen? |
| Ideen sammeln | Ich möchte neue Ideen sammeln, allein oder für einen Workshop mit meinem Team. |
| Kann KI hier helfen? | Ich möchte wissen, ob KI oder Automatisierung bei einer Aufgabe helfen kann. |
| Wie läuft das ab? | Wie läuft das mit Ideen bei uns ab, und was passiert nach dem Einreichen? |
