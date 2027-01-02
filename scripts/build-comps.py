#!/usr/bin/env python3
"""Construit Data/comps.json à partir d'un fichier source en anglais (scripts/meta-<patch>.json).

- Noms anglais des champions / objets / traits -> identifiants Data Dragon (en_US), noms de compo traduits (fr_FR).
- Ajoute un placement indicatif (tanks devant, carry dans un coin) et des repères de niveau selon le style.

Usage : python3 scripts/build-comps.py scripts/meta-19.1.json Data/comps.json
"""
import json
import os
import sys
import urllib.request

DD = "https://ddragon.leagueoflegends.com/cdn/{v}/data/{l}/{k}.json"

# Champions au corps à corps (placement indicatif). À ajuster si besoin.
MELEE = {
    "Olaf", "Taric", "Yorick", "Zac", "Pyke", "Nasus", "Galio", "K'Sante", "Thresh", "Vladimir",
    "Jax", "Leona", "Vi", "Lillia", "Kayn", "Camille", "Amumu", "Briar", "Viego", "Yasuo", "Yone",
    "Kobuko", "Garen", "Gragas", "Ekko", "Evelynn", "Akali KDA", "Annie", "Kennen", "Nidalee",
    "Sett", "Wukong", "Illaoi", "Braum", "Rell", "Mordekaiser", "Renekton", "Shyvana", "Dr. Mundo",
    "Lee Sin", "Qiyana", "Akali True Damage", "Katarina", "Gwen", "Alistar", "Rakan", "Locke", "Swain", "Nunu & Willump",
}
TANK_ITEMS = {"Gargoyle Stoneplate", "Sunfire Cape", "Warmog's Armor", "Spirit Visage", "Crownguard"}

STYLES = {
    "Fast 8": ("Niveau 8 rapide", ["Niv. 4 au 2-1", "Niv. 5 au 2-5", "Niv. 6 au 3-2", "Niv. 7 au 3-5",
                                   "Niv. 8 au 4-1 ou 4-2, puis roll pour les 4 PO"]),
    "Slow Roll (5)": ("Reroll niveau 5", ["Niv. 5 au 2-5", "Roll au-dessus de 50 PO jusqu'aux 3 étoiles de tes 1 PO",
                                          "Puis niv. 6, 7 et 8 en gardant 50 PO"]),
    "Slow Roll (6)": ("Reroll niveau 6", ["Niv. 5 au 2-5", "Niv. 6 au 3-1",
                                          "Roll au-dessus de 50 PO jusqu'aux 3 étoiles de tes 2 PO", "Puis niv. 7-8"]),
    "Slow Roll (7)": ("Reroll niveau 7", ["Niv. 6 au 3-2", "Niv. 7 au 4-1",
                                          "Roll au-dessus de 50 PO jusqu'aux 3 étoiles de tes 3 PO", "Puis niv. 8"]),
}


TP_PATH = "plugins/rcp-be-lol-game-data/global/default/v1/tftchampions-teamplanner.json"
TP_URLS = [f"https://raw.communitydragon.org/{b}/{TP_PATH}" for b in ("latest", "pbe")]
CLIENT_WADS = [
    "/Applications/League of Legends.app/Contents/LoL/Plugins/rcp-be-lol-game-data/default-assets.wad",
    "/Applications/League of Legends.app/Contents/LoL/Plugins/rcp-be-lol-game-data/default-assets2.wad",
]


def team_planner_codes(setnum):
    """Codes du planificateur d'équipe {id champion: code}. CommunityDragon, sinon les fichiers du client installé
    (lecture seule). Vide tant que Riot ne les a pas publiés pour ce set."""
    key = f"TFTSet{setnum}"
    sources = []
    for url in TP_URLS:
        try:
            with urllib.request.urlopen(url) as r:
                sources.append((url, json.load(r)))
        except Exception:
            pass
    try:
        sys.path.insert(0, os.path.dirname(__file__))
        import wad
        for w in CLIENT_WADS:
            if os.path.exists(w):
                raw = wad.find(w, TP_PATH)
                if raw:
                    sources.append((w, json.loads(raw)))
                    break
    except Exception as e:
        print(f"(client non lu : {e})")
    for where, data in sources:
        if key in data:
            print(f"Codes du planificateur trouvés : {where}")
            return {c["character_id"]: c["team_planner_code"] for c in data[key]}
    # Codes relevés à la main depuis le jeu (Data/teamplanner-<set>.json).
    manual = os.path.join(os.path.dirname(__file__), "..", "Data", f"teamplanner-{setnum}.json")
    if os.path.exists(manual):
        data = {k: v for k, v in json.load(open(manual)).items() if not k.startswith("_")}
        print(f"Codes du planificateur relevés à la main : {len(data)}")
        return data
    print(f"Pas encore de codes du planificateur pour {key} : bouton « Copier pour TFT » désactivé.")
    return {}


def fetch(v, l, k):
    with urllib.request.urlopen(DD.format(v=v, l=l, k=k)) as r:
        return json.load(r)["data"]


def by_name(data, setnum=None):
    out = {}
    for k, v in data.items():
        if setnum and str(setnum) not in k:
            continue
        out.setdefault(v["name"], k)
    return out


def place(champs, items, carry):
    """Placement indicatif sur 4 rangs x 7 colonnes."""
    front = [c for c in champs if c in MELEE or set(items.get(c, [])) & TANK_ITEMS]
    back = [c for c in champs if c not in front]
    if carry in back:  # carry dans le coin arrière gauche
        back.remove(carry)
        back.insert(0, carry)
    pos = {}
    front_cols = [4, 3, 5, 2, 6, 1, 7]
    for i, c in enumerate(front):
        row = 1 if i < 5 else 2
        pos[c] = (row, front_cols[i % 7])
    back_cols = [1, 2, 7, 3, 6, 4, 5]
    for i, c in enumerate(back):
        pos[c] = (4 if i < 7 else 3, back_cols[i % 7])
    return pos


def main(src, dst):
    meta = json.load(open(src))
    v = meta["ddragonVersion"]
    s = meta["set"]
    ch_en = fetch(v, "en_US", "tft-champion")
    it_en = by_name(fetch(v, "en_US", "tft-item"))
    tr_en = fetch(v, "en_US", "tft-trait")
    tr_fr = fetch(v, "fr_FR", "tft-trait")
    champ_ids = by_name(ch_en, s)
    champ_ids["Akali KDA"] = next(k for k in ch_en if "AkaliKDA" in k)
    champ_ids["Akali True Damage"] = next(k for k in ch_en if "Akali_TrueDamage" in k)
    trait_fr = {}
    for k, t in tr_en.items():
        if str(s) in k and "Unique" not in k and k in tr_fr:
            trait_fr.setdefault(t["name"], tr_fr[k]["name"])

    comps = []
    for i, c in enumerate(meta["comps"]):
        names = [trait_fr[t] for t in c["traits"]]
        name = c.get("name") or " · ".join(names)
        if c.get("namePrefix"):
            name = f"{c['namePrefix']} {name}"
        items = c["items"]
        carry = next(iter(items))
        pos = c.get("positions") or place(c["champions"], items, carry)
        note = ("" if c.get("positions") else
                "Placement indicatif : tanks devant, carry dans un coin.")
        units = []
        for champ in c["champions"]:
            r, col = pos[champ]
            units.append({
                "champion": champ_ids[champ],
                "items": [it_en[x] for x in items.get(champ, [])],
                "carry": champ == carry,
                "row": r, "col": col,
            })
        label, levels = STYLES[c["style"]]
        levels = c.get("levels", levels)
        comps.append({
            "id": f"c{i+1}", "name": name, "tier": c["tier"], "style": label, "levels": levels,
            "units": units, "augments": c.get("augments", []),
            "note": c.get("note", note),
            "traits": names,
            "early": [champ_ids[x] for x in c.get("early", [])],
            "carousel": [it_en[x] for x in c.get("carousel", [])],
        })

    out = {k: meta[k] for k in ("set", "patch", "updated", "ddragonVersion")}
    out["source"] = meta.get("source", "")
    out["comps"] = comps
    codes = team_planner_codes(s)
    used = {u["champion"] for c in comps for u in c["units"]}
    if codes:
        missing = sorted(used - set(codes))
        if missing:
            print("Sans code :", ", ".join(missing))
        out["teamPlannerCodes"] = {k: codes[k] for k in sorted(used) if k in codes}
    with open(dst, "w") as f:
        json.dump(out, f, ensure_ascii=False, indent=2)
    print(f"{len(comps)} compos écrites dans {dst}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
