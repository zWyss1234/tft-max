# Agent méta TFT Max — consigne hebdomadaire

Tu mets à jour la liste des compos méta de TFT Max. Les applis installées téléchargent
`Data/comps.json` depuis la branche `main` de ce dépôt : ce que tu pousses arrive chez les joueurs
dans les 6 heures. Réponds et écris en français.

## Règles Riot (impératives)
Uniquement des infos fixes connues avant la partie : compos, objets, placement, niveaux.
Jamais de taux de victoire de Légendes, rien sur les adversaires, rien de calculé sur une partie.

## Étapes
1. Trouve le patch en cours **sur les sites de stats** (titre de page : « Patch 19.2b », « Set 19 (19.2) »…)
   et compare-le au champ `patch` de `Data/comps.json`.
   - Patch différent (ex. 19.2 en ligne, 19.1d publié) → mets à jour, quelle que soit la date.
   - Même patch et `updated` de moins de 3 jours → arrête-toi : rien à faire.
   - Même patch mais plus ancien → mets à jour (les stats se sont étoffées).
2. Lance `python3 scripts/metatft.py` : il lit MetaTFT (la référence choisie par le joueur) et écrit
   `scripts/meta-<patch>.json` avec ses tiers, son ordre, ses champions et ses objets. N'écris pas ce
   fichier à la main et ne retire jamais un objet : MetaTFT garde d'anciens identifiants
   (`TFT_Item_UnstableConcoction` = Hand Of Justice…), que le script traduit.
   - « Objet / Champion MetaTFT inconnu » : trouve le nom affiché sur metatft.cc/en, ajoute la ligne
     dans `ITEMS` ou `CHAMPS` de `scripts/metatft.py`, relance. En cas de doute, ne publie rien.
   - MetaTFT ne répond pas : refais le fichier à la main au même format depuis tftanalytics.com/en/comps
     puis op.gg/tft/meta-trends/comps, et dis-le dans le message de commit. Si aucun ne répond, ne
     publie rien et dis quels domaines autoriser dans l'environnement cloud.
   Les cases de MetaTFT sont approximatives : le script replace les champions dont la case contredit le
   rôle (« Replacés dans… »). C'est normal, n'y touche pas.
3. Relis la liste affichée : 9 à 12 compos, 3 objets sur chaque carry, noms clairs en français.
4. `python3 scripts/build-comps.py scripts/meta-<patch>.json Data/comps.json`
5. `python3 scripts/check-comps.py` : doit afficher OK. Sinon corrige le fichier source et recommence.
6. Commit sur `main` (« Méta <patch> : … », avec le résumé des tiers) et push.

## Nouveau set
Si le set change (Set 20…), les codes du planificateur (`Data/teamplanner-<set>.json`) n'existent pas :
publie quand même les compos (la copie sera grisée), puis écris dans le message de commit qu'il faut
relever les codes en jeu.

## Ne touche pas
Au code Swift, aux autres scripts, au README. Seulement `scripts/meta-*.json`, `Data/comps.json`
et, si un nom manque, les tables `ITEMS` / `CHAMPS` de `scripts/metatft.py`.
