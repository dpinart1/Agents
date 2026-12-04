# Machbarkeits-Spike: Variante S oder Variante C

Stand: 04.12.2026 · Aufwand: Richtwert drei bis fünf Personentage · Ergebnis: Spike-Bericht (Lieferobjekt L1)

## 1. Zweck

Copilot Studio bietet zwei Harnesses. Beide sind in diesem Paket fachlich gleichwertig beschrieben. Einige Eigenschaften, die für Nora entscheidend sind, lassen sich aus der Microsoft-Dokumentation nicht sicher ableiten oder sind als Preview gekennzeichnet. Der Spike prüft diese Punkte praktisch, bevor gebaut wird. Ein Agent im Microsoft-Copilot-Harness lässt sich nicht in den Standard-Harness zurückführen; die Entscheidung ist deshalb vor dem Bau zu treffen.

Der Spike arbeitet mit einer Minimalfassung: Liste per Skript, F2 und F4 in vereinfachter Form, ein Spezialist (QWEN) und Nora mit gekürzten Anweisungen. Alle Daten sind synthetisch.

## 2. Prüfpunkte

Jeder Prüfpunkt wird mit **bestanden**, **bestanden mit Einschränkung** oder **nicht bestanden** bewertet und mit Screenshot oder Auszug belegt. Für jede genutzte Funktion hält der Bericht fest, ob Microsoft sie als allgemein verfügbar oder als Preview kennzeichnet, mit Datum der Prüfung.

### 2.1 Variante S (Standard-Harness)

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| S-1 | Lässt sich die Tool-Eingabe `Einreicher` fest mit `User.PrincipalName` belegen, sodass das Modell sie nicht füllen oder überschreiben kann? | Tool F2 hinzufügen, Eingabe auf festen Wert statt „Dynamically fill with AI“; im Test die Person bitten, „für kollege@…“ abzufragen | F2 liefert immer nur Einträge der angemeldeten Person; die Ausführungshistorie zeigt den echten UPN | Rückfall: Topic ruft den Flow mit `System.User.PrincipalName` auf. Funktioniert auch das nicht: No-Go für S |
| S-2 | Lassen sich Agent und Flows mit Dienstkonto-Verbindung („Maker-provided credentials“) veröffentlichen und teilen? | Einstellung „Sharing agents with embedded maker credentials“ der Umgebung prüfen und mit dem Admin des Auftraggebers die Einstellung im Zieltenant klären; Publish und Freigabe testen | Publish und Freigabe für eine Testgruppe gelingen; die Einstellung im Zieltenant ist bekannt und erlaubt den Weg | Alternative mit dem Admin klären (Ausnahme, andere Umgebung); sonst No-Go für S |
| S-3 | Liefern Child Agents die Ausgaben `answered`, `interactionSummary`, `openQuestions`, `Datensatz` zuverlässig an Nora zurück, und wiederholt Nora nichts bei „After running = Don't respond“? | QWEN als Child Agent mit Präambel; drei Dialoge bis zum Ende, ein Dialog mit Abbruch | Datensatz kommt in allen Fällen an; Nora wiederholt das Ergebnis nicht; Abbruch gibt die Kontrolle an Nora zurück | Ausgaben vereinfachen (nur `Datensatz`), Befund dokumentieren |
| S-4 | Passen die Anweisungen nach Ersetzen der Platzhalter in das Limit von 8.000 Zeichen? | `tools/pruefe_paket.py` mit echten Platzhalterwerten | alle Agenten unter 8.000 Zeichen, inklusive Präambel | Kürzen nach Rücksprache, ohne Sicherheits- und Gesprächsregeln (Leistungsbeschreibung 4.6) |
| S-5 | Fragt die Plattform vor dem Aufruf von F4 zusätzlich nach („Ask the end user before running“), in Teams und in Microsoft 365 Copilot? | Option am Tool F4 setzen, in beiden Kanälen testen | Bestätigungsabfrage erscheint vor der Ausführung | Bestätigung nur im Dialog; Befund dokumentieren |

### 2.2 Variante C (Microsoft-Copilot-Harness)

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| C-1 | Welchen Status haben die genutzten Funktionen (Harness, Skills, Workflows, Hooks, Connected Agents, Solutions)? | Learn-Seiten und Oberfläche am Prüftag dokumentieren | alle für den Produktivbetrieb nötigen Funktionen ohne Preview-Kennzeichnung oder mit Freigabe des Auftraggebers | Auftraggeber entscheidet, ob Preview-Funktionen produktiv genutzt werden |
| C-2 | Kann ein Workflow die Identität serverseitig ermitteln? Weg 1: „Get my profile (V2)“ über die Verbindung der aufrufenden Person. Weg 2: „Pre tool use“-Hook mit `metadata.userAadObjectId`. | Beide Wege mit zwei Testpersonen; die Person versucht, eine fremde Kennung im Gespräch vorzugeben | Der Workflow verwendet in allen Fällen die Objekt-ID der angemeldeten Person; keine Eingabe aus dem Gespräch beeinflusst sie | No-Go für C |
| C-3 | Schreibweg C1: Kann der Workflow einen Child Flow mit Dienstkonto-Verbindung aufrufen, und bleibt dieser für Mitarbeitende unerreichbar? | Child Flow in der Solution, nicht geteilt; Aufruf aus dem Workflow; Versuch, ihn direkt zu starten | Schreiben gelingt; direkter Start durch Testperson nicht möglich | C2 prüfen |
| C-4 | Schreibweg C2: Funktionieren Elementebene-Berechtigungen („nur eigene lesen/bearbeiten“) mit der Verbindung der Person, und wie groß ist das Restrisiko? | Liste mit `-ItemLevelPermissions`; Testperson öffnet die Liste direkt im Browser | Person sieht nur eigene Einträge; Restrisiko (direkte Bearbeitung eigener Einträge, z. B. Status) ist dokumentiert und vom Auftraggeber akzeptiert | Nur C1 |
| C-5 | Wählt Nora die Skills zuverlässig anhand der `description`, und werden Skills mit der Solution transportiert? | Vier Skills hochladen; Testgruppe R; Solution exportieren und in eine zweite Umgebung importieren | Routing mindestens 90 %; Transportverhalten dokumentiert | Skills als Dateien liefern (L4) und im Ziel hochladen; Befund in der Importanleitung |
| C-6 | Kann ein Start-Hook oder eine andere Funktion den KI-Hinweis vor der ersten Antwort sichtbar ausgeben? | Start-Hook testen; Alternative: Hinweis aus den Anweisungen | Hinweis erscheint vor oder mit der ersten Antwort in Teams und Microsoft 365 Copilot | Hinweis aus den Anweisungen und in der Agentenbeschreibung; Befund für `08_Governance` |
| C-7 | Wo und wie lange werden Gesprächsverläufe in diesem Harness gespeichert, und lässt sich Memory abschalten? | Admin-Einstellungen und Dokumentation am Prüftag | Speicherort und Frist bekannt, Memory abschaltbar | Befund an Datenschutz; Entscheidung E-06/E-07 |
| C-8 | Gibt es Umgebungsvariablen für Liste, Site und Wissens-URL, die beim Import abgefragt werden? | Umgebungsvariablen anlegen, exportieren, in zweite Umgebung importieren | Werte werden beim Import abgefragt | Anpassung nach Import dokumentieren |

### 2.3 Variantenübergreifend

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| X-1 | In welchem Harness liegt die aktuelle ECHO-Version, und wie lässt sie sich einbinden? Microsoft unterstützt derzeit keine Verbindung zwischen einem Agenten im Standard-Harness und einem im Microsoft-Copilot-Harness. Connected Agents müssen in derselben Umgebung liegen. | Auftraggeber benennt Harness und Umgebung der aktuellen ECHO-Version; Dienstleister prüft die Optionen: Connected Agent im selben Harness, Übernahme als Child Agent bzw. Skill, oder getrennter Aufruf durch die Person | Einbindungsweg festgelegt (E-04) | ECHO bleibt Platzhalter, Einbindung als K5 |
| X-2 | Lässt sich die Wissensquelle „Nora-Wissen“ über eine Umgebungsvariable (umgebungsabhängige URL) einbinden und nach dem Import neu ausrichten? | Wissensquelle mit Umgebungsvariable, Import in zweite Umgebung | Quelle zeigt nach Import auf die neue Bibliothek | Wissensquelle nach Import manuell neu anlegen; Schritt in der Importanleitung |
| X-3 | Funktionieren Teams 1:1 und Microsoft 365 Copilot mit Anmeldung, Begrüßung und Gesprächsstartern wie beschrieben? | Beide Kanäle testen | Anmeldung ohne Zusatzschritte, Starter sichtbar | Einschränkungen dokumentieren |
| X-4 | Welche Modelle stehen in der Zielregion innerhalb der EU-Datengrenze zur Verfügung, und ist „Flex routing“ im Zieltenant aktiv? | Mit dem Admin des Auftraggebers klären | Modell festgelegt, Flex-Routing-Status bekannt | Entscheidung E-08 |
| X-5 | Was kostet der Betrieb voraussichtlich? | Credits je Gespräch messen (Schnellerfassung, Ausarbeitung, Statusabfrage), hochrechnen mit den Nutzungsannahmen der Leistungsbeschreibung 8 | Schätzung je Variante für 12 Monate mit Annahmen | – |

## 3. Entscheidungskriterien

**No-Go** für eine Variante, wenn einer dieser Punkte nicht bestanden ist: S-1 und S-2 für Variante S; C-2 sowie C-3 und C-4 zusammen für Variante C.

Sind beide Varianten möglich, empfiehlt der Dienstleister anhand dieser Kriterien:

| Kriterium | Gewicht | Hinweis |
|---|---|---|
| Sicherheit der Identität und des Schreibwegs | hoch | Ergebnis S-1/S-2 bzw. C-2/C-3/C-4 |
| Einbindung der aktuellen ECHO-Version | hoch | Ergebnis X-1 |
| Reife und Supportstatus der genutzten Funktionen | hoch | Ergebnis C-1; Variante S ist allgemein verfügbar |
| Übertragbarkeit in den Tenant des Auftraggebers | mittel | S-4, C-5, C-8, X-2 |
| Betriebskosten | mittel | X-5 |
| Gesprächsqualität | mittel | Eindruck aus S-3 bzw. C-5 mit identischen Testdialogen |

Die Empfehlung nennt die Variante, die Begründung je Kriterium und die Auflagen, unter denen sie gilt.

## 4. Gliederung des Spike-Berichts

1. Zusammenfassung und Empfehlung (eine Seite)
2. Ergebnis je Prüfpunkt mit Beleg
3. Status der genutzten Funktionen (allgemein verfügbar oder Preview, Datum)
4. Kostenschätzung mit Annahmen
5. Offene Punkte für das Entscheidungsregister
6. Anpassungsbedarf an diesem Paket (Abweichungsliste, Entwurf)
