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
2. Relève la méta du patch en cours en croisant au moins deux de ces sites :
   tftanalytics.com/en/comps (le plus gros échantillon), metatft.cc/en, bunnymuffins.lol/meta,
   tft-coaching.com/tier-lists, op.gg/tft/meta-trends/comps.
   Si un site ne répond pas (domaine bloqué, ENOTFOUND), essaie **tous** les autres avant de conclure ;
   si aucun ne répond, utilise WebSearch, et si tu n'as toujours pas deux sources, ne publie rien et dis
   clairement dans ton résumé quels domaines il faut autoriser dans l'environnement cloud.
   Si le patch a moins de 3 jours, les stats sont minces : privilégie les sites éditoriaux (BunnyMuffins,
   TFT Coaching) et garde les compos de la semaine précédente encore valables.
3. Écris `scripts/meta-<patch>.json` en copiant le format de la version précédente :
   - 9 à 12 compos, tiers S / A / B d'après le consensus des sources (moyenne de placement) ;
   - `name` = carry + trait ou style, en français (« Jax reroll », « Kayle Pentakill ») ;
   - 7 à 9 champions (noms anglais exacts de Data Dragon), le premier de `items` est le carry ;
   - 3 objets pour le carry et le tank principal (noms anglais exacts) ;
   - `style` ∈ « Fast 8 », « Slow Roll (5) », « Slow Roll (6) », « Slow Roll (7) » ;
   - `levels` : 2 à 4 repères courts en français tirés des sources ;
   - `updated` = date du jour, `ddragonVersion` = dernière version de
     https://ddragon.leagueoflegends.com/api/versions.json qui contient le set (vérifie un champion du set).
4. `python3 scripts/build-comps.py scripts/meta-<patch>.json Data/comps.json`
5. `python3 scripts/check-comps.py` : doit afficher OK. Sinon corrige le fichier source et recommence.
6. Commit sur `main` (« Méta <patch> : … », avec le résumé des tiers) et push.

## Nouveau set
Si le set change (Set 20…), les codes du planificateur (`Data/teamplanner-<set>.json`) n'existent pas :
publie quand même les compos (la copie sera grisée), puis écris dans le message de commit qu'il faut
relever les codes en jeu.

## Ne touche pas
Au code Swift, aux scripts, au README. Seulement `scripts/meta-*.json` et `Data/comps.json`.
