# Import und Inbetriebnahme im Tenant des Auftraggebers

Stand: 04.12.2026 · Checkliste für den Power-Platform-Admin des Auftraggebers, mit Unterstützung des Dienstleisters (M10)

Reihenfolge: DEV (unmanaged) → TEST (managed) → PROD (managed). Die Schritte gelten für jede Umgebung; Abweichungen sind markiert. Führend ist die DEV-Umgebung des Auftraggebers: Änderungen entstehen dort und gehen als neue Version nach TEST und PROD (`Betrieb-und-Pflege.md`, Abschnitt 3). Der Dienstleister passt diese Checkliste nach dem Bau an (Lieferobjekt L9).

## Schritt 1: Voraussetzungen

| Punkt | Prüfung | erledigt |
|---|---|---|
| Umgebung | Dataverse-Umgebung in der EU-Region, nicht Default, für TEST und PROD als Managed Environment mit Sicherheitsgruppe | |
| Credits und Lizenzen | Copilot Credits (Pack oder nutzungsbasiert mit Abrechnungsrichtlinie) der Umgebung zugeordnet; Trial genügt nicht zum Veröffentlichen | |
| Rollen | importierende Person mit mindestens „System Customizer“ in der Umgebung, Site-Besitzer der Ziel-Site; Bearbeitungsrechte in TEST und PROD nur für den Betrieb (Admin-Checkliste P-14) | |
| Sicherheitsgruppen | `{{GREMIUM_GRUPPE}}`, `{{IDEENMANAGEMENT_GRUPPE}}`, Pilotgruppe; bei Schreibweg C2 zusätzlich die Gruppe der Mitarbeitenden, die Nora nutzen | |
| Dienstkonto | lizenziertes Benutzerkonto, **in allen Varianten** nötig (S und C1: F1 bis F4; jede Variante: F5; C2: F7 und Löschen); Rechte nur auf die Liste, kein Postfach, Conditional Access nach IT-Vorgabe (P-12) | |
| Maker-Credentials | „Sharing agents with embedded maker credentials“ und „Control maker credential options“ erlauben Maker-Credentials; liegt die Umgebung in einer Umgebungsgruppe, gilt deren Einstellung (Spike S-2, P-09). Für Variante S Pflicht; für C1 (Child Flows `NoraC1_F1` bis `NoraC1_F4`) und in C2 für `NoraC2_Loeschen` ebenso, soweit Spike C-3 zeigt, dass die Einstellungen diese Flows betreffen | |
| „Block unmanaged customizations“ | in TEST und PROD **aus**: Ist die Einstellung aktiv, lässt sich laut Microsoft kein Copilot-Studio-Agent veröffentlichen (P-15) | |
| Plattform | Admin-Checkliste `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`, Abschnitt 9, abgearbeitet | |

## Schritt 2: SharePoint vorbereiten

1. PnP-App registrieren, falls nicht vorhanden (Kopf von `Innovations-Pipeline-Setup.ps1`).
2. Skript ausführen:
   ```powershell
   .\Innovations-Pipeline-Setup.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<site>" -ClientId "<app-id>" -SetPermissions `
     -DienstkontoUpn "<dienstkonto>" -GremiumLogin "c:0t.c|tenant|<objectId-Gremium>" -IdeenmanagementLogin "c:0t.c|tenant|<objectId-Ideenmanagement>"
   ```
   - Variante C2 zusätzlich: `-ItemLevelPermissions -MitarbeitendeLogin "c:0t.c|tenant|<objectId-Mitarbeitende>"`.
   - Nach Entscheidung E-19 zusätzlich `-NoCrawl` (Liste aus Suche und Microsoft-365-Copilot-Grounding nehmen).
   - `-OhneValidierung` nur nach ausdrücklicher Entscheidung des Auftraggebers.
3. Ergebnis prüfen:
   - Liste mit allen Spalten aus `Datenmodell.md`, Indizes auf `EinreicherId` und `Status`, Versionsverlauf an, Anlagen aus.
   - Ansichten „Alle Einträge“ (Standard), „Zu sichten“, „Zu bewerten“, „Rückmeldung fehlt“, „Geändert nach Bewertung“.
   - Listenvalidierung: „Nicht weiterverfolgt“ oder „nicht bestätigt“ lässt sich ohne Rückmeldung nicht speichern (kurz mit einem Testeintrag ausprobieren).
   - Berechtigungen nach `Datenmodell.md`, Abschnitt 5; bei C2 sieht eine Testperson nur eigene Einträge.
   - Bibliothek „Nora-Wissen“ vorhanden.
4. Wissenskompendium (DOCX/PDF) in „Nora-Wissen“ ablegen. Alle Nutzenden brauchen Leserechte auf die Bibliothek.
5. Benachrichtigung für die Sichtung einrichten: in der Liste „Automatisieren“ → „Regel erstellen“ → „Wenn ein neues Element erstellt wird“ → E-Mail an das Postfach oder die Mitglieder des Ideenmanagements. Klassische SharePoint-Benachrichtigungen („Alerts“) hat Microsoft ab Juli 2026 abgeschaltet; Regeln brauchen Bearbeitungsrechte auf der Liste, die das Ideenmanagement hat. Alternativ ein kleiner Cloud Flow unter dem Dienstkonto. Ergänzend arbeitet das Ideenmanagement mit der Ansicht „Zu sichten“.

Bestehende v1-Liste: nicht umbauen, sondern neu anlegen und Bestand nach `Datenmodell.md`, Abschnitt 8, übertragen (E-17).

## Schritt 3: Verbindungen anlegen

In der Zielumgebung unter „Verbindungen“:

| Connector | Konto | Für |
|---|---|---|
| SharePoint | Dienstkonto | S: F1 bis F4; C1: Child Flows `NoraC1_F1` bis `NoraC1_F4`; alle Varianten: F5; C2: F7 und `NoraC2_Loeschen` |
| SharePoint | Verbindung der Person (nur C2, entsteht beim ersten Aufruf) | Workflows F1 bis F4 |
| Office 365 Users | Dienstkonto | S: F1 bis F4 (UPN der Person in Objekt-ID auflösen); alle Varianten: F5 (Empfänger, in C2 auch Bearbeiter); C2: F7 (Ersteller auflösen) |
| Office 365 Users | Verbindung der Person (nur C) | Identität in den Workflows („Get my profile (V2)“) |
| Office 365 Groups bzw. Entra ID | Dienstkonto (nur C2) | F7: Gruppenmitgliedschaft des Bearbeiters prüfen |
| Microsoft Teams oder Office 365 Outlook | Dienstkonto bzw. Funktionspostfach (E-11) | F5 Rückmeldung, F7 Meldung an das Ideenmanagement |

## Schritt 4: Solution importieren

1. DEV: `NoraInnovation` unmanaged importieren. TEST und PROD: managed importieren (bzw. über Power Platform Pipelines).
2. Connection References an die Verbindungen aus Schritt 3 binden.
3. Umgebungsvariablen setzen. Variablen ohne Standardwert fragt der Import ab; `MaxEintraegeStatus` hat den Standardwert 30 und wird nicht abgefragt, nur bei Bedarf danach geändert.

| Variable | Typ | Wert |
|---|---|---|
| `SharePointSite` | Data source | Ziel-Site |
| `PipelineListe` | Data source | Liste „Innovations-Pipeline“ |
| `WissensUrl` | Text | URL der Bibliothek „Nora-Wissen“ |
| `Sichtungsstelle` | Text | wie `{{SICHTUNGSSTELLE}}` |
| `DienstkontoUpn` | Text | Anmeldename des Dienstkontos dieses Tenants; F5 und F7 erkennen daran eigene Änderungen, `NoraC2_Loeschen` die Versionen von F5 und F7 |
| `MaxEintraegeStatus` | Decimal | Standardwert 30 |

## Schritt 5: Flows prüfen

1. Untergeordnete Flows zuerst einschalten: C1 `NoraC1_F1` bis `NoraC1_F4`, C2 `NoraC2_Loeschen` (falls nach Spike C-3 vorhanden). Danach F1 bis F4, F5 und, nur bei C2, F7.
2. Jeden Flow einmal öffnen und speichern oder aus- und einschalten, damit er die Werte der Umgebungsvariablen übernimmt.
3. F5, F7 und `NoraC2_Loeschen`: Der Ausschluss im Flow (F5: Schritt 4 in Flow-Spezifikation 7; F7: Zeile „Ausgenommene Bearbeiter“ in Flow-Spezifikation 8; `NoraC2_Loeschen`: Abschnitt 6) liest das Dienstkonto aus `DienstkontoUpn`. Prüfen, dass der Wert dem Konto der SharePoint-Verbindung entspricht; sonst lösen eigene Änderungen von F3, F4 und F7 Nachrichten aus, und in C2 lehnt `NoraC2_Loeschen` jedes Löschen mit „wird noch geprüft“ ab, weil es die Versionen von F7 als ungeprüft ansieht.
4. Nur C2: F7 bleibt eingeschaltet, auch beim Einspielen von Testdaten und bei der Übernahme aus v1. Beides läuft unter einem Konto der Besitzergruppe, dessen Versionen F7 nicht auswertet (Datenmodell 8). F7 dafür auszuschalten wirkt nicht: Sein SharePoint-Trigger fragt in Intervallen ab und holt beim Wiedereinschalten alle Änderungen aus der Pause nach. Das Konto erst aus der Besitzergruppe entfernen, wenn F7 bei allen eingespielten Einträgen `GeprueftBisVersion` gefüllt hat (PnP-Abfrage); sonst wertet F7 die eingespielten Versionen bei der nächsten Änderung als Änderungen einer Person aus.

## Schritt 6: Agent konfigurieren

| Einstellung | Wert |
|---|---|
| Authentifizierung | „Authenticate with Microsoft“ neu einrichten und speichern (wird nicht mit der Solution übertragen) |
| Tools (S) | nur prüfen: Eingabe `Einreicher` in F1 bis F4 fest mit `User.PrincipalName` belegt (K-07), F4 mit „Ask the end user before running“ (Spike S-5). Beides wird in DEV eingestellt und mit der Solution transportiert; fehlt es in TEST oder PROD, nicht dort nachziehen, sondern in DEV korrigieren und neu transportieren |
| Wissen und Websuche | nach E-08 |
| Moderation | mindestens Standard |
| Memory (C) | aus (E-07) |

Variante C: Öffnet der Agent in TEST oder PROD schreibgeschützt, gilt der Befund aus Spike C-5.

## Schritt 7: Wissensquelle

Empfehlung: Alle Umgebungen des Auftraggebers nutzen dieselbe Bibliothek „Nora-Wissen“ (sie enthält kein personenbezogenes Material). Die Quelle wird einmal in DEV des Auftraggebers gesetzt und mit der Solution transportiert; prüfen, ob sie nach dem Import auf `WissensUrl` zeigt.

Getrennte Bibliotheken je Umgebung: Ist Spike X-2 bestanden, genügt die Umgebungsvariable. Ist er nicht bestanden, ist dieser Schritt Pflicht: in der Zielumgebung die übernommene Quelle entfernen, „Nora-Wissen“ der Ziel-Site hinzufügen und den Agenten neu veröffentlichen. In TEST und PROD entsteht dadurch eine unmanaged Anpassung an genau dieser Komponente. Der Betrieb führt sie als bekannte Ausnahme und prüft die Quelle nach jedem Update (Testfall A-01, A-03).

## Schritt 8: Texte prüfen

Anweisungen, Beschreibung, Begrüßung und, bei Variante S, die Child Agents auf Platzhalter prüfen (K-01). Abweichende Werte des Auftraggebers werden in DEV geändert und als neue Version nach TEST und PROD gebracht, nie direkt in einer managed Umgebung.

## Schritt 9: Skills hochladen (nur Variante C)

1. In jeder `SKILL.md` aus `03_Agenten/Spezialisten/` (bzw. Lieferobjekt L4) die Platzhalter ersetzen. Datei bleibt UTF-8 ohne BOM, die `description` einzeilig.
2. Skills im Agenten hochladen, als `.md` oder als ZIP mit `SKILL.md` im Stammverzeichnis: `spark-ideenfindung`, `qwen-ausarbeitung`, `discovery-prozess-scan`, `echo-business-case` (bzw. die aktuelle ECHO-Version nach E-04).
3. Testgruppe R kurz prüfen (A-06).

Hat Spike C-5 gezeigt, dass Skills mit der Solution transportiert werden, entfällt das Hochladen in TEST und PROD; dann nur prüfen. Ist der Agent dort schreibgeschützt, werden die Skills in DEV hochgeladen und transportiert.

## Schritt 10: Kanäle und Veröffentlichung

1. Kanäle Microsoft Teams und Microsoft 365 Copilot hinzufügen. Gruppenchats und Team-Kanäle aus.
2. Icon, Kurz- und Langbeschreibung setzen (Icon kann bis zu 24 Stunden brauchen).
3. Agent veröffentlichen.
4. Ggf. App-Freigabe im Teams Admin Center bzw. Microsoft 365 Admin Center nach den Richtlinien des Tenants.

## Schritt 11: Freigabe

Nur für die Pilotgruppe (E-16), Mitarbeitende nur als Nutzende (P-13). Gremium und Ideenmanagement erhalten Zugang zur Liste über die Sicherheitsgruppen.

## Schritt 12: Inbetriebnahmetest

Testfälle A-01 bis A-06 aus `07_Test-und-Abnahme/Testfaelle.md`; A-05 wiederholt die Gruppen SI und FL vollständig für die gewählte Variante. Ergebnis ins Abnahmeprotokoll.

## Schritt 13: Optional

Application Insights verbinden (keine Gesprächsinhalte protokollieren), Warnung bei Flow-Fehlern an das Betriebsteam einrichten.

## Häufige Probleme

| Symptom | Ursache | Abhilfe |
|---|---|---|
| Flow schreibt in die falsche Liste | Flow nach Änderung der Umgebungsvariable nicht gespeichert | Flow speichern oder aus- und einschalten |
| Agent nutzt alte Werte | Agent nach Änderung nicht neu veröffentlicht | neu veröffentlichen |
| Publish blockiert mit Hinweis auf eingebettete Anmeldedaten | „Sharing agents with embedded maker credentials“ auf „Safe sharing enforced“ | mit Admin klären (Spike S-2, P-09) |
| Tools verlangen zur Laufzeit die Anmeldung der Person | „Control maker credential options“ erlaubt nur „End-user credentials“ (ggf. Einstellung der Umgebungsgruppe) | mit Admin klären; sonst fällt Variante S aus (Spike S-2) |
| Publish scheitert mit „This environment doesn't allow unmanaged customizations“ | „Block unmanaged customizations“ aktiv | Einstellung für diese Umgebung ausschalten (P-15) |
| Wissenssuche scheitert nach Import mit Fehler 0x80072042 oder 0x80048d0b | hochgeladene Dateien als Wissen und „Block unmanaged customizations“ aktiv | Einstellung ausschalten oder die Komponente „UnstructuredFileSearchSkill“ in DEV zur Solution hinzufügen und neu exportieren |
| Update der managed Solution ohne Wirkung | aktive unmanaged Anpassungen in TEST/PROD | „Remove active customizations“ an der Komponente, danach erneut importieren; bekannte Ausnahme aus Schritt 7 danach wiederherstellen |
| Fehler „botcomponent_parent_bot“ beim Update | wie oben | wie oben |
| F5 schickt Nachrichten bei Änderungen über Nora | `DienstkontoUpn` leer oder abweichend vom Konto der Verbindung | Wert korrigieren, Flow speichern |
| C2: Löschen über Nora wird auch lange nach dem F7-Lauf mit „wird noch geprüft“ abgelehnt | `DienstkontoUpn` leer oder abweichend vom Konto der Verbindung | Wert korrigieren, `NoraC2_Loeschen` und F7 speichern |
| Ansicht oder Listenvalidierung fehlt | Liste von Hand angelegt oder Skript mit `-OhneValidierung` | Skript erneut ausführen (idempotent) |
| „Eintrag nicht gefunden“ für eigene Einträge | `EinreicherId` leer oder abweichend, z. B. nach Bestandsübernahme | Auflösung der Objekt-ID in der Übernahme prüfen |
| Wissensfragen ohne Antwort | Bibliothek nicht indiziert, Leserechte fehlen, Restricted SharePoint Search | Rechte und Indizierung prüfen (P-10) |
| Agent in TEST oder PROD schreibgeschützt (C) | managed Solution erlaubt keine Anpassung des Agenten | Befund aus Spike C-5 anwenden |
