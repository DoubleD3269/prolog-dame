# prolog-dame
Projet ALIA 4IF (Hexanôme 14) - Jeu de dames international (10 x 10) en Prolog

## Lancer une partie

```text
swipl dame.pl
?- run.
```

- `Number of human players?` : `0` (ordinateur contre ordinateur), `1` (contre l'ordinateur, on choisit `X` ou `O`) ou `2`.
- `Computer level?` : pour chaque ordinateur, `1` (facile), `2` (moyen) ou `3` (difficile) ; voir [Niveaux de l'ordinateur](#niveaux-de-lordinateur).
- À chaque tour : `pick a pawn :` puis la case de la pièce (ex. `d4`), `move?` puis la case d'arrivée (ex. `e5`).
- Pendant une rafle, le jeu redemande `move?` tant que la même pièce peut encore prendre.
- Le joueur 1 joue les `x` (en bas) et commence ; le joueur 2 joue les `o` (en haut). Les dames sont affichées `X` et `O`.
- `Ctrl-D` (fin de saisie) interrompt la partie proprement et revient au prompt `?-` (exception `fin_saisie` levée par `read_input` et rattrapée par `run`).

## Règles implémentées

### Plateau

- Grille de **10 x 10** ; seules les cases foncées sont jouables (les cases `///` ne le sont pas).
- **20 pions** par joueur, sur les quatre premières rangées de chaque camp ; deux rangées vides au centre.

```text
  a   b   c   d   e   f   g   h   i   j
+---+---+---+---+---+---+---+---+---+---+
|///| o |///| o |///| o |///| o |///| o | 10
+---+---+---+---+---+---+---+---+---+---+
| o |///| o |///| o |///| o |///| o |///| 9
+---+---+---+---+---+---+---+---+---+---+
|///| o |///| o |///| o |///| o |///| o | 8
+---+---+---+---+---+---+---+---+---+---+
| o |///| o |///| o |///| o |///| o |///| 7
+---+---+---+---+---+---+---+---+---+---+
|///|   |///|   |///|   |///|   |///|   | 6
+---+---+---+---+---+---+---+---+---+---+
|   |///|   |///|   |///|   |///|   |///| 5
+---+---+---+---+---+---+---+---+---+---+
|///| x |///| x |///| x |///| x |///| x | 4
+---+---+---+---+---+---+---+---+---+---+
| x |///| x |///| x |///| x |///| x |///| 3
+---+---+---+---+---+---+---+---+---+---+
|///| x |///| x |///| x |///| x |///| x | 2
+---+---+---+---+---+---+---+---+---+---+
| x |///| x |///| x |///| x |///| x |///| 1
+---+---+---+---+---+---+---+---+---+---+
  a   b   c   d   e   f   g   h   i   j
```

### Pions

- **Déplacement** : une case en diagonale, **vers l'avant uniquement**, vers une case libre.
- **Prise** : saut par-dessus une pièce adverse (pion ou dame) voisine en diagonale, vers la case libre juste derrière, **vers l'avant comme vers l'arrière**.

### Prise obligatoire et rafles

- Si une prise est possible pour **au moins une** pièce du joueur, il **doit** prendre : les autres coups sont refusés.
- **Rafle** : après une prise, si la même pièce peut encore prendre, elle doit continuer ; le tour ne passe à l'adversaire qu'à la fin de la rafle.

### Promotion et dames

- Un pion qui **termine** son coup sur la dernière rangée adverse devient une **dame** (un pion qui ne fait qu'y passer pendant une rafle n'est pas promu).
- **Dame volante** : elle se déplace sur toute la diagonale, dans les 4 directions, tant que les cases sont libres.
- **Prise à distance** : des cases libres, puis **une** pièce adverse, puis n'importe quelle case libre derrière. Deux pièces collées ou une pièce alliée bloquent la prise.

### Fin de partie

- **Défaite** : le joueur dont c'est le tour n'a plus de pièce, ou n'a plus aucun coup légal (pièces bloquées).
- **Nulle** : après **50 coups consécutifs sans prise** (tous joueurs confondus ; valeur fixée par `limite_nulle/1` dans `dame.pl`).

### Simplifications par rapport au règlement officiel

- **Rafles** : chaque pièce prise est retirée **immédiatement**, et non à la fin de la rafle.
- **Prise majoritaire** non implémentée : le joueur choisit librement sa prise (et sa rafle) quand plusieurs sont possibles.
- **Règle de nulle** simplifiée : un seul compteur de coups sans prise (le règlement officiel distingue plusieurs cas de fin de partie avec dames).
- **Ordinateur** : dans sa recherche (minimax / alpha-bêta), une rafle est simulée avec un seul choix de suite (celui de `choisir_suite_rafle/7`), et non toutes les suites possibles.

## Niveaux de l'ordinateur

| Niveau | Algorithme | Profondeur | Évaluation d'une position |
| --- | --- | --- | --- |
| 1 - facile | un coup légal au hasard | - | - |
| 2 - moyen | minimax | 2 coups | différence du nombre de pièces |
| 3 - difficile | minimax avec élagage alpha-bêta | 4 coups | heuristique améliorée (ci-dessous) |

- Les coups examinés viennent de `available_moves/3` : tous les niveaux respectent la prise obligatoire et jouent les dames correctement.
- **Rafles** : après une prise, l'ordinateur enchaîne automatiquement les prises suivantes de la même pièce (`rafle_ordinateur/5`) ; s'il a le choix, le niveau facile prend au hasard, les niveaux moyen et difficile prennent la suite qui donne la meilleure position selon l'heuristique améliorée.
- **Heuristique améliorée** (`utility_avancee/2`, choix de conception) : pion = 10 points + 1 par rangée d'avance vers la promotion, dame = 30 points, victoire = ±10000. La valeur d'une position est la différence entre les deux joueurs.
- **Élagage alpha-bêta** (`alphabeta/7`) : donne la même valeur que minimax mais évite d'examiner les branches que l'adversaire ne laisserait jamais jouer. Un test le compare à un minimax complet.
- Profondeurs et niveaux : faits `profondeur/2` et `niveau/2` dans `dame.pl`.
- **Simulation des rafles** : quand l'IA imagine une prise (`simulate_move/3`), la rafle continue comme en vraie partie. Sans cela, la recherche croyait qu'un échange ne coûtait qu'une pièce alors que l'adversaire enchaînait une rafle : le niveau difficile, qui cherche plus loin, tombait plus souvent dans ce piège et **perdait** contre le niveau moyen (14 défaites, 6 nulles sur 20 parties avant la correction).

### Statistiques des niveaux

60 parties de l'ordinateur contre lui-même (20 par affiche, 10 dans chaque couleur, car X joue en premier), résultats bruts dans `tests/resultats_stats.txt`.

| Affiche (A contre B) | Parties | Victoires A | Nulles | Victoires B | Durée moyenne d'une partie |
| --- | --- | --- | --- | --- | --- |
| facile contre moyen | 20 | 0 | 0 | 20 | 11 s |
| facile contre difficile | 20 | 0 | 0 | 20 | 107 s |
| moyen contre difficile | 20 | 0 | 1 | 19 | 99 s |

Chaque niveau bat le précédent dans les deux couleurs. Les durées sont des temps réels avec 8 parties jouées en même temps sur la même machine : une partie seule est plus rapide.

## Organisation du code

| Fichier | Contenu |
| --- | --- |
| `dame.pl` | faits (joueurs, pièces, directions), coordonnées `"d4"` <-> `[R, C]`, programme principal, menus |
| `move.pl` | coups : application (`move/4`), tour de jeu, rafles, validation (`valid_pawn/4`), prise obligatoire, liste des coups légaux, pions, dames |
| `gameOver.pl` | fin de partie, victoire, nulle |
| `promotion.pl` | promotion des pions en dames |
| `minimax.pl` | intelligence artificielle : minimax, heuristiques, élagage alpha-bêta |
| `output.pl` | affichage |
| `listProcessing.pl` | listes et accès aux cases (`get_item/3`, `set_item/4`) ; **attention** : `member/2` y est redéfini avec les arguments inversés (`member(Liste, Element)`) |
| `pseudoRandomNumbers.pl` | initialisation du hasard |
| `tests/` | tests automatiques des règles |

La structure de départ (boucle de jeu, conventions de nommage, minimax) est reprise du morpion en Prolog de Robert Pinchbeck (CST 381 - Artificial Intelligence, 2006), adaptée au jeu de dames.

## Tests

Depuis la racine du projet :

```text
swipl -g lancer_tests -t halt tests/run_tests.pl
```

Les tests couvrent les prises des pions, la prise obligatoire, les déplacements et prises des dames, l'application des coups, la promotion, les rafles (avec saisie au clavier simulée), la fin de partie, la liste des coups légaux, la règle de nulle, les niveaux de l'ordinateur, l'heuristique, l'alpha-bêta et les rafles de l'ordinateur. Code de retour 0 si tout passe, 1 sinon.

Une seconde série, au format standard **plunit** (unités `begin_tests` / `end_tests`, options `true`, `fail`, `throws`) :

```text
swipl -g run_tests -t halt tests/plunit_tests.pl
```

# TODO

- [x] Condition de fin de partie
- [x] Interprétation du coup joueur (Raph)
- [x] Coups simples
- [x] Capture et capture multiple (rafles)
- [x] Gestion dame
- [X] Affichage du plateau (Didac)
- [x] Règle de nulle
- [x] Niveaux de l'ordinateur (facile / moyen / difficile)
- [x] Élagage alpha-bêta et heuristique améliorée (niveau difficile)
- [x] Rafles pour l'ordinateur
