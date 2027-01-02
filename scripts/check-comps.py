#!/usr/bin/env python3
"""Vérifie Data/comps.json avant publication (l'appli de chacun le télécharge depuis GitHub).

Erreurs (code de sortie 1) : structure cassée, champion ou objet inconnu de Data Dragon,
placement hors plateau ou en double, plus de 3 objets, pas exactement un carry.
Avertissements : champion sans code du planificateur (le bouton « Copier pour TFT » sera grisé).

Usage : python3 scripts/check-comps.py [Data/comps.json]
"""
import datetime
import json
import sys
import urllib.request

DD = "https://ddragon.leagueoflegends.com/cdn/{v}/data/en_US/{k}.json"


def dd(v, k):
    with urllib.request.urlopen(DD.format(v=v, k=k)) as r:
        return json.load(r)["data"]


def main(path):
    f = json.load(open(path))
    errors, warnings = [], []
    for k in ("set", "patch", "updated", "ddragonVersion", "comps"):
        if k not in f:
            errors.append(f"champ manquant : {k}")
    if errors:
        return report(errors, warnings)
    try:
        datetime.date.fromisoformat(f["updated"])
    except ValueError:
        errors.append(f"« updated » doit être une date AAAA-MM-JJ : {f['updated']!r}")
    champs = dd(f["ddragonVersion"], "tft-champion")
    items = dd(f["ddragonVersion"], "tft-item")
    codes = f.get("teamPlannerCodes") or {}
    if not 6 <= len(f["comps"]) <= 15:
        errors.append(f"{len(f['comps'])} compos : il en faut entre 6 et 15")
    ids = set()
    for c in f["comps"]:
        n = c.get("name", "?")
        if c.get("id") in ids:
            errors.append(f"{n} : id en double {c.get('id')}")
        ids.add(c.get("id"))
        if c.get("tier") not in ("S", "A", "B", "C"):
            errors.append(f"{n} : tier invalide {c.get('tier')!r}")
        units = c.get("units", [])
        if not 5 <= len(units) <= 10:
            errors.append(f"{n} : {len(units)} champions")
        if sum(u.get("carry", False) for u in units) != 1:
            errors.append(f"{n} : il faut exactement un carry")
        seen = set()
        for u in units:
            ch = u["champion"]
            if ch not in champs:
                errors.append(f"{n} : champion inconnu {ch}")
            if len(u.get("items", [])) > 3:
                errors.append(f"{n} : plus de 3 objets sur {ch}")
            for it in u.get("items", []):
                if it not in items:
                    errors.append(f"{n} : objet inconnu {it}")
            r, col = u.get("row"), u.get("col")
            if r is not None:
                if not (1 <= r <= 4 and 1 <= col <= 7):
                    errors.append(f"{n} : {ch} hors du plateau ({r},{col})")
                if (r, col) in seen:
                    errors.append(f"{n} : deux champions sur la case ({r},{col})")
                seen.add((r, col))
            else:
                errors.append(f"{n} : {ch} n'a pas de case")
            if ch not in codes:
                warnings.append(f"{n} : pas de code du planificateur pour {ch}")
        for ch in c.get("early", []):
            if ch not in champs:
                errors.append(f"{n} : champion de début inconnu {ch}")
        for it in c.get("carousel", []):
            if it not in items or "Component" not in it:
                errors.append(f"{n} : composant de carrousel inconnu {it}")
        if not c.get("early") or not c.get("carousel"):
            warnings.append(f"{n} : début de partie ou carrousel absent")
    return report(errors, warnings)


def report(errors, warnings):
    for w in sorted(set(warnings)):
        print("Avertissement :", w)
    for e in errors:
        print("ERREUR :", e)
    print("OK" if not errors else f"{len(errors)} erreur(s) : ne pas publier.")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else "Data/comps.json"))
