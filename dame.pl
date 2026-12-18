%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Hexanôme 14
%%% Projet final
%%% Source : https://github.com/DoubleD3269/prolog-dame
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Jeu de dames international (10x10) en Prolog
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

/*

Lancement : swipl dame.pl, puis ?- run.

Origine du code : la structure de départ (boucle de jeu, conventions de nommage,
minimax) est reprise du morpion en Prolog de Robert Pinchbeck
(CST 381 - Artificial Intelligence, 2006), adaptée ici au jeu de dames.

Organisation des fichiers :
  dame.pl ................ faits, coordonnées, programme principal, menus (ce fichier)
  move.pl ................ coups : application, validation, prises, dames, rafles
  gameOver.pl ............ fin de partie, victoire, nulle
  promotion.pl ........... promotion des pions en dames
  minimax.pl ............. intelligence artificielle (minimax)
  output.pl .............. affichage
  listProcessing.pl ...... listes et accès aux cases du plateau (get_item / set_item)
  pseudoRandomNumbers.pl . initialisation du hasard
  tests/run_tests.pl ..... tests des règles (swipl -g lancer_tests -t halt tests/run_tests.pl)
  tests/plunit_tests.pl .. tests unitaires plunit (swipl -g run_tests -t halt tests/plunit_tests.pl)

Conventions de nommage des variables :

L - une liste
N - un nombre, une position, un indice ou un compteur
V - une valeur (en général le contenu d'une case)
A - un accumulateur
H - la tête d'une liste
T - la queue d'une liste

P  - un numéro de joueur : 1 (pions x, commence, monte le plateau) ou 2 (pions o, descend)
B  - le plateau : une liste de 10 lignes, chacune une liste de 10 cases (matrice 10x10)
     chaque case contient : x / o (pions), X / O (dames), e (vide) ou u (case non jouable)
CD, CA - les coordonnées [R, C] d'une case (départ / arrivée) :
     R = ligne de 1 (en haut, rang 10) à 10 (en bas, rang 1), C = colonne de 1 (a) à 10 (j)
SD, SA - une case au format du joueur : une chaîne comme "d4" (départ / arrivée)
LSA - la liste des cases d'arrivée possibles (chaînes)
M  - la marque d'une pièce sur une case (x, o, X ou O)
E  - la marque d'une case vide ('e')
U  - la valeur (utilité) d'une position pour minimax ; dans initialize, la marque 'u'
D  - la profondeur dans l'arbre de recherche de minimax
DR, DC - une direction diagonale (-1 ou 1 sur les lignes et les colonnes)

Un suffixe numérique désigne une variable obtenue à partir d'une autre.
(ex. B2 est un nouveau plateau obtenu à partir de B)

Dans un prédicat, le dernier argument est en général le résultat.
(ex. opponent_mark(P,M) renvoie dans M une marque de l'adversaire)

Un suffixe numérique sur un prédicat désigne un prédicat auxiliaire.

ex. regle2(...) est appelé par regle(...),
    et regle3(...) est appelé par regle2(...)


Faits dynamiques (modifiés pendant la partie avec assert / retract) :

board(B)               - le plateau courant
player(P, Type)        - human, ou computer(Niveau) avec Niveau = facile, moyen ou difficile
coups_sans_prise(N)    - nombre de coups consécutifs sans prise (règle de nulle)

*/


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. CHARGEMENT DES AUTRES FICHIERS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- use_module(library(readutil)).
:- load_files(['gameOver.pl', 'listProcessing.pl', 'minimax.pl', 'move.pl', 'output.pl', 'pseudoRandomNumbers.pl', 'promotion.pl'],[if(not_loaded)]).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. FAITS : JOUEURS ET PIÈCES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

next_player(1, 2).      %%% le joueur suivant
next_player(2, 1).

inverse_mark('x', 'o'). %%% la marque opposée (NON UTILISÉ)
inverse_mark('o', 'x').

inverse_player(1, 2).   %%% l'adversaire d'un joueur (utilisé par minimax)
inverse_player(2, 1).

player_mark(1, 'x').    %%% les marques d'un joueur : pions et dames
player_mark(1, 'X').
player_mark(2, 'o').
player_mark(2, 'O').

opponent_mark(1, 'o').  %%% les marques de l'adversaire d'un joueur (pions et dames)
opponent_mark(1, 'O').
opponent_mark(2, 'x').
opponent_mark(2, 'X').

dame('X').              %%% les marques des dames
dame('O').

blank_mark('e').        %%% la marque d'une case vide
unplayable_mark('u').   %%% la marque d'une case non jouable


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. PARAMÈTRES : IA (NIVEAUX) ET RÈGLE DE NULLE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

maximizing(1).        %%% le joueur 1 (x) cherche à maximiser la valeur de la position
minimizing(2).        %%% le joueur 2 (o) cherche à minimiser la valeur de la position

%%% Profondeur de recherche : dynamique, fixée avant chaque coup selon le niveau de l'ordinateur
:- dynamic max_depth/1.
max_depth(2).           %%% profondeur de recherche de minimax (valeur par défaut)

%%% Niveaux de l'ordinateur : saisie du menu -> niveau, et profondeur de recherche par niveau
niveau("1", facile).            %%% un coup légal au hasard
niveau("2", moyen).             %%% minimax
niveau("3", difficile).         %%% minimax avec élagage alpha-bêta et heuristique améliorée

profondeur(moyen, 2).
profondeur(difficile, 4).

%%% Règle de nulle : la partie est nulle après limite_nulle(N) coups consécutifs sans prise
%%% (tous joueurs confondus). Évite les parties sans fin entre dames.
:- dynamic coups_sans_prise/1.  %%% nombre de coups consécutifs joués sans prise
limite_nulle(50).               %%% choix arbitraire : 50 coups (25 par joueur), à ajuster


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 4. DIRECTIONS DIAGONALES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% direction(DR, DC) : utilisées pour les prises des pions et pour les dames.
% DR = -1 monte vers la ligne 1 (rang 10), DR = 1 descend.

direction(-1, -1).    % haut-gauche
direction(-1,  1).    % haut-droite
direction(1, -1).     % bas-gauche
direction(1,  1).     % bas-droite


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 5. COORDONNÉES : "d4" <-> [R, C]
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% from_coords(String, [R,C]) : coordonnées connues -> chaîne (ex. [7,4] -> "d4")
% to_coords(String, [R,C])   : chaîne connue -> coordonnées (ex. "d4" -> [7,4])
% Attention : chacun ne fonctionne que dans un sens.

from_coords(_,[]) :- !,fail.
from_coords(String,[R,C]) :- % cas coordonnées connues, string à déduire
    R < 11,
    R > 0,
    letter_to_column(H,C),
    IR is 11-R, % Les lignes de la liste et la numérotation du plateau sont inversées
    number_string(IR,SR), % SR vaut le numéro de ligne en string (même 10), converti en nombre dans IR
    string_chars(SR,T), % T contient le numéro de ligne (1 ou 2 chiffres), on veut éviter de séparer 10 en [1,0]
    string_chars(String,[H|T]), % prend la string et la découpe en une liste
    !.

to_coords("",_) :- !,fail.
to_coords(String,[R,C]) :- % cas string connu, coordonnées à déduire
    string_chars(String,[H|T]), % prend la string et la découpe en une liste
    string_chars(SR,T), % T contient le numéro de ligne (1 ou 2 chiffres), on veut éviter de séparer 10 en [1,0]
    number_string(IR,SR), % SR vaut le numéro de ligne en string (même 10), converti en nombre dans IR
    R is 11-IR, % Les lignes de la liste et la numérotation du plateau sont inversées
    R < 11,
    R > 0,
    letter_to_column(H,C),
    !.

% letter_to_column(Lettre, Colonne) : a = 1, ..., j = 10
letter_to_column('a',1).
letter_to_column('b',2).
letter_to_column('c',3).
letter_to_column('d',4).
letter_to_column('e',5).
letter_to_column('f',6).
letter_to_column('g',7).
letter_to_column('h',8).
letter_to_column('i',9).
letter_to_column('j',10).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 6. PROGRAMME PRINCIPAL
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% run
%.......................................
% Lance une partie sous catch/3 : si la saisie se termine (Ctrl-D), read_input lève
% l'exception fin_saisie ; on l'attrape ici, on nettoie la partie interrompue et on
% revient au prompt ?- (au lieu d'arrêter swipl avec halt).

run :-
    catch(partie,
          fin_saisie,
          ( nl, write('End of input, game aborted.'), nl,
            retractall(board(_)),
            retractall(player(_,_)),
            retractall(coups_sans_prise(_)) )).

%.......................................
% partie
%.......................................
% Une partie complète. play/1 échoue quand la partie est finie (fin de partie ou nulle) :
% on passe alors à la deuxième clause, qui affiche le résultat (goodbye).

partie :-
    hello,          %%% message d'accueil et initialisation de la partie

    play(1),        %%% la partie, en commençant par le joueur 1

    goodbye         %%% message de fin de partie
    .

partie :-
    goodbye
    .

%.......................................
% hello / initialize
%.......................................
% Message d'accueil, plateau de départ, choix des joueurs.

hello :-
    initialize,
%    cls,
    nl,
    nl,
    nl,
    write('Welcome to Checkers.'),
    read_players,
    output_players
    .

% plateau de départ : 20 pions par joueur sur les 4 premières rangées de chaque camp
initialize :-
    random_seed,          %%% initialisation du hasard
    retractall(coups_sans_prise(_)),  %%% règle de nulle : compteur remis à zéro
    assertz(coups_sans_prise(0)),
    blank_mark(E),
    unplayable_mark(U),
    asserta( board([[ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    ['o', U ,'o', U ,'o', U ,'o', U ,'o', U ],
                    [ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    ['o', U ,'o', U ,'o', U ,'o', U ,'o', U ],
                    [ U , E , U , E , U , E , U , E , U , E ],
                    [ E , U , E , U , E , U , E , U , E , U ],
                    [ U ,'x', U ,'x', U ,'x', U ,'x', U ,'x'],
                    ['x', U ,'x', U ,'x', U ,'x', U ,'x', U ],
                    [ U ,'x', U ,'x', U ,'x', U ,'x', U ,'x'],
                    ['x', U ,'x', U ,'x', U ,'x', U ,'x', U ]]) )  %%% création du plateau
    .

%.......................................
% play(P)
%.......................................
% Boucle de jeu : affiche le plateau, vérifie la fin de partie et la nulle,
% fait jouer P, puis passe au joueur suivant. Échoue quand la partie est finie.

play(P) :-
    board(B), !,
    output_board(B), !,
    not(game_over(P, B)), !,
    \+ partie_nulle, !,          %%% règle de nulle : trop de coups sans prise
    make_move(P, B), !,
    next_player(P, P2), !,
    play(P2), !
    .

%.......................................
% goodbye
%.......................................
% Affiche le résultat, nettoie les faits dynamiques et propose une nouvelle partie.

goodbye :-
    board(B),
    nl,
    nl,
    write('Game over: '),
    output_winner(B),
    retractall(board(_)),            %%% retractall : retire TOUS les faits (retract n'en retire qu'un)
    retractall(player(_,_)),
    retractall(coups_sans_prise(_)),
    read_play_again(V), !,
    (   (V == "Y" ; V == "y")
    ->  run                          %%% nouvelle partie
    ;   true                         %%% "N" : fin normale (goodbye réussit au lieu d'échouer)
    ).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 7. SAISIE AU CLAVIER ET MENUS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% read_input(S)
%.......................................
% Lit une ligne sur l'entrée standard.
% En fin d'entrée (Ctrl-D ou fichier terminé), read_line_to_string renvoie
% l'atome end_of_file à chaque appel : on lève l'exception fin_saisie (rattrapée
% par run) au lieu de boucler indéfiniment sur "Please make a valid move."

read_input(S) :-
    read_line_to_string(user_input, S0),
    (   S0 == end_of_file
    ->  throw(fin_saisie)
    ;   normalize_space(string(S), S0) % Supprime les espaces parasites (ex: "x " -> "x")
    ).

%.......................................
% read_play_again(V)
%.......................................
% Demande Y ou N jusqu'à obtenir une réponse valide.

read_play_again(V) :-
    nl,
    nl,
    write('Play again (Y/N)? '),
    read_input(V),
    (V == "y" ; V == "Y" ; V == "n" ; V == "N"), !
    .

read_play_again(V) :-
    nl,
    nl,
    write('Please enter Y or N.'),
    read_play_again(V)
    .

%.......................................
% read_players / set_players / human_playing
%.......................................
% Choix du nombre de joueurs humains (0, 1 ou 2) et, s'il y en a un seul,
% de la couleur qu'il joue. Enregistre player(1, Type) et player(2, Type).

read_players :-
    nl,
    nl,
    write('Number of human players? '),
    read_input(N),
    set_players(N)
    .

set_players("0") :-
    read_level(1, N1),
    read_level(2, N2),
    asserta( player(1, computer(N1)) ),
    asserta( player(2, computer(N2)) ), !
    .

set_players("1") :-
    nl,
    write('Is human playing X or O (X moves first)? '),
    read_input(M),
    human_playing(M), !
    .

set_players("2") :-
    asserta( player(1, human) ),
    asserta( player(2, human) ), !
    .

set_players(_N) :-
    nl,
    write('Please enter 0, 1, or 2.'),
    read_players
    .


human_playing(M) :-
    (M == "x" ; M == "X"),
    read_level(2, N),
    asserta( player(1, human) ),
    asserta( player(2, computer(N)) ),
    !.

human_playing(M) :-
    (M == "o" ; M == "O"),
    read_level(1, N),
    asserta( player(1, computer(N)) ),
    asserta( player(2, human) ),
    !.

human_playing(_M) :-
    nl,
    write('Please enter X or O.'),
    set_players("1")
    .

%.......................................
% read_level(P, Niveau)
%.......................................
% Demande le niveau de l'ordinateur P (1 = facile, 2 = moyen, 3 = difficile)
% jusqu'à obtenir une réponse valide (voir niveau/2 dans la partie 3).

read_level(P, Niveau) :-
    nl,
    format('Computer ~w level (1 = easy, 2 = medium, 3 = hard)? ', [P]),
    read_input(S),
    (   niveau(S, Niveau)
    ->  true
    ;   nl,
        write('Please enter 1, 2 or 3.'),
        read_level(P, Niveau)
    ).
