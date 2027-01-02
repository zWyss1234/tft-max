#!/usr/bin/env python3
"""Convertit le classement MetaTFT en fichier source scripts/meta-<patch>.json.

Reprend tiers, ordre (place moyenne), champions, cases, objets, début de partie et carrousel tels que la page metatft.cc/en
les affiche par défaut (toutes régions). Garde les compos S / A / B jouées dans au moins 1 %
des parties, 12 au maximum. S'arrête avec une erreur plutôt que de perdre un objet ou un champion.

Usage : python3 scripts/metatft.py            -> écrit scripts/meta-<patch>.json
        puis build-comps.py et check-comps.py (voir docs/agent-meta.md)
"""
import datetime, json, os, re, sys, urllib.request

API = "https://metatft.cc/api/tft/comps?region=GLOBAL&tier=AUTO&lang=en"
DD = "https://ddragon.leagueoflegends.com"
MIN_PICK, MAX_COMPS = 1.0, 12

# MetaTFT garde d'anciens identifiants d'objets : nom affiché sur le site (relevé le 30/12/2026).
ITEMS = {
    "UnstableConcoction": "Hand Of Justice", "GuardianAngel": "Edge of Night",
    "Leviathan": "Nashor's Tooth", "SpectralGauntlet": "Evenshroud", "Redemption": "Spirit Visage",
    "RapidFireCannon": "Red Buff", "StatikkShiv": "Void Staff", "PowerGauntlet": "Striker's Flail",
    "RunaansHurricane": "Kraken's Fury", "FrozenHeart": "Protector's Vow", "RedBuff": "Sunfire Cape",
    "MadredsBloodrazor": "Giant Slayer", "DA_Prodigy19_Emblem": "Prodigy Emblem",
}
CHAMPS = {"DA_SeraphineIndie19": "Seraphine", "DA_Akali_TrueDamage19": "Akali True Damage",
          "DA_AkaliKDA19": "Akali KDA"}
STYLES = {"Slow Roll 5": "Slow Roll (5)", "Slow Roll 6": "Slow Roll (6)", "Slow Roll 7": "Slow Roll (7)",
          "Fast 8": "Fast 8", "Fast 9": "Fast 8"}


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def levels(comp, three):
    """« Cấp 4 @ 2-3 » (guide vietnamien) -> repères de niveau en français."""
    steps = re.findall(r"Cấp (\d+) @ (\d-\d)", " ".join(comp.get("guide") or []))
    out = []
    if steps:
        for part in (steps[:3], steps[3:]):
            if part:
                out.append(", ".join(f"niv. {n} au {s}" for n, s in part).capitalize())
    if three:
        out.append("3 étoiles : " + ", ".join(three))
    if comp["playstyle"] == "Fast 9":
        out.append("Vise le niv. 9 pour compléter la compo")
    return out


def roles(setnum):
    """Rôle et portée de chaque champion (données du jeu, via CommunityDragon)."""
    data = get("https://raw.communitydragon.org/latest/cdragon/tft/en_us.json")
    return {c["apiName"]: (c.get("role") or "", c["stats"].get("range") or 1)
            for s in data["setData"] if s["number"] == setnum for c in s["champions"]}


def cells(units, role):
    """Case de chaque champion : celle de MetaTFT, sauf si elle contredit son rôle.

    Les parties publiées par Riot ne contiennent pas les positions : celles de MetaTFT sont
    approximatives, et un remplaçant y hérite de la case du champion remplacé (K'Santé, tank,
    à la place de Graves au fond). Rangs acceptés : tank 1-2, mêlée 1-3, distance 3-4.
    Un champion mal placé va sur la case libre la plus proche de sa colonne.
    """
    pos = {n: (u["row"] + 1, u["col"] + 1) for n, u in units.items()
           if u.get("row") is not None and u.get("col") is not None}
    ok = len(pos) == len(units) == len(set(pos.values()))
    if not ok or not all(1 <= r <= 4 and 1 <= c <= 7 for r, c in pos.values()):
        return {}, []  # build-comps.py calcule alors un placement indicatif
    moves = []
    for n, u in units.items():
        kind, reach = role.get(u["champId"].replace("SeraphineIndie19", "Seraphine19_Indie"), ("", 0))
        if not reach:
            sys.exit(f"Rôle inconnu pour {n} ({u['champId']})")
        if "Tank" in kind:
            good, prefer = (1, 2), (1, 2)
        elif reach <= 2:
            good, prefer = (1, 2, 3), (3, 2) if u["items"] else (2, 1)
        else:
            good, prefer = (3, 4), (4, 3)
        row, col = pos[n]
        if row not in good:
            taken = set(pos.values())
            pos[n] = next((r, c) for r in prefer
                          for c in sorted(range(1, 8), key=lambda c: abs(c - col)) if (r, c) not in taken)
            moves.append(f"{n} {row},{col} -> {pos[n][0]},{pos[n][1]}")
    return {n: list(p) for n, p in pos.items()}, moves


def main():
    data = get(API)
    patch = re.search(r"\d+\.\d+[a-z]?", data["sync"]["patchLabel"]).group()
    setnum = data["sync"]["setNumber"]
    version = get(f"{DD}/api/versions.json")[0]
    dd = lambda lang, kind: get(f"{DD}/cdn/{version}/data/{lang}/tft-{kind}.json")["data"]
    champ_en, champ_fr = dd("en_US", "champion"), dd("fr_FR", "champion")
    item_en = dd("en_US", "item")
    item_names = {v["name"] for v in item_en.values()}
    squash = {re.sub(r"\W", "", n).lower(): n for n in item_names}
    tr_en, tr_fr = dd("en_US", "trait"), dd("fr_FR", "trait")
    traits = {v["name"]: tr_fr[k]["name"] for k, v in tr_en.items() if str(setnum) in k}

    def item(i):
        if i in item_en:
            return item_en[i]["name"]
        short = i.removeprefix("TFT_Item_")
        name = ITEMS.get(short) or squash.get(short.lower())
        if name not in item_names:
            sys.exit(f"Objet MetaTFT inconnu : {i}. Ajoute-le à ITEMS avec le nom affiché sur metatft.cc.")
        return name

    def champ(i, table=champ_en):
        if table is champ_en and i in CHAMPS:
            return CHAMPS[i]
        i = i.replace("SeraphineIndie19", "Seraphine19_Indie")
        if i not in table:
            sys.exit(f"Champion MetaTFT inconnu : {i}. Ajoute-le à CHAMPS.")
        return table[i]["name"]

    ranked = [c for c in data["comps"] if c["tier"][0] in "SAB" and c["pickRate"] >= MIN_PICK and c.get("units")]
    ranked.sort(key=lambda c: ("SAB".index(c["tier"][0]), c["avgPlace"]))
    role = roles(setnum)
    out, names = [], set()
    for c in ranked[:MAX_COMPS]:
        units = {champ(u["champId"]): u for u in c["units"]}
        lead = c["subtitleEn"].split(":")[-1].split(",")[0].strip()
        carry = next((n for n in units if n == lead or n.startswith(lead + " ")), None)
        if not carry or not units[carry]["items"]:
            sys.exit(f"Carry introuvable pour {c['nameEn']} ({c['subtitleEn']})")
        order = [carry] + [n for n in units if n != carry]
        tr = sorted((t for t in traits if t in c["nameEn"]), key=c["nameEn"].index)
        reroll = c["playstyle"].startswith("Slow")
        name = f"{lead} reroll" if reroll else f"{lead} {traits[tr[-1]] if tr else ''}".strip()
        if name in names:
            name = f"{name} ({len(names) + 1})"
        names.add(name)
        three = [champ(units[n]["champId"], champ_fr) for n in order if units[n].get("stars") == 3]
        pos, moves = cells(units, role)
        if moves:
            print(f"Replacés dans {name} : " + " ; ".join(moves))
        out.append({"tier": c["tier"][0], "name": name, "traits": tr, "style": STYLES[c["playstyle"]],
                    "champions": order,
                    "items": {n: [item(i) for i in units[n]["items"]][:3] for n in order if units[n]["items"]},
                    "levels": levels(c, three),
                    # MetaTFT compte à partir de 0, rang 0 devant, rangs impairs décalés à droite (vérifié le 02/01/2027).
                    "positions": pos,
                    "note": "Placement de départ, à adapter à tes adversaires.",
                    "early": [champ(i) for i in c.get("earlyUnits") or []],
                    "carousel": [item(i) for i in c.get("carouselPriority") or []]})
    today = datetime.date.today().isoformat()
    meta = {"set": setnum, "patch": patch, "updated": today, "ddragonVersion": version,
            "source": f"Classement MetaTFT (metatft.cc), patch {patch}, toutes régions, relevé le {today} : "
                      "tiers, ordre (place moyenne), champions, cases, objets, début et carrousel tels que MetaTFT les donne ; "
                      "compos jouées à moins de 1 % écartées.",
            "comps": out}
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), f"meta-{patch}.json")
    with open(path, "w") as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(f"{len(out)} compos écrites dans scripts/meta-{patch}.json")
    for c in out:
        print(c["tier"], c["name"], "|", ", ".join(c["champions"]), "|", c["items"], "|", c["levels"])


main()
