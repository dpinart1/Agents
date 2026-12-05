"""Erzeugt die Architekturdiagramme fuer Nora als SVG (UTF-8, ohne externe Abhaengigkeiten)."""
import sys
from xml.sax.saxutils import escape

FONT = "Segoe UI, Inter, Arial, sans-serif"

C = {
    "ink": "#1F2933", "muted": "#52606D", "line": "#7B8794",
    "env": "#EEF4FB", "envb": "#5B8DD6",
    "nora": "#FFFFFF", "norab": "#1F5FBF",
    "spec": "#F4F0FB", "specb": "#7A5AC8",
    "tool": "#FFF7EC", "toolb": "#D9822B",
    "sp": "#EDF7F0", "spb": "#2F8F5B",
    "gov": "#FDF0F0", "govb": "#C2453D",
    "id": "#F5F7FA", "idb": "#616E7C",
    "chip": "#E4ECF7",
}


class SVG:
    def __init__(self, w, h, title):
        self.w, self.h = w, h
        self.parts = []
        self.title = title

    def add(self, s):
        self.parts.append(s)

    def rect(self, x, y, w, h, fill, stroke, r=10, dash=None, sw=1.6):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" ry="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')

    def text(self, x, y, s, size=14, weight="400", color=None, anchor="start", italic=False):
        color = color or C["ink"]
        st = ' font-style="italic"' if italic else ""
        self.add(f'<text x="{x}" y="{y}" font-family="{FONT}" font-size="{size}" font-weight="{weight}" fill="{color}" text-anchor="{anchor}"{st}>{escape(s)}</text>')

    def lines(self, x, y, items, size=13, lh=18, color=None, weight="400", anchor="start"):
        for i, s in enumerate(items):
            self.text(x, y + i * lh, s, size=size, color=color, weight=weight, anchor=anchor)

    def box(self, x, y, w, h, title, body=(), fill="#fff", stroke="#999", tsize=15, bsize=12.5, dash=None, r=10, center=False):
        self.rect(x, y, w, h, fill, stroke, r=r, dash=dash)
        if center:
            self.text(x + w / 2, y + 24, title, size=tsize, weight="600", anchor="middle")
            self.lines(x + w / 2, y + 44, body, size=bsize, lh=bsize + 5, color=C["muted"], anchor="middle")
        else:
            self.text(x + 14, y + 24, title, size=tsize, weight="600")
            self.lines(x + 14, y + 44, body, size=bsize, lh=bsize + 5, color=C["muted"])

    def chip(self, x, y, w, label, fill=None, size=12):
        fill = fill or C["chip"]
        self.rect(x, y, w, 24, fill, "none", r=12, sw=0)
        self.text(x + w / 2, y + 16.5, label, size=size, anchor="middle", color=C["ink"])

    def arrow(self, pts, color=None, dash=None, both=False, label=None, lx=None, ly=None, sw=1.8):
        color = color or C["line"]
        d = " ".join(("M" if i == 0 else "L") + f"{x},{y}" for i, (x, y) in enumerate(pts))
        da = f' stroke-dasharray="{dash}"' if dash else ""
        ms = ' marker-start="url(#arrS)"' if both else ""
        self.add(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{sw}"{da} marker-end="url(#arrE)"{ms}/>')
        if label:
            self.label(lx, ly, label)

    def label(self, x, y, s, size=12):
        wpx = len(s) * size * 0.56 + 12
        self.add(f'<rect x="{x - wpx / 2}" y="{y - size - 2}" width="{wpx}" height="{size + 9}" rx="4" fill="#FFFFFF" stroke="none" opacity="0.92"/>')
        self.text(x, y + 1, s, size=size, anchor="middle", color=C["muted"])

    def render(self):
        head = (
            f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}" role="img" aria-label="{escape(self.title)}">\n'
            f'<title>{escape(self.title)}</title>\n'
            '<defs>'
            f'<marker id="arrE" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{C["line"]}"/></marker>'
            f'<marker id="arrS" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="8" markerHeight="8" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{C["line"]}"/></marker>'
            '</defs>\n'
            f'<rect x="0" y="0" width="{self.w}" height="{self.h}" fill="#FFFFFF"/>\n'
        )
        return head + "\n".join(self.parts) + "\n</svg>\n"


def runtime():
    s = SVG(1640, 1080, "Nora: Laufzeitarchitektur (Zielbild)")
    s.text(40, 48, "Nora: Laufzeitarchitektur (Zielbild)", size=26, weight="700")
    s.text(40, 76, "Stand 12/2026 · Daten in SharePoint Online · gilt für Variante S (Standard-Harness) und Variante C (Microsoft-Copilot-Harness)", size=14, color=C["muted"])

    # Spalte 1: Nutzende und Kanaele
    s.box(40, 130, 260, 112, "Mitarbeitende", ["bringen Gedanken, Ideen,", "Prozessprobleme, Fragen", "Text · Diktat · Foto (Whiteboard)"], fill="#FFFFFF", stroke=C["idb"])
    s.box(40, 280, 260, 70, "Microsoft Teams", ["1:1-Chat mit Nora"], fill=C["id"], stroke=C["idb"])
    s.box(40, 368, 260, 70, "Microsoft 365 Copilot", ["Agent im Copilot-Chat"], fill=C["id"], stroke=C["idb"])
    s.box(40, 476, 260, 132, "Microsoft Entra ID", ["Authenticate with Microsoft", "Schlüssel: Entra-Objekt-ID", "S: UPN fest an Tool, Flow löst auf", "C: Workflow liest eigenes Profil"], fill=C["id"], stroke=C["idb"])
    s.box(40, 646, 260, 150, "Gremium (AI Council)", ["Sicherheitsgruppe, verbindliche", "Einstufung und Rückmeldung", "MVP: Ansicht „Zu bewerten“", "Ausbau: Reviewer-Agent", "(separat, gruppen-gegatet)"], fill=C["gov"], stroke=C["govb"])

    # Spalte 2: Power-Platform-Umgebung
    s.rect(340, 110, 700, 930, C["env"], C["envb"], r=14)
    s.text(360, 140, "Power-Platform-Umgebung · Copilot Studio · Solution „NoraInnovation“", size=15, weight="600", color=C["norab"])

    s.rect(370, 160, 640, 290, C["nora"], C["norab"], r=12, sw=2.2)
    s.text(390, 192, "Nora: Hauptagent", size=19, weight="700", color=C["norab"])
    s.text(390, 214, "führt den Dialog · bietet Vertiefung an · speichert nach Zustimmung · meldet Status", size=13, color=C["muted"])
    rows = [
        [("Schnellerfassung (≤ 2 Nachrichten)", 240), ("Status & Steuerung", 150), ("Dublettenabgleich", 140)],
        [("KI-/Automations-Ersteinschätzung", 232), ("Wissensfragen aus Quellen", 190), ("Rollengrenzen", 120)],
        [("Motivierend, nicht aufdringlich", 230), ("Datenhinweis vor erstem Speichern", 250)],
    ]
    for ri, row in enumerate(rows):
        x = 390
        for label, w in row:
            s.chip(x, 232 + ri * 34, w, label)
            x += w + 10
    s.text(390, 352, "Wissen: Bibliothek „Nora-Wissen“ (Prozess · Ansprechstellen · KI im Alltag)", size=12.5, color=C["muted"])
    s.text(390, 372, "Begrüßung mit KI-Hinweis · sechs Gesprächsstarter · Datenschutz-Link", size=12.5, color=C["muted"])
    s.text(390, 392, "Anweisungen ≤ 8.000 Zeichen · Tool- und Spezialistenverweise per „/“", size=12.5, color=C["muted"])
    s.text(390, 428, "Datensatz je Ergebnis → Zustimmung der Person → F1 bzw. F3", size=13, weight="600", color=C["norab"])

    s.text(370, 488, "Spezialisten · S: Child Agents · C: Skills", size=14, weight="600", color=C["specb"])
    specs = [
        ("SPARK", ["Ideen finden", "allein oder als", "Workshop-Moderation"]),
        ("QWEN", ["Idee ausarbeiten", "Mengen, KI-Check", "kein Score, kein ROI"]),
        ("Discovery", ["Ablauf durchleuchten", "Muster → Kandidaten", "mit Umsetzungsklasse"]),
    ]
    for i, (t, b) in enumerate(specs):
        s.box(370 + i * 162, 502, 150, 112, t, b, fill=C["spec"], stroke=C["specb"], tsize=15, bsize=12)
    s.box(856, 502, 154, 112, "ECHO", ["Business Case, Pitch", "Platzhalter (veraltet)", "Einbindung: Spike X-1"], fill="#FFFFFF", stroke=C["specb"], tsize=15, bsize=12, dash="6 4")
    s.text(370, 640, "Ergebnis: Datensatz „Feldname: Wert“ (Schnittstellenvertrag) · gespeichert wird nur über Nora", size=12.5, color=C["muted"])

    s.text(370, 684, "Werkzeuge · Agent Flows (S) bzw. Workflows (C) · synchron < 100 s", size=14, weight="600", color=C["toolb"])
    tools = [
        ("F1 Anlegen", ["neuer Eintrag", "Eingereicht, offen", "Werte geprüft"]),
        ("F2 Eigene abrufen", ["nur eigene Einträge", "Übersicht oder Detail", "inkl. Rückmeldung"]),
        ("F3 Ergänzen", ["Inhalt nachtragen", "Eigentümerprüfung", "Status bleibt"]),
        ("F4 Status ändern", ["Pausieren, Fortsetzen,", "Zurückziehen, Reakt.,", "Löschen (unbewertet)"]),
    ]
    for i, (t, b) in enumerate(tools):
        s.box(370 + i * 162, 698, 150, 112, t, b, fill=C["tool"], stroke=C["toolb"], tsize=14, bsize=12)
    s.box(370, 826, 640, 110, "Konfiguration in der Solution", ["Umgebungsvariablen: SharePointSite, PipelineListe, WissensUrl, Sichtungsstelle,", "DienstkontoUpn, MaxEintraegeStatus (Standard 30)", "Connection References: SharePoint (Dienstkonto: S, C1, F5, F7), Office 365 Users, Teams/Outlook", "Identität kommt nie vom Sprachmodell · Eigentümer- und Statusregeln im Flow"], fill="#FFFFFF", stroke=C["idb"], tsize=14, bsize=12)
    s.box(370, 946, 640, 70, "Kann-Leistungen und spätere Ausbaustufen", ["F6 Löschkonzept-Job · Reviewer-Agent · Übernahme einer v1-Liste · aktuelle ECHO-Version", "später möglich: Dataverse statt SharePoint (Zeilen- und Spaltensicherheit)"], fill="#FFFFFF", stroke=C["line"], tsize=13, bsize=12, dash="5 4")

    # Spalte 3: SharePoint
    s.rect(1120, 110, 480, 690, C["sp"], C["spb"], r=14)
    s.text(1140, 140, "SharePoint Online · Site des Auftraggebers", size=15, weight="600", color=C["spb"])
    s.box(1140, 160, 440, 300, "Liste „Innovations-Pipeline“", [
        "ein Eintrag je Idee; derselbe Eintrag wird ausgearbeitet",
        "Titel · Typ · Kurzbeschreibung · Inhalt · Bereich · Quelle",
        "KI-Bezug · KI-Begründung · Umsetzungsklasse · Nutzen",
        "BusinessCase · Empfehlung (nur aus ECHO)",
        "Status · Rückmeldung · Verantwortlicher · Nächster Schritt",
        "Einstufung, Bewertung 1–5 (nur Gremium)",
        "EinreicherId (Objekt-ID, indiziert) · UPN · Name",
        "Versionsverlauf 500 Versionen · keine Anlagen",
        "StatusVorher · GeändertNachBewertung · Validierung",
        "Mitarbeitende: kein Zugriff (S, C1) · C2: nur eigene, ohne Löschen",
        "Gremium: bewerten, nicht löschen",
    ], fill="#FFFFFF", stroke=C["spb"], tsize=15, bsize=12.5)
    s.box(1140, 480, 440, 120, "Bibliothek „Nora-Wissen“", ["Innovationsprozess · Ansprechstellen · KI im Alltag", "DOCX/PDF, Abruf mit den Rechten der Person", "URL über Umgebungsvariable (Spike X-2)", "Vorab prüfen: Restricted SharePoint Search"], fill="#FFFFFF", stroke=C["spb"], tsize=15, bsize=12.5)
    s.box(1140, 620, 440, 160, "Ansichten und Sichtung", ["„Zu sichten“ · „Zu bewerten“: ohne Einreicher-Spalten", "„Rückmeldung fehlt“: nicht weiterverfolgt oder", "nicht bestätigt, ohne Rückmeldung", "„Geändert nach Bewertung“ · „Alle Einträge“", "Sichtungsregel: E-Mail an Ideenmanagement bei neuem Eintrag", "Gremium setzt Einstufung, Bewertung 1–5, Status, Rückmeldung"], fill="#FFFFFF", stroke=C["govb"], tsize=15, bsize=12.5)

    s.box(1120, 830, 480, 188, "Leitplanken", [
        "Identität serverseitig (Objekt-ID), nie vom Modell",
        "Lesen nur eigene Einträge · Schreiben mit Eigentümerprüfung",
        "Statusübergänge und Auswahlwerte im Flow geprüft",
        "KI-Hinweis (Art. 50 KI-VO) und Datenschutzhinweis",
        "Bewertet wird die Idee, nie die Person",
        "Mitbestimmung (§ 87, § 90 BetrVG) vor Go-live",
        "Transkripte und Löschfristen festgelegt",
    ], fill="#FFFFFF", stroke=C["govb"], tsize=15, bsize=12.5)

    # Pfeile
    s.arrow([(300, 315), (370, 315)], both=True)
    s.arrow([(300, 403), (336, 403), (336, 330), (370, 330)], both=True)
    s.arrow([(300, 540), (322, 540), (322, 420), (370, 420)], dash="4 4", label="Anmeldung", lx=322, ly=470)
    s.arrow([(900, 450), (900, 502)], both=True, label="routet / Ergebnis", lx=900, ly=478)
    s.arrow([(1010, 430), (1025, 430), (1025, 740), (1010, 740)])
    s.label(1025, 662, "ruft")
    s.arrow([(1010, 770), (1090, 770), (1090, 300), (1140, 300)], both=True, label="lesen / schreiben", lx=1090, ly=474)
    s.arrow([(1010, 372), (1060, 372), (1060, 540), (1140, 540)], dash="5 4", label="Grounding", lx=1100, ly=545)
    s.arrow([(300, 721), (320, 721), (320, 1035), (1105, 1035), (1105, 700), (1140, 700)], dash="5 4")
    s.label(690, 1035, "Gremium bewertet direkt in der Liste (MVP)")
    s.box(40, 816, 260, 120, "F5 Rückmeldung", ["Cloud Flow unter Dienstkonto", "Gremium/Ideenmanagement ändern", "Status, Einstufung, Rückmeldung", "→ eine Nachricht an die Person"], fill=C["tool"], stroke=C["toolb"])
    s.box(40, 948, 260, 92, "F7 Wächter (nur C2)", ["Cloud Flow unter Dienstkonto", "setzt direkte Änderungen an", "geschützten Feldern zurück"], fill=C["tool"], stroke=C["toolb"])
    return s.render()


def delivery():
    s = SVG(1640, 860, "Nora: Lieferung und Übernahme (ALM)")
    s.text(40, 48, "Nora: Lieferung und Übernahme in den Tenant des Auftraggebers", size=26, weight="700")
    s.text(40, 76, "Der Dienstleister baut in seinem Tenant mit dem Publisher des Auftraggebers; der Auftraggeber übernimmt die Quelle und betreibt sie selbst", size=14, color=C["muted"])

    s.rect(40, 110, 520, 560, "#F7F7FA", C["idb"], r=14)
    s.text(60, 140, "Tenant Dienstleister", size=17, weight="700")
    s.box(60, 160, 480, 200, "DEV-Umgebung (mit Dataverse)", [
        "Solution „NoraInnovation“ (unmanaged)",
        "Publisher und Präfix vom Auftraggeber vorgegeben",
        "Agent Nora, Spezialisten, Flows F1–F5 (C2 zusätzlich F7)",
        "Umgebungsvariablen, Connection References",
        "Test-Site: Liste per Skript, synthetische Daten",
        "Evaluation: 07_Test-und-Abnahme/Testset-Evaluation.csv",
    ], fill="#FFFFFF", stroke=C["envb"])
    s.box(60, 380, 480, 120, "Machbarkeits-Spike (vor dem Bau)", ["Prüfpunkte S-1 bis S-5, C-1 bis C-9, X-1 bis X-5", "Identität, Schreibweg, Maker-Credentials,", "ECHO-Einbindung, Kosten → Entscheidung E-01"], fill=C["tool"], stroke=C["toolb"])
    s.box(60, 520, 480, 130, "Lieferobjekte", ["L2/L3 Solution unmanaged und managed (.zip)", "L10 entpackte Solution im Repository des Auftraggebers", "L4 Skills als SKILL.md (Variante C) · L5 Setup-Skript", "L1 Spike-Bericht · L7 Testprotokoll · L9 Anleitungen"], fill="#FFFFFF", stroke=C["idb"])

    s.rect(640, 110, 960, 560, C["env"], C["envb"], r=14)
    s.text(660, 140, "Tenant Auftraggeber", size=17, weight="700")
    s.box(660, 160, 280, 230, "DEV", ["Import unmanaged", "Verbindungen binden", "Umgebungsvariablen setzen", "Wissensquelle einmal setzen", "Authentifizierung einrichten", "führende Quelle für Änderungen"], fill="#FFFFFF", stroke=C["envb"])
    s.box(990, 160, 270, 230, "TEST", ["Import managed", "(Pipeline)", "Abnahmetests", "Evaluierung", "Betriebsrats-Demo"], fill="#FFFFFF", stroke=C["envb"])
    s.box(1310, 160, 270, 230, "PROD", ["Import managed", "(Pipeline)", "Kanal Teams und", "Microsoft 365 Copilot", "Freigabe an Zielgruppe"], fill="#FFFFFF", stroke=C["envb"])
    s.arrow([(940, 275), (990, 275)])
    s.arrow([(1260, 275), (1310, 275)])
    s.box(660, 420, 920, 230, "Nach jedem Import manuell (nicht solution-aware)", [
        "SharePoint: Setup-Skript (Liste, Ansichten, Validierung, Rechte) · Sichtungsregel der Liste",
        "Verbindungen hinter den Connection References anlegen (Dienstkonto bzw. Verbindung der Person laut Spike)",
        "Umgebungsvariablen: SharePointSite, PipelineListe, WissensUrl, Sichtungsstelle, DienstkontoUpn (MaxEintraegeStatus: 30)",
        "Authentifizierung „Authenticate with Microsoft“ · Kanäle Teams und Microsoft 365 Copilot · Freigaben",
        "Wissensquelle prüfen (gemeinsame Bibliothek oder Spike X-2) · Skills hochladen oder prüfen (Variante C, Spike C-5)",
        "Tool-Eingabe „Einreicher“ nur prüfen, Korrektur in DEV (Variante S)",
        "Maker-Credential-Einstellungen geprüft · „Block unmanaged customizations“ aus, sonst kein Publish",
        "App Insights, Aufbewahrung der Gesprächsprotokolle, Icon, Agent veröffentlichen",
    ], fill="#FFFFFF", stroke=C["toolb"], bsize=13)

    s.arrow([(560, 585), (600, 585), (600, 275), (660, 275)], label="Übergabe", lx=600, ly=430)

    s.box(40, 700, 1560, 140, "Spielregeln für Updates nach der Übergabe", [
        "Quelle der Wahrheit ist nach der Übergabe die DEV-Umgebung des Auftraggebers. Der Dienstleister arbeitet dort als befristeter Gast oder übernimmt vorher",
        "deren aktuellen Stand; jede Lieferung ist eine neue Solution-Version auf dieser Basis.",
        "Gleicher Publisher und gleicher Präfix in beiden Tenants, sonst entstehen Duplikate statt Updates. Versionsnummer je Lieferung erhöhen, Änderungen im CHANGELOG festhalten.",
        "In TEST und PROD nichts direkt ändern (eine unmanaged Schicht blockiert spätere Updates); Anpassungen nur in DEV, dann über die Pipeline verteilen.",
    ], fill="#FFFFFF", stroke=C["line"], bsize=13)
    return s.render()


def identity():
    s = SVG(1640, 900, "Nora: Identitäts- und Zugriffsmodell je Variante")
    s.text(40, 48, "Nora: Identitäts- und Zugriffsmodell je Variante", size=26, weight="700")
    s.text(40, 76, "Grundsatz: Das Sprachmodell trägt nie eine Identität ein. Schlüssel ist die Entra-Objekt-ID. Eigentümer- und Statusregeln liegen im Flow, nicht im Prompt.", size=14, color=C["muted"])

    # Variante S
    s.rect(40, 110, 760, 640, C["env"], C["envb"], r=14)
    s.text(60, 142, "Variante S · Standard-Harness (GA)", size=18, weight="700", color=C["norab"])
    s.box(60, 165, 220, 110, "Nora", ["ruft F1–F4", "Eingabe Einreicher:", "fest = User.PrincipalName"], fill="#FFFFFF", stroke=C["norab"])
    s.box(320, 165, 220, 110, "Agent Flow", ["Office 365 Users:", "Get user profile (V2)", "UPN → Objekt-ID", "Verbindung: Dienstkonto"], fill=C["tool"], stroke=C["toolb"])
    s.box(580, 165, 200, 110, "SharePoint-Liste", ["Verbindung:", "Dienstkonto", "(Maker-Credentials)"], fill=C["sp"], stroke=C["spb"])
    s.arrow([(280, 220), (320, 220)])
    s.arrow([(540, 220), (580, 220)], both=True)
    s.box(60, 300, 720, 196, "Regeln im Flow", [
        "F2 Lesen: Filter EinreicherId eq '<Objekt-ID>', höchstens MaxEintraegeStatus Einträge",
        "F2 Detail, F3, F4: Element holen → EinreicherId = Objekt-ID? sonst neutrale Meldung, keine Änderung",
        "F4 Übergänge laut Datenmodell 3 · Löschen nur unbewertet · Plattform-Bestätigung (Spike S-5)",
        "F1/F3 Auswahlwerte gegen erlaubte Liste prüfen, ungültig → Standardwert und Hinweis",
        "Mitarbeitende ohne Listenzugriff · Gremium bearbeitet über Ansichten, ohne Löschen",
        "Bearbeiter in der Liste = Dienstkonto · Herkunft über EinreicherId und Versionsverlauf",
    ], fill="#FFFFFF", stroke=C["idb"], bsize=13)
    s.box(60, 516, 720, 214, "Risiken und Prüfpunkte im Spike", [
        "S-1: Tool-Eingabe fest belegbar? Rückfall: Topic übergibt System.User.PrincipalName",
        "S-2: „Safe sharing enforced“ oder nur „End-user credentials“ verhindern Maker-Credentials",
        "→ beide Einstellungen im Zieltenant vor Baubeginn mit dem Admin klären",
        "Flow vertraut dem UPN-Parameter → Bearbeitungsrechte in TEST/PROD nur Betrieb (P-14, SI-19)",
        "SharePoint-Connector ohne Service-Principal-Anmeldung → lizenziertes Dienstkonto,",
        "Rechte nur auf diese Liste, Conditional Access nach Vorgabe der IT",
        "UPN und E-Mail können sich ändern → nur zur Auflösung, nie als Schlüssel",
    ], fill="#FFFFFF", stroke=C["govb"], bsize=13)

    # Variante C
    s.rect(840, 110, 760, 640, C["spec"], C["specb"], r=14)
    s.text(860, 142, "Variante C · Microsoft-Copilot-Harness (Status: Spike C-1)", size=18, weight="700", color=C["specb"])
    s.box(860, 165, 220, 110, "Nora", ["ruft Workflow F1–F4", "keine Systemvariablen,", "keine Identität im Aufruf"], fill="#FFFFFF", stroke=C["specb"])
    s.box(1120, 165, 220, 110, "Workflow", ["Verbindung der Person", "Get my profile (V2)", "→ Objekt-ID, UPN"], fill=C["tool"], stroke=C["toolb"])
    s.box(1380, 165, 200, 110, "SharePoint-Liste", ["Zugriff je nach", "Option C1 oder C2"], fill=C["sp"], stroke=C["spb"])
    s.arrow([(1080, 220), (1120, 220)])
    s.arrow([(1340, 220), (1380, 220)], both=True)
    s.box(860, 300, 720, 196, "Option C1 · Identität prüfen, dann Dienstkonto", [
        "Workflow ermittelt Objekt-ID und UPN über das eigene Profil (Verbindung der Person)",
        "ruft Child Flow mit Dienstkonto-Verbindung auf (Objekt-ID, UPN, Daten)",
        "Child Flow nur in der Solution, nicht geteilt · Regeln wie Variante S",
        "Spike C-3: Aufruf möglich, direkter Start durch Mitarbeitende ausgeschlossen?",
    ], fill="#FFFFFF", stroke=C["idb"], bsize=13)
    s.box(860, 516, 720, 214, "Option C2 · Nutzer-Credentials + Elementberechtigungen", [
        "Liste: nur eigene Elemente lesen und bearbeiten (Elementebene-Berechtigungen)",
        "Stufe „Nora Mitwirken“ ohne Löschen · Löschen über Child Flow mit Dienstkonto",
        "Bearbeiter in der Liste = tatsächliche Person",
        "Restrisiko: eigene Einträge direkt in der Liste änderbar, auch Status und Gremiumsfelder",
        "→ Wächter F7 setzt zurück und meldet · nur mit Akzeptanz des Auftraggebers (E-03)",
        "Erstaufruf fragt je Kanal nach der Verbindung → im Onboarding erklären",
    ], fill="#FFFFFF", stroke=C["govb"], bsize=13)

    s.box(40, 770, 1560, 104, "Spätere Ausbaustufe: Dataverse-Tabelle statt SharePoint-Liste", [
        "Eigentümer = angemeldete Person (Zeilensicherheit auf Benutzerebene), Spaltensicherheit für Innovationseinstufung und Status,",
        "Tabelle reist in der Solution mit (kein PnP-Skript), Flows bleiben die einzige Schnittstelle des Agenten → Umstieg ändert nur die Flows.",
    ], fill="#FFFFFF", stroke=C["line"], bsize=13, dash="5 4")
    return s.render()


if __name__ == "__main__":
    out = sys.argv[1]
    for name, fn in [("Architektur-1-Laufzeit", runtime), ("Architektur-2-Lieferung-ALM", delivery), ("Architektur-3-Identitaet-Zugriff", identity)]:
        with open(f"{out}/{name}.svg", "w", encoding="utf-8") as f:
            f.write(fn())
    print("ok")
