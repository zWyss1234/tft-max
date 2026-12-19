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
2. Relève la méta du patch en cours **sur MetaTFT** : c'est la référence choisie par le joueur.
   Page : https://www.metatft.cc/en/comps (ou https://metatft.cc/en). Prends le classement
   toutes régions (« Global ») et Gold+ si la page te laisse choisir ; sinon ce qu'elle affiche.
   Ignore la section « Offbeat comps » (compos marginales du serveur chinois).
   Tu reprends de MetaTFT, sans les modifier : le tier (S/A/B…), l'ordre (place moyenne),
   les champions (Core puis Swappable) et les objets affichés sous chaque champion.
   Seulement si MetaTFT ne répond pas (domaine bloqué, page vide) : essaie
   tftanalytics.com/en/comps puis op.gg/tft/meta-trends/comps, et dis-le dans le message de commit.
   Si aucun ne répond, ne publie rien et dis quels domaines autoriser dans l'environnement cloud.
3. Écris `scripts/meta-<patch>.json` en copiant le format de la version précédente :
   - les 9 à 12 premières compos de MetaTFT, dans son ordre, avec ses tiers (garde S, A et B ;
     laisse C et D de côté, sauf s'il en faut pour arriver à 9) ;
   - `name` = carry + trait ou style, en français (« Jax reroll », « Kayle Pentakill ») ;
   - 7 à 9 champions (noms anglais exacts de Data Dragon), le premier de `items` est le carry ;
   - les objets de MetaTFT (3 max) pour le carry, le tank principal et un 2e porteur s'il y en a
     (noms anglais exacts ; laisse de côté emblèmes et objets que check-comps refuse) ;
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
