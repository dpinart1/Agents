# Machbarkeits-Spike: Variante S oder Variante C

Stand: 04.12.2026 · Aufwand: Richtwert drei bis fünf Personentage · Ergebnis: Spike-Bericht (Lieferobjekt L1)

## 1. Zweck

Copilot Studio bietet zwei Harnesses. Beide sind in diesem Paket fachlich gleichwertig beschrieben. Einige Eigenschaften, die für Nora entscheidend sind, lassen sich aus der Microsoft-Dokumentation nicht sicher ableiten oder sind als Preview gekennzeichnet. Der Spike prüft diese Punkte praktisch, bevor gebaut wird. Ein Agent im Microsoft-Copilot-Harness lässt sich nicht in den Standard-Harness zurückführen; die Entscheidung ist deshalb vor dem Bau zu treffen.

Der Spike arbeitet mit einer Minimalfassung: Liste per Skript, F2 und F4 in vereinfachter Form, ein Spezialist (QWEN) und Nora mit gekürzten Anweisungen. Alle Daten sind synthetisch. Zu Beginn führt der Dienstleister `Innovations-Pipeline-Setup.ps1` (einmal ohne und einmal mit `-ItemLevelPermissions`) und `Testdaten-einspielen.ps1` in seiner DEV-Umgebung aus. Die Skripte wurden für dieses Paket nicht ausgeführt; Fehler und nötige Korrekturen gehen in den Bericht und in die Abweichungsliste (L8).

## 2. Prüfpunkte

Jeder Prüfpunkt wird mit **bestanden**, **bestanden mit Einschränkung** oder **nicht bestanden** bewertet und mit Screenshot oder Auszug belegt. Für jede genutzte Funktion hält der Bericht fest, ob Microsoft sie als allgemein verfügbar oder als Preview kennzeichnet, mit Datum der Prüfung.

### 2.1 Variante S (Standard-Harness)

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| S-1 | Lässt sich die Tool-Eingabe `Einreicher` fest mit `User.PrincipalName` belegen, sodass das Modell sie nicht füllen oder überschreiben kann? | Tool F2 hinzufügen, Eingabe auf festen Wert statt „Dynamically fill with AI“; im Test die Person bitten, „für kollege@…“ abzufragen | F2 liefert immer nur Einträge der angemeldeten Person; die Ausführungshistorie zeigt den echten UPN | Rückfall: Topic ruft den Flow mit `System.User.PrincipalName` auf. Funktioniert auch das nicht: No-Go für S |
| S-2 | Lassen sich Agent und Flows mit Dienstkonto-Verbindung („Maker-provided credentials“) veröffentlichen und teilen? | Beide Umgebungseinstellungen prüfen und mit dem Admin des Auftraggebers für den Zieltenant klären: „Sharing agents with embedded maker credentials“ und „Control maker credential options“ (liegt die Umgebung in einer Umgebungsgruppe, gilt deren Einstellung); Publish und Freigabe testen | Publish und Freigabe für eine Testgruppe gelingen; beide Einstellungen im Zieltenant sind bekannt und erlauben Maker-Credentials | Alternative mit dem Admin klären (Ausnahme, andere Umgebung); sonst No-Go für S |
| S-3 | Liefern Child Agents die Ausgaben `answered`, `interactionSummary`, `openQuestions`, `Datensatz` zuverlässig an Nora zurück, und wiederholt Nora nichts bei „After running = Don't respond“? | QWEN als Child Agent mit Präambel; drei Dialoge bis zum Ende, ein Dialog mit Abbruch, ein Dialog „Ausarbeitung bzw. Business Case zu gespeicherter Nummer in einem neuen Gespräch“ | Datensatz kommt in allen Fällen an; die Speicherfrage kommt einmal vom Spezialisten, Nora speichert ohne erneute Frage und wiederholt das Ergebnis nicht; Abbruch gibt die Kontrolle an Nora zurück; im neuen Gespräch kennt der Spezialist den Eintragsinhalt aus dem Auftrag (dokumentieren, ob er Tool-Ergebnisse von Nora sieht) | Ausgaben vereinfachen (nur `Datensatz`), Befund dokumentieren |
| S-4 | Passen die Anweisungen nach Ersetzen der Platzhalter in das Limit von 8.000 Zeichen? | `tools/pruefe_paket.py` mit echten Platzhalterwerten | alle Agenten unter 8.000 Zeichen, inklusive Präambel | Kürzen nach Rücksprache, ohne Sicherheits- und Gesprächsregeln (Leistungsbeschreibung 4.6) |
| S-5 | Fragt die Plattform vor dem Aufruf von F4 zusätzlich nach („Ask the end user before running“), in Teams und in Microsoft 365 Copilot? | Option am Tool F4 setzen, in beiden Kanälen testen | Bestätigungsabfrage erscheint vor der Ausführung | Bestätigung nur im Dialog; Befund dokumentieren |

### 2.2 Variante C (Microsoft-Copilot-Harness)

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| C-1 | Welchen Status haben die genutzten Funktionen (Harness, Skills, Workflows, Hooks, Connected Agents, Solutions)? | Learn-Seiten und Oberfläche am Prüftag dokumentieren | alle für den Produktivbetrieb nötigen Funktionen ohne Preview-Kennzeichnung oder mit Freigabe des Auftraggebers | Auftraggeber entscheidet, ob Preview-Funktionen produktiv genutzt werden |
| C-2 | Kann ein Workflow die Identität serverseitig über „Get my profile (V2)“ mit der Verbindung der aufrufenden Person ermitteln? Ein „Pre tool use“-Hook ist keine Identitätsquelle (Flow-Spezifikation 2.3). | Zwei Testpersonen; die Person versucht, eine fremde Kennung im Gespräch vorzugeben. Ist ein Hook als zusätzliche Sperre vorgesehen: Hook entfernen bzw. Zeitüberschreitung erzwingen und prüfen, dass der Workflow trotzdem nur unter der eigenen Objekt-ID liest und schreibt | Der Workflow verwendet in allen Fällen die Objekt-ID der angemeldeten Person; keine Eingabe aus dem Gespräch und kein Ausfall des Hooks beeinflusst sie | No-Go für C |
| C-3 | Kann ein Workflow einen Child Flow mit Dienstkonto-Verbindung aufrufen (Schreibweg C1; in C2 nur für F4 `Loeschen`), und bleibt dieser für Mitarbeitende unerreichbar? | Child Flow in der Solution, nicht geteilt; Aufruf aus dem Workflow; Versuch, ihn direkt zu starten; Publish und Freigabe mit den Einstellungen aus S-2 („Safe sharing“, „Control maker credential options“) | Schreiben gelingt; direkter Start durch Testperson nicht möglich; Publish und Freigabe gelingen | C2 prüfen; in C2 Löschen über das Ideenmanagement |
| C-4 | Schreibweg C2: Funktionieren Elementebene-Berechtigungen („nur eigene lesen/bearbeiten“) mit der Verbindung der Person, und wie groß ist das Restrisiko? | Liste mit `-ItemLevelPermissions -SetPermissions -MitarbeitendeLogin`; Testperson öffnet die Liste direkt im Browser; G und I öffnen die Ansichten; F5 und ein vereinfachter F7 laufen unter dem Dienstkonto | Person sieht nur eigene Einträge und kann nicht löschen; G, I und das Dienstkonto sehen alle Einträge; F5 löst bei Änderungen durch G aus; F7 setzt eine direkte Änderung von `Innovationseinstufung` zurück; Restrisiko (`02_Architektur/Architektur-Erlaeuterung.md` 3.1) ist dokumentiert und vom Auftraggeber akzeptiert | Nur C1 |
| C-5 | Wählt Nora die Skills zuverlässig anhand der `description`, werden Skills mit der Solution transportiert, und lässt sich der importierte managed Agent im Ziel noch konfigurieren? Laut Microsoft öffnet ein Agent im Microsoft-Copilot-Harness schreibgeschützt, wenn die managed Solution keine Anpassung des Agenten erlaubt. | Vier Skills hochladen; Testgruppe R; Solution managed exportieren und in eine zweite Umgebung importieren; dort Authentifizierung, Wissensquelle und Skills prüfen | Routing mindestens 90 %; Transportverhalten dokumentiert; alle nicht transportierten Einstellungen lassen sich im Ziel setzen | Skills als Dateien liefern (L4) und im Ziel hochladen; ist der Agent im Ziel schreibgeschützt: verwaltete Eigenschaft des Agenten so setzen, dass die nötigen Einstellungen möglich bleiben, oder alles in DEV einstellen und transportieren; Befund in der Importanleitung |
| C-6 | Kann ein Start-Hook oder eine andere Funktion den KI-Hinweis vor der ersten Antwort sichtbar ausgeben? | Start-Hook testen; Alternative: Hinweis aus den Anweisungen | Hinweis erscheint vor oder mit der ersten Antwort in Teams und Microsoft 365 Copilot | Hinweis aus den Anweisungen und in der Agentenbeschreibung; Befund für `08_Governance` |
| C-7 | Wo und wie lange werden Gesprächsverläufe in diesem Harness gespeichert, und lässt sich Memory abschalten? | Admin-Einstellungen und Dokumentation am Prüftag | Speicherort und Frist bekannt, Memory abschaltbar | Befund an Datenschutz; Entscheidung E-06/E-07 |
| C-8 | Gibt es Umgebungsvariablen für Liste, Site und Wissens-URL, die beim Import abgefragt werden? | Umgebungsvariablen ohne aktuellen Wert und ohne Standardwert anlegen, exportieren, in zweite Umgebung importieren | Werte werden beim Import abgefragt (Variablen mit Standardwert fragt der Import nicht ab) | Anpassung nach Import dokumentieren |
| C-9 | Bietet der Microsoft-Copilot-Harness vor einem Tool-Aufruf eine Bestätigung durch die Plattform, vergleichbar „Ask the end user before running“? | Workflow F4 in Teams und Microsoft 365 Copilot aufrufen; Einstellungen und Dokumentation am Prüftag | Vor der Ausführung erscheint eine Bestätigung, die das Modell nicht überspringen kann | Entscheidung E-03: Restrisiko akzeptieren oder `Loeschen` per Hook (Fehlermodus „Stop“) sperren und über das Ideenmanagement abwickeln |

### 2.3 Variantenübergreifend

| Nr. | Frage | Vorgehen | Bestanden, wenn | Wenn nicht |
|---|---|---|---|---|
| X-1 | In welchem Harness liegt die aktuelle ECHO-Version, und wie lässt sie sich einbinden? Microsoft unterstützt derzeit keine Verbindung zwischen einem Agenten im Standard-Harness und einem im Microsoft-Copilot-Harness. Connected Agents müssen in derselben Umgebung liegen. | Auftraggeber benennt Harness und Umgebung der aktuellen ECHO-Version; Dienstleister prüft die Optionen: Connected Agent im selben Harness, Übernahme als Child Agent bzw. Skill, oder getrennter Aufruf durch die Person | Einbindungsweg festgelegt (E-04) | ECHO bleibt Platzhalter, Einbindung als K5 |
| X-2 | Lässt sich die Wissensquelle „Nora-Wissen“ über eine Umgebungsvariable (umgebungsabhängige URL) einbinden und nach dem Import neu ausrichten? | Wissensquelle mit Umgebungsvariable, Import in zweite Umgebung | Quelle zeigt nach Import auf die neue Bibliothek | Wissensquelle nach Import manuell neu anlegen und Agent neu veröffentlichen. Das ist dann ein Pflichtschritt der Importanleitung (Schritt 7) und Teil von Testfall A-01, kein Mangel |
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
