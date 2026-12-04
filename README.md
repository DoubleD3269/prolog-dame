# prolog-dame
Projet ALIA 4IF - Jeu de dames en Prolog



## 1. Initialisation du plateau

- Le plateau est une grille de **10 x 10 cases**.
- Chaque joueur reçoit **20 pions**.
- Les pions sont placés **en diagonale** : ils occupent uniquement les cases de la même couleur (les cases foncées), sur les quatre premières rangées de chaque camp.
- Les deux camps sont séparés par deux rangées vides au centre du plateau.

## 2. Choix du joueur qui commence

- On détermine quel joueur joue en premier (par exemple par tirage au sort ou selon une règle convenue à l'avance).
- Ensuite, les joueurs jouent **chacun leur tour**.

## 3. Boucle principale : tant qu'il reste des coups possibles

À chaque tour, le joueur courant suit les étapes ci-dessous. La partie continue tant qu'au moins un coup est possible pour le joueur qui doit jouer.

### a. Cas où une capture est possible

- Tant qu'une capture est possible, le joueur **doit** la jouer (la prise est obligatoire).
  1. **Jouer la capture** : le pion saute par-dessus un pion adverse situé en diagonale, vers la case vide qui se trouve juste derrière. Le pion adverse est retiré du plateau.
  2. **Coup joué** : une fois la capture effectuée (et les éventuelles captures enchaînées terminées), le tour du joueur s'arrête et on passe au joueur suivant.

### b. Cas où aucune capture n'est possible

- Le joueur déplace un pion **d'une case en diagonale, vers la gauche ou vers la droite**, vers une case libre.

### c. Cas contraire : coup invalide

- Si le coup demandé ne respecte aucune des règles ci-dessus (case occupée, mauvaise direction, capture ignorée alors qu'elle était possible, etc.), le coup est **invalide**.
- Il est refusé et le joueur doit en proposer un autre.

### d. Promotion en dame

- Lorsqu'un pion **atteint la dernière rangée** du camp adverse, il **devient une dame**.
- Une dame peut **se déplacer dans toutes les directions** (en diagonale, vers l'avant comme vers l'arrière).

## 4. Fin de partie

- La partie se termine lorsque le joueur dont c'est le tour **n'a plus aucun coup possible** (plus de pions, ou pions bloqués).
- Ce joueur perd la partie.

---

## Résumé en une image

```
Initialiser le plateau
        |
Choisir le premier joueur
        |
        v
+-> Des coups sont possibles ? --non--> Fin de partie
|           |oui
|           v
|   Capture possible ? --oui--> Jouer la capture --+
|           |non                                   |
|           v                                      |
|   Déplacement diagonal valide ? --non--> Coup invalide (on rejoue)
|           |oui                                   |
|           v                                      |
|   Pion en dernière rangée ? --oui--> Devient dame
|           |                                      |
+-----------+--------------------------------------+
        (joueur suivant)

    a   b   c   d   e   f   g   h   i   j
  +---+---+---+---+---+---+---+---+---+---+
10|   | o |   | o |   | o |   | o |   | o | 10
  +---+---+---+---+---+---+---+---+---+---+
9 | o |   | o |   | o |   | o |   | o |   | 9
  +---+---+---+---+---+---+---+---+---+---+
8 |   | o |   | o |   | o |   | o |   | o | 8
  +---+---+---+---+---+---+---+---+---+---+
7 |   |   |   |   |   |   |   |   |   |   | 7
  +---+---+---+---+---+---+---+---+---+---+
6 |   |   |   |   |   |   |   |   |   |   | 6
  +---+---+---+---+---+---+---+---+---+---+
5 |   |   |   |   |   |   |   |   |   |   | 5
  +---+---+---+---+---+---+---+---+---+---+
4 |   |   |   |   |   |   |   |   |   |   | 4
  +---+---+---+---+---+---+---+---+---+---+
3 | x |   | x |   | x |   | x |   | x |   | 3
  +---+---+---+---+---+---+---+---+---+---+
2 |   | x |   | x |   | x |   | x |   | x | 2
  +---+---+---+---+---+---+---+---+---+---+
1 | x |   | x |   | x |   | x |   | x |   | 1
  +---+---+---+---+---+---+---+---+---+---+
    a   b   c   d   e   f   g   h   i   j
```

# TODO
- Condition de fin de partie

- Interprétation du coup joueur (Raph)

- Coups simples
- Capture et capture multiple
- Gestion dame

- Affichage du plateau