#!/usr/bin/env python3
"""Prueft das Nora-Paket auf Konsistenz.

Aufruf (aus dem Paketverzeichnis oder mit Pfad):
    python3 tools/pruefe_paket.py [Paketpfad] [--werte werte.json]

--werte: JSON-Datei mit den echten Platzhalterwerten, z. B. {"UNTERNEHMEN": "Contoso", ...}.
Ohne --werte werden die fiktiven Beispielwerte aus 03_Agenten/Nora/Konfigurationswerte.md verwendet.

Prueft:
  1. Kodierung (UTF-8; SKILL.md ohne BOM; PS1 mit BOM)
  2. SKILL.md-Frontmatter (name = Ordnername, Kleinbuchstaben und Bindestriche, description einzeilig, <= 1.024 Zeichen)
  3. Laengen: Anweisungen Nora und Child Agents (inkl. Praeambel) <= 8.000 Zeichen nach Ersetzen der Platzhalter;
     Agentenbeschreibung <= 1.024; Namen der Child Agents <= 42
  4. Platzhalter: nur solche, die in Konfigurationswerte.md definiert sind
  5. Auswahlwerte: Datenmodell = Setup-Skript = Flow-Pruefungen = Testdaten
  6. Interne Spaltennamen: Datenmodell = Setup-Skript = Testdaten
  7. Verweise auf Paketdateien und auf Test-, Spike- und Entscheidungsnummern
  8. Hinweise: Gedankenstriche (Em-Dash) in Texten
  9. Datenhinweis wortgleich in Governance, Generator, beiden Nora-Varianten und Praeambel

Rueckgabewert 1, wenn ein FEHLER gefunden wurde.
"""
import csv
import json
import re
import sys
from pathlib import Path

args = [a for a in sys.argv[1:]]
werte_datei = None
if "--werte" in args:
    i = args.index("--werte")
    werte_datei = Path(args[i + 1])
    del args[i:i + 2]
ROOT = Path(args[0]) if args else Path(__file__).resolve().parent.parent

fehler, warnungen, ok = [], [], []


def F(msg):
    fehler.append(msg)


def W(msg):
    warnungen.append(msg)


def O(msg):
    ok.append(msg)


def lies(p):
    return p.read_text(encoding="utf-8-sig")


AGENTEN = ROOT / "03_Agenten"
DATEN = ROOT / "04_Daten-und-Flows"
SKILLS = sorted((AGENTEN / "Spezialisten").glob("*/SKILL.md"))

# ---------------------------------------------------------------- 1 Kodierung
for p in sorted(ROOT.rglob("*")):
    if p.is_dir() or p.suffix.lower() not in (".md", ".ps1", ".csv", ".py", ".js", ".svg"):
        continue
    b = p.read_bytes()
    try:
        b.decode("utf-8")
    except UnicodeDecodeError:
        F(f"Kodierung: {p.relative_to(ROOT)} ist kein UTF-8")
        continue
    bom = b.startswith(b"\xef\xbb\xbf")
    if p.name == "SKILL.md" and bom:
        F(f"Kodierung: {p.relative_to(ROOT)} hat ein BOM (Skills ohne BOM)")
    if p.suffix.lower() == ".ps1" and not bom:
        F(f"Kodierung: {p.relative_to(ROOT)} ohne BOM (Windows PowerShell liest Umlaute sonst falsch)")
    if p.name == "Testset-Evaluation.csv" and bom:
        W("Kodierung: Testset-Evaluation.csv mit BOM; Import in Copilot Studio pruefen")
O("Kodierung geprueft")

# ---------------------------------------------------------------- Platzhalterwerte
konf = lies(AGENTEN / "Nora" / "Konfigurationswerte.md")
definiert = {}
for zeile in konf.splitlines():
    m = re.match(r"\|\s*`\{\{([A-Z_]+)\}\}`\s*\|[^|]*\|\s*([^|]*)\|", zeile)
    if m:
        bsp = m.group(2).strip().strip("„“`").strip()
        definiert[m.group(1)] = bsp
for extra in re.findall(r"`\{\{([A-Z_]+)\}\}`", konf):
    definiert.setdefault(extra, extra.lower())
if werte_datei:
    definiert.update(json.loads(werte_datei.read_text(encoding="utf-8")))


def ersetze(text):
    return re.sub(r"\{\{([A-Z_]+)\}\}", lambda m: definiert.get(m.group(1), m.group(0)), text)


# ---------------------------------------------------------------- 2 Skills
praeambel = ""
einr = lies(AGENTEN / "Einrichtung-Agent-Tools-Spezialisten.md")
m = re.search(r"### 2\.3 Präambel.*?```\n(.*?)\n```", einr, re.S)
if m:
    praeambel = m.group(1).strip()
else:
    F("Präambel in Einrichtung-Agent-Tools-Spezialisten.md, Abschnitt 2.3, nicht gefunden")

for p in SKILLS:
    t = lies(p)
    rel = p.relative_to(ROOT)
    m = re.match(r"---\n(.*?)\n---\n", t, re.S)
    if not m:
        F(f"{rel}: Frontmatter fehlt")
        continue
    fm = m.group(1)
    name = re.search(r"^name:\s*(.+)$", fm, re.M)
    desc = re.search(r"^description:\s*(.+)$", fm, re.M)
    if not name or name.group(1).strip() != p.parent.name:
        F(f"{rel}: name entspricht nicht dem Ordnernamen")
    elif not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name.group(1).strip()):
        F(f"{rel}: name nur Kleinbuchstaben, Ziffern, Bindestriche")
    if not desc:
        F(f"{rel}: description fehlt")
    else:
        d = desc.group(1).strip().strip('"')
        if len(d) > 1024:
            F(f"{rel}: description {len(d)} Zeichen (> 1.024)")
    if len([z for z in fm.splitlines() if z.strip()]) != 2:
        W(f"{rel}: Frontmatter enthaelt mehr als name und description oder mehrzeilige Werte")
    rumpf = t[m.end():]
    rumpf = re.sub(r"<!--.*?-->", "", rumpf, flags=re.S).strip()
    erste = rumpf.find("#")
    rumpf = rumpf[erste:] if erste >= 0 else rumpf
    gesamt = ersetze(praeambel + "\n\n" + rumpf)
    n = len(gesamt)
    (F if n > 8000 else O)(f"{rel}: Child-Agent-Anweisungen {n} Zeichen inkl. Präambel (Grenze 8.000)")
    if len(rumpf) > 5000 and "PLATZHALTER" in t:
        O(f"{rel}: Platzhalter-Skill mit {len(rumpf)} Zeichen Rumpf; wird durch die aktuelle ECHO-Version ersetzt")
    elif len(rumpf) > 5000:
        W(f"{rel}: Skill-Rumpf {len(rumpf)} Zeichen; für Variante C knapp halten (Richtwert 3.000 bis 5.000)")

# ---------------------------------------------------------------- 3 Laengen Nora
for v in ("S", "C"):
    p = AGENTEN / "Nora" / f"Nora-Anweisungen-Variante-{v}.md"
    n = len(ersetze(lies(p)))
    (F if n > 8000 else O)(f"Nora Variante {v}: {n} Zeichen nach Ersetzen (Grenze 8.000)")

beschr = lies(AGENTEN / "Nora" / "Nora-Beschreibung-und-Starter.md")
m = re.search(r"## 1\. Agentenbeschreibung.*?```\n(.*?)\n```", beschr, re.S)
if m:
    n = len(m.group(1).strip())
    (F if n > 1024 else O)(f"Agentenbeschreibung: {n} Zeichen (Grenze 1.024)")
    ang = re.search(r"hier (\d+)\)", beschr)
    if ang and int(ang.group(1)) != n:
        W(f"Agentenbeschreibung: im Dokument steht {ang.group(1)} Zeichen, tatsaechlich {n}")
else:
    F("Agentenbeschreibung nicht gefunden")

for nm in re.findall(r"^\| (?:SPARK|QWEN|Discovery|ECHO) \| `([^`]+)` \|", einr, re.M):
    (F if len(nm) > 42 else O)(f"Name Child Agent „{nm}“: {len(nm)} Zeichen (Grenze 42)")

# ---------------------------------------------------------------- 9 Datenhinweis wortgleich
hinweis_orte = [ROOT / "08_Governance" / "Datenschutz-Mitbestimmung-KI-VO.md", ROOT / "tools" / "erzeuge_nora_anweisungen.py",
                AGENTEN / "Nora" / "Nora-Anweisungen-Variante-S.md", AGENTEN / "Nora" / "Nora-Anweisungen-Variante-C.md",
                AGENTEN / "Einrichtung-Agent-Tools-Spezialisten.md"]
hinweise = {}
for p in hinweis_orte:
    m = re.search(r"„(Kurz zur Einordnung:.*?Mehr: \{\{DATENSCHUTZ_LINK\}\})“", lies(p), re.S)
    if m:
        hinweise[p.relative_to(ROOT)] = " ".join(m.group(1).split())
    else:
        F(f"Datenhinweis in {p.relative_to(ROOT)} nicht gefunden")
if len(set(hinweise.values())) > 1:
    referenz = hinweise.get(Path("08_Governance/Datenschutz-Mitbestimmung-KI-VO.md"), "")
    for k, v in hinweise.items():
        if v != referenz:
            F(f"Datenhinweis in {k} weicht von 08_Governance Abschnitt 3 ab")
elif hinweise:
    O(f"Datenhinweis wortgleich an {len(hinweise)} Stellen")

# ---------------------------------------------------------------- 4 Platzhalter
texte = [AGENTEN / "Nora" / "Nora-Anweisungen-Variante-S.md", AGENTEN / "Nora" / "Nora-Anweisungen-Variante-C.md",
         AGENTEN / "Nora" / "Nora-Beschreibung-und-Starter.md"] + SKILLS
for p in texte:
    for ph in sorted(set(re.findall(r"\{\{([A-Z_]+)\}\}", lies(p)))):
        if ph not in definiert:
            F(f"Platzhalter {{{{{ph}}}}} in {p.relative_to(ROOT)} ist in Konfigurationswerte.md nicht definiert")
    if "[[" in lies(p):
        F(f"Variantenmarker [[ in {p.relative_to(ROOT)}")
O("Platzhalter geprueft")

# ---------------------------------------------------------------- 5/6 Auswahlwerte und Spalten
dm = lies(DATEN / "Datenmodell.md")
dm_spalten, dm_choice = [], {}
for zeile in dm.splitlines():
    zellen = [z.strip() for z in zeile.strip().strip("|").split("|")]
    if len(zellen) >= 6 and re.fullmatch(r"`[A-Za-z]+`", zellen[1]):
        name = zellen[1].strip("`")
        if name not in dm_spalten:
            dm_spalten.append(name)
        if zellen[2] == "Auswahl":
            dm_choice[name] = set(re.findall(r"`([^`]+)`", zellen[5]))

ps = lies(DATEN / "Innovations-Pipeline-Setup.ps1")
ps_spalten = re.findall(r'Add-FieldXmlIfMissing "([A-Za-z]+)"', ps)
ps_choice = {m.group(1): set(re.findall(r'"([^"]+)"', m.group(2)))
             for m in re.finditer(r'Get-ChoiceXml "([A-Za-z]+)" "[^"]*" @\(([^)]*)\)', ps)}

fs = lies(DATEN / "Flow-Spezifikation.md")
fl_map = {"KIBezug_ok": "KIBezug", "Typ_ok": "Typ", "Quelle_ok": "Quelle", "Klasse_ok": "Umsetzungsklasse",
          "Nutzen_ok": "Nutzenindikation", "Empfehlung_ok": "Empfehlung"}
fl_choice = {}
for m in re.finditer(r"^(\w+_ok)\s*=.*?createArray\(([^)]*)\)", fs, re.M):
    if m.group(1) in fl_map:
        fl_choice[fl_map[m.group(1)]] = set(re.findall(r"'([^']+)'", m.group(2)))

td = DATEN / "Testdaten-Innovations-Pipeline.csv"
td_spalten, td_rows = [], []
if td.exists():
    with td.open(encoding="utf-8-sig", newline="") as f:
        r = csv.DictReader(f, delimiter=";")
        td_spalten = r.fieldnames or []
        td_rows = list(r)

for feld, werte in dm_choice.items():
    if feld in ps_choice and ps_choice[feld] != werte:
        F(f"Auswahlwerte {feld}: Datenmodell {sorted(werte)} ≠ Setup-Skript {sorted(ps_choice[feld])}")
    if feld not in ps_choice:
        F(f"Auswahlwerte {feld}: im Setup-Skript nicht als Auswahl angelegt")
    if feld in fl_choice and fl_choice[feld] != werte:
        F(f"Auswahlwerte {feld}: Datenmodell ≠ Flow-Spezifikation {sorted(fl_choice[feld])}")
    for i, row in enumerate(td_rows, 2):
        v = row.get(feld, "")
        if v and v not in werte:
            F(f"Testdaten Zeile {i}: {feld} = „{v}“ ist kein gültiger Wert")
for feld in fl_choice:
    if feld not in dm_choice:
        F(f"Flow-Spezifikation prueft {feld}, das im Datenmodell keine Auswahl ist")
O(f"Auswahlwerte geprueft ({len(dm_choice)} Auswahlspalten)")

if "Title" in dm_spalten:
    dm_ohne_title = [s for s in dm_spalten if s != "Title"]
else:
    dm_ohne_title = dm_spalten
    F("Datenmodell: Spalte Title nicht gefunden")
if set(dm_ohne_title) != set(ps_spalten):
    F(f"Spalten Datenmodell ≠ Setup-Skript: nur Datenmodell {sorted(set(dm_ohne_title) - set(ps_spalten))}, "
      f"nur Skript {sorted(set(ps_spalten) - set(dm_ohne_title))}")
if td_spalten and set(td_spalten) != set(dm_spalten):
    F(f"Spalten Testdaten ≠ Datenmodell: {sorted(set(td_spalten) ^ set(dm_spalten))}")
O(f"Spalten geprueft ({len(dm_spalten)} Spalten)")

# Schnittstellenvertrag: Feldnamen im Datensatz muessen Spalten oder EintragID/Titel sein
sv = lies(AGENTEN / "Schnittstellenvertrag.md")
block = re.search(r"### 3\.1 Datensatz-Block.*?```\n(.*?)\n```", sv, re.S)
if block:
    for zeile in block.group(1).splitlines():
        mm = re.match(r"([A-Za-z]+):", zeile)
        if mm and mm.group(1) not in set(dm_spalten) | {"EintragID", "Titel"}:
            F(f"Schnittstellenvertrag: Datensatzfeld {mm.group(1)} ist keine Spalte des Datenmodells")
    O("Datensatzfelder geprueft")
else:
    W("Datensatz-Block im Schnittstellenvertrag nicht gefunden")

# ---------------------------------------------------------------- 7 Verweise
alle_md = sorted(ROOT.rglob("*.md"))
gesamt_text = {p: lies(p) for p in alle_md}
for p, t in gesamt_text.items():
    for ref in set(re.findall(r"`((?:0\d_[^`/]+|tools)/[^`\s]+?\.(?:md|ps1|csv|xlsx|docx|py|png|svg))`", t)):
        if "*" in ref or "<" in ref:
            continue
        if not (ROOT / ref).exists():
            F(f"Verweis in {p.relative_to(ROOT)} auf fehlende Datei {ref}")

definiert_ids = set()
for name in ("07_Test-und-Abnahme/Testfaelle.md", "03_Agenten/Gespraechsleitfaden.md", "04_Daten-und-Flows/Flow-Spezifikation.md"):
    tt = gesamt_text.get(ROOT / name, "")
    definiert_ids |= set(re.findall(r"^\| ((?:R|D|W|G|SI|FL|K|A)-\d\d) \|", tt, re.M))
for p, t in gesamt_text.items():
    for tid in set(re.findall(r"\b((?:R|D|W|G|SI|FL|K)-\d\d)\b", t)):
        if tid not in definiert_ids:
            F(f"Testfall {tid} in {p.relative_to(ROOT)} ist nirgends definiert")

reg = gesamt_text.get(ROOT / "01_Auftrag/Entscheidungsregister.md", "")
e_ids = set(re.findall(r"^\| (E-\d\d) \|", reg, re.M))
spike = gesamt_text.get(ROOT / "01_Auftrag/Machbarkeits-Spike.md", "")
s_ids = set(re.findall(r"^\| ([SCX]-\d) \|", spike, re.M))
for p, t in gesamt_text.items():
    for e in set(re.findall(r"\bE-\d\d\b", t)):
        if e not in e_ids:
            F(f"Entscheidung {e} in {p.relative_to(ROOT)} fehlt im Entscheidungsregister")
    for s in set(re.findall(r"(?:Spike|Prüfpunkt|Spike-Prüfpunkt)[^.|\n]{0,12}?\b([SCX]-\d)\b", t)) | set(re.findall(r"\(([SCX]-\d)(?:[,)]| und)", t)):
        if s not in s_ids:
            F(f"Spike-Prüfpunkt {s} in {p.relative_to(ROOT)} fehlt im Machbarkeits-Spike")
O("Verweise geprueft")

# ---------------------------------------------------------------- 8 Hinweise
for p, t in gesamt_text.items():
    n = t.count("—")
    if n:
        W(f"{p.relative_to(ROOT)}: {n} Gedankenstrich(e) (Em-Dash)")

# ---------------------------------------------------------------- Ausgabe
for m in ok:
    print("OK      ", m)
for m in warnungen:
    print("HINWEIS ", m)
for m in fehler:
    print("FEHLER  ", m)
print(f"\n{len(fehler)} Fehler, {len(warnungen)} Hinweise")
sys.exit(1 if fehler else 0)
