"""The table of the settings: every page once, in both languages, with a drawing and a colour that are there."""
import json
import pathlib
import re
import sys

settings = pathlib.Path(sys.argv[1])
table = json.loads((settings / "data/table.json").read_text(encoding="utf-8"))
glyphs = set(re.findall(r'^    "([a-z0-9-]+)": \{', (settings / "qml/Glyphs.js").read_text(encoding="utf-8"), re.M))
colours = set(re.findall(r'(\w+): "#[0-9a-f]{6}"', (settings / "qml/Glyph.qml").read_text(encoding="utf-8"))) | {"grey"}
wrong, seen = [], set()


def look(entry):
    name = entry["id"]
    if entry["glyph"] not in glyphs:
        wrong.append(f"{name}: there is no drawing {entry['glyph']}")
    if entry["colour"] not in colours:
        wrong.append(f"{name}: there is no colour {entry['colour']}")
    for key in ("tr", "en", "atr", "aen"):
        text = entry.get(key, "")
        if not text or "!" in text or "lütfen" in text.lower() or "please" in text.lower() or len(text) > 60:
            wrong.append(f"{name}: {key} is missing, too long or not how Hale speaks: {text}")


for area in table["areas"] + [table["rest"]]:
    look(area)
    for page in area.get("pages", []):
        look(page)
        if page["id"] in seen:
            wrong.append(f"{page['id']} is there twice")
        seen.add(page["id"])
for name in table["often"] + list(table["instead"].values()):
    if name not in seen:
        wrong.append(f"{name} leads nowhere")
if seen & set(table["instead"]):
    wrong.append(f"led elsewhere and in an area: {seen & set(table['instead'])}")
if wrong:
    sys.exit("\n".join(wrong))
print(f"the table of the settings: {len(seen)} pages, fine")
