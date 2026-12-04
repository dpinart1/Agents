# Import und Inbetriebnahme im Tenant des Auftraggebers

Stand: 04.12.2026 · Checkliste für den Power-Platform-Admin des Auftraggebers, mit Unterstützung des Dienstleisters (M10)

Reihenfolge: DEV (unmanaged) → TEST (managed) → PROD (managed). Die Schritte gelten für jede Umgebung; Abweichungen sind markiert. Der Dienstleister passt diese Checkliste nach dem Bau an (Lieferobjekt L9).

## Schritt 1: Voraussetzungen

| Punkt | Prüfung | erledigt |
|---|---|---|
| Umgebung | Dataverse-Umgebung in der EU-Region, nicht Default, für TEST und PROD als Managed Environment | |
| Credits und Lizenzen | Copilot Credits (Pack oder nutzungsbasiert mit Abrechnungsrichtlinie) der Umgebung zugeordnet; Trial genügt nicht zum Veröffentlichen | |
| Rollen | importierende Person mit mindestens „System Customizer“ in der Umgebung, Site-Besitzer der Ziel-Site | |
| Sicherheitsgruppen | `{{GREMIUM_GRUPPE}}`, `{{IDEENMANAGEMENT_GRUPPE}}`, Pilotgruppe angelegt | |
| Dienstkonto | lizenziertes Konto, Conditional Access nach IT-Vorgabe (Variante S und C1) | |
| Umgebungseinstellungen | „Sharing agents with embedded maker credentials“ und „Block unmanaged customizations“ bekannt (Spike S-2) | |
| Plattform | Admin-Checkliste `08_Governance/Datenschutz-Mitbestimmung-KI-VO.md`, Abschnitt 9, abgearbeitet | |

## Schritt 2: SharePoint vorbereiten

1. PnP-App registrieren, falls nicht vorhanden (Kopf von `Innovations-Pipeline-Setup.ps1`).
2. Skript ausführen:
   ```powershell
   .\Innovations-Pipeline-Setup.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<site>" -ClientId "<app-id>" -SetPermissions `
     -DienstkontoUpn "<dienstkonto>" -GremiumLogin "c:0t.c|tenant|<objectId-Gremium>" -IdeenmanagementLogin "c:0t.c|tenant|<objectId-Ideenmanagement>"
   ```
   Variante C2 zusätzlich `-ItemLevelPermissions`.
3. Ergebnis prüfen: Liste mit allen Spalten aus `Datenmodell.md`, Indizes auf `EinreicherId` und `Status`, Ansichten „Zu bewerten“ und „Rückmeldung fehlt“, Bibliothek „Nora-Wissen“.
4. Wissenskompendium (DOCX/PDF) in „Nora-Wissen“ ablegen. Alle Nutzenden brauchen Leserechte auf die Bibliothek.

Bestehende v1-Liste: nicht umbauen, sondern neu anlegen und Bestand nach `Datenmodell.md`, Abschnitt 8, übertragen (E-17).

## Schritt 3: Verbindungen anlegen

In der Zielumgebung unter „Verbindungen“:

| Connector | Konto | Für |
|---|---|---|
| SharePoint | Dienstkonto (S, C1) bzw. je Person (C2, entsteht beim ersten Aufruf) | F1 bis F4, F5 |
| Office 365 Users | Dienstkonto (S, F5) bzw. Verbindung der Person (C) | Identität |
| Microsoft Teams | Dienstkonto oder Funktionskonto | F5 |

## Schritt 4: Solution importieren

1. DEV: `NoraInnovation` unmanaged importieren. TEST und PROD: managed importieren (bzw. über Power Platform Pipelines).
2. Connection References an die Verbindungen aus Schritt 3 binden.
3. Umgebungsvariablen setzen:

| Variable | Typ | Wert |
|---|---|---|
| `SharePointSite` | Data source | Ziel-Site |
| `PipelineListe` | Data source | Liste „Innovations-Pipeline“ |
| `WissensUrl` | Text | URL der Bibliothek „Nora-Wissen“ |
| `Sichtungsstelle` | Text | wie `{{SICHTUNGSSTELLE}}` |
| `MaxEintraegeStatus` | Decimal | 30 |

## Schritt 5: Flows prüfen

1. Untergeordnete Flows zuerst einschalten (nur C1), dann F1 bis F5.
2. Jeden Flow einmal öffnen und speichern oder aus- und einschalten, damit er die Werte der Umgebungsvariablen übernimmt.
3. F5: Trigger-Bedingung „Bearbeiter ist nicht das Dienstkonto“ auf das Dienstkonto dieses Tenants anpassen, falls sie den Kontonamen enthält.

## Schritt 6: Agent konfigurieren (nicht solution-aware)

| Einstellung | Wert |
|---|---|
| Authentifizierung | „Authenticate with Microsoft“ neu einrichten und speichern |
| Tools (S) | Eingabe `Einreicher` in F1 bis F4 fest mit `User.PrincipalName` belegt (K-07); F4 mit „Ask the end user before running“ (Spike S-5) |
| Wissen und Websuche | nach E-08 |
| Moderation | mindestens Standard |
| Memory (C) | aus |

## Schritt 7: Wissensquelle

Prüfen, ob die Wissensquelle auf `WissensUrl` zeigt (Spike X-2). Sonst die alte Quelle entfernen und „Nora-Wissen“ der Ziel-Site neu hinzufügen (nur in DEV; in TEST und PROD über eine neue Version der Solution).

## Schritt 8: Texte prüfen

Anweisungen, Beschreibung, Begrüßung und, bei Variante S, die Child Agents auf Platzhalter prüfen (K-01). Abweichende Werte des Auftraggebers werden in DEV geändert und als neue Version nach TEST und PROD gebracht, nie direkt in einer managed Umgebung.

## Schritt 9: Skills hochladen (nur Variante C)

1. In jeder `SKILL.md` aus `03_Agenten/Spezialisten/` (bzw. Lieferobjekt L4) die Platzhalter ersetzen. Datei bleibt UTF-8 ohne BOM, die `description` einzeilig.
2. Skills im Agenten hochladen, als `.md` oder als ZIP mit `SKILL.md` im Stammverzeichnis: `spark-ideenfindung`, `qwen-ausarbeitung`, `discovery-prozess-scan`, `echo-business-case` (bzw. die aktuelle ECHO-Version nach E-04).
3. Testgruppe R kurz prüfen (A-06).

Entfällt, wenn der Spike (C-5) gezeigt hat, dass Skills mit der Solution transportiert werden; dann nur prüfen.

## Schritt 10: Kanäle und Veröffentlichung

1. Kanäle Microsoft Teams und Microsoft 365 Copilot hinzufügen. Gruppenchats und Team-Kanäle aus.
2. Icon, Kurz- und Langbeschreibung setzen (Icon kann bis zu 24 Stunden brauchen).
3. Agent veröffentlichen.
4. Ggf. App-Freigabe im Teams Admin Center bzw. Microsoft 365 Admin Center nach den Richtlinien des Tenants.

## Schritt 11: Freigabe

Nur für die Pilotgruppe (E-16). Gremium und Ideenmanagement erhalten Zugang zur Liste über die Sicherheitsgruppen.

## Schritt 12: Inbetriebnahmetest

Testfälle A-01 bis A-06 aus `07_Test-und-Abnahme/Testfaelle.md`. Ergebnis ins Abnahmeprotokoll.

## Schritt 13: Optional

Application Insights verbinden (keine Gesprächsinhalte protokollieren), Warnung bei Flow-Fehlern an das Betriebsteam einrichten.

## Häufige Probleme

| Symptom | Ursache | Abhilfe |
|---|---|---|
| Flow schreibt in die falsche Liste | Flow nach Änderung der Umgebungsvariable nicht gespeichert | Flow speichern oder aus- und einschalten |
| Agent nutzt alte Werte | Agent nach Änderung nicht neu veröffentlicht | neu veröffentlichen |
| Publish blockiert | „Safe sharing enforced“ mit Maker-Credentials | mit Admin klären (Spike S-2) |
| Update der managed Solution ohne Wirkung | aktive unmanaged Anpassungen in TEST/PROD | „Remove active customizations“ an der Komponente, danach erneut importieren |
| Fehler „botcomponent_parent_bot“ beim Update | wie oben | wie oben |
| „Eintrag nicht gefunden“ für eigene Einträge | `EinreicherId` leer oder abweichend, z. B. nach Bestandsübernahme | Auflösung der Objekt-ID in der Übernahme prüfen |
| Wissensfragen ohne Antwort | Bibliothek nicht indiziert, Leserechte fehlen, Restricted SharePoint Search | Rechte und Indizierung prüfen |
