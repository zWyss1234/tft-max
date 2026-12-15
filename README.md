# TFT Max

Compagnon Mac pour Teamfight Tactics : un panneau flottant au-dessus du jeu, avec les compos méta du patch, l'itémisation de chaque champion, le placement et le plan de jeu.

**Conforme aux règles Riot** : guide fixe préparé avant la partie, aucune lecture du jeu, aucune saisie de l'état de partie, rien sur les adversaires. Détails : note Obsidian `Projets/TFT Max/TFT Max – Conformité Riot`.

## Utiliser
- Lancer `~/Applications/TFT Max.app` (icône grille dans la barre de menus, pas d'icône dans le Dock).
- **⌃⌥T** : afficher / cacher le panneau (ou le bouton œil barré).
- **⌃⌥M** : mode mini, une petite barre avec la compo suivie (dernière ouverte), son carry et ses 3 objets. Double-clic ou ⌃⌥M pour regrandir.
- **Copier pour TFT** (fiche, liste ou barre mini, ⇧⌘C dans une fiche) : code du planificateur d'équipe ; collé dans TFT (⌘V), les champions sont surlignés dans le shop.
- Filtres rapides : Toutes / Reroll / Niveau 8.
- Échap : revenir à la liste.
- Menu de la barre : recharger les compos, mettre à jour les données Riot, ouvrir `comps.json`, quitter.

## Mettre à jour les compos (chaque patch)
1. Modifier `scripts/meta-<patch>.json` (noms anglais des tier lists).
2. `python3 scripts/build-comps.py scripts/meta-<patch>.json Data/comps.json`
3. Dans TFT Max : « Recharger les compos ».

On peut aussi éditer `Data/comps.json` directement (identifiants Data Dragon).

## Développer
- Tests : `swift test`
- Construire et installer : `scripts/build-app.sh`
- Capture de vérification : `TFTMAX_OPEN=c1 TFTMAX_SNAPSHOT=/tmp/x.png .build/release/TFTMax`

Sources : Data Dragon (noms FR, icônes), tier lists publiques lues à la main (voir `source` dans `Data/comps.json`).

## Partager avec un ami (Mac à puce Apple, macOS 14+)
```
./scripts/package.sh
```
Donne `dist/TFT Max.zip` (appli + `Lis-moi.txt` : installation, premier lancement, raccourcis).

## Mise à jour automatique des compos
Un agent cloud met à jour `Data/comps.json` chaque jeudi (consigne : `docs/agent-meta.md`, contrôle : `scripts/check-comps.py`).
L'appli télécharge la liste depuis GitHub au lancement puis toutes les 6 heures, et garde la plus récente.
