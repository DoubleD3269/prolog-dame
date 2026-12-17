%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% TESTS DES RÈGLES DU JEU DE DAMES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Lancement, depuis la racine du projet :
%
%     swipl -g lancer_tests -t halt tests/run_tests.pl
%
% Code de retour 0 si tout passe, 1 sinon.
% L'erreur de syntaxe affichée pour minimax.pl au chargement (partie IA)
% n'empêche pas les tests de tourner.
%
% Rappel des coordonnées : la ligne 1 de la liste est le rang 10 à l'affichage.
% Les pièces : x / o pions, X / O dames, e case vide.

:- consult('outils_test.pl').

lancer_tests :-
    tests_prises_pions,
    tests_prise_obligatoire,
    tests_deplacements_dame,
    tests_prises_dame,
    tests_move,
    tests_promotion,
    tests_rafles,
    tests_fin_de_partie,
    tests_coups_possibles,
    tests_nulle,
    bilan.

%.......................................
tests_prises_pions :-
    section('Prises des pions'),
    test_coups('J1 d4 prend e5 (vers f6)',              1, ["d4"-x, "e5"-o], "d4", ["f6"]),
    test_coups('J1 d4 prend c5 (vers b6)',              1, ["d4"-x, "c5"-o], "d4", ["b6"]),
    test_coups('J2 e7 prend f6 (vers g5)',              2, ["e7"-o, "f6"-x], "e7", ["g5"]),
    test_coups('J2 e7 prend d6 (vers c5)',              2, ["e7"-o, "d6"-x], "e7", ["c5"]),
    test_coups('J1 d4 : deux prises possibles',         1, ["d4"-x, "c5"-o, "e5"-o], "d4", ["b6", "f6"]),
    test_coups('J1 b4 : pas de prise au bord (a5)',     1, ["b4"-x, "a5"-o], "b4", ["c5"]),
    test_coups('J1 d4 : case derrière occupée',         1, ["d4"-x, "e5"-o, "f6"-o], "d4", ["c5"]),
    test_coups('J1 b8 prend c9 au bord (vers d10)',     1, ["b8"-x, "c9"-o], "b8", ["d10"]),
    test_coups('J1 i3 prend h4 au bord (vers g5)',      1, ["i3"-x, "h4"-o], "i3", ["g5"]),
    test_coups('pion x prend une dame O',               1, ["d4"-x, "e5"-'O'], "d4", ["f6"]),
    test_coups('pion o prend une dame X',               2, ["e7"-o, "f6"-'X'], "e7", ["g5"]),
    test_coups('J1 prise en arrière (d4 prend c3 vers b2)', 1, ["d4"-x, "c3"-o], "d4", ["b2"]),
    test_coups('J2 prise en arrière (e7 prend f8 vers g9)', 2, ["e7"-o, "f8"-x], "e7", ["g9"]),
    test_coups('prise en arrière depuis le coin a1',    1, ["a1"-x, "b2"-o], "a1", ["c3"]),
    test_coups('pas de prise qui sort du plateau',      2, ["a9"-o, "b10"-x], "a9", ["b8"]).

%.......................................
tests_prise_obligatoire :-
    section('Prise obligatoire'),
    test_coups('e5 peut prendre : a3 refusé',                 1, ["e5"-x, "f6"-o, "a3"-x], "a3", refuse),
    test_coups('e5 peut prendre : e5 ne propose que la prise', 1, ["e5"-x, "f6"-o, "a3"-x], "e5", ["g7"]),
    test_coups('aucune prise : a3 se déplace',                1, ["e5"-x, "a3"-x, "f8"-o], "a3", ["b4"]),
    test_coups('J2 : e7 peut prendre, j8 refusé',             2, ["e7"-o, "d6"-x, "j8"-o], "j8", refuse),
    test_coups('seul J2 peut prendre : J1 libre',             1, ["e7"-o, "f6"-x, "d8"-o, "a3"-x], "a3", ["b4"]),
    test_coups('seul J2 peut prendre : d8 refusé',            2, ["e7"-o, "f6"-x, "d8"-o, "a3"-x], "d8", refuse),
    test_coups('une dame peut prendre : pion a3 refusé',      1, ["d4"-'X', "f6"-o, "a3"-x], "a3", refuse),
    test_coups('un pion peut prendre : dame a1 refusée',      1, ["e5"-x, "f6"-o, "a1"-'X'], "a1", refuse),
    test_coups('prise en arrière obligatoire : a3 refusé',    1, ["d4"-x, "c3"-o, "a3"-x], "a3", refuse).

%.......................................
tests_deplacements_dame :-
    section('Déplacements de la dame'),
    test_coups('dame X seule en d4 : 4 diagonales', 1, ["d4"-'X'], "d4",
               ["c5", "b6", "a7", "e5", "f6", "g7", "h8", "i9", "j10", "c3", "b2", "a1", "e3", "f2", "g1"]),
    test_coups('dame O seule en a1 : grande diagonale', 2, ["a1"-'O'], "a1",
               ["b2", "c3", "d4", "e5", "f6", "g7", "h8", "i9", "j10"]),
    test_coups('dame bloquée par deux pièces collées', 1, ["d4"-'X', "f6"-o, "g7"-o], "d4",
               ["c5", "b6", "a7", "e5", "c3", "b2", "a1", "e3", "f2", "g1"]).

%.......................................
tests_prises_dame :-
    section('Prises de la dame'),
    test_coups('prise à distance, atterrissage libre', 1, ["d4"-'X', "f6"-o], "d4", ["g7", "h8", "i9", "j10"]),
    test_coups('prise d''une dame par une dame',       1, ["d4"-'X', "f6"-'O'], "d4", ["g7", "h8", "i9", "j10"]),
    test_coups('dame O prend vers le bas',             2, ["h8"-'O', "c3"-x], "h8", ["b2", "a1"]),
    test_coups('prise prioritaire sur les déplacements', 1, ["d4"-'X', "g7"-o, "b2"-x], "d4", ["h8", "i9", "j10"]).

%.......................................
tests_move :-
    section('move/4 (application d''un coup)'),
    test_move('dame b2 -> g7 par-dessus e5', ["b2"-'X', "e5"-o], "b2", "g7",
              ["b2"-e, "e5"-e, "g7"-'X']),
    test_move('dame h8 -> c3 sans prise',    ["h8"-'O'], "h8", "c3",
              ["h8"-e, "e5"-e, "c3"-'O']),
    test_move('pion d4 -> e5',               ["d4"-x], "d4", "e5",
              ["d4"-e, "e5"-x]).

%.......................................
tests_promotion :-
    section('Promotion'),
    test_jeu('x a9 -> b10 devient X',            1, ["a9"-x],           "a9\nb10\n", ["a9"-e, "b10"-'X']),
    test_jeu('x b8 prend c9 -> d10 devient X',   1, ["b8"-x, "c9"-o],   "b8\nd10\n", ["c9"-e, "d10"-'X']),
    test_jeu('o b2 -> a1 devient O',             2, ["b2"-o],           "b2\na1\n",  ["b2"-e, "a1"-'O']),
    test_jeu('o c3 prend d2 -> e1 devient O',    2, ["c3"-o, "d2"-x],   "c3\ne1\n",  ["d2"-e, "e1"-'O']),
    test_jeu('x c3 -> d4 reste un pion',         1, ["c3"-x],           "c3\nd4\n",  ["d4"-x]).

%.......................................
tests_rafles :-
    section('Rafles et coups joués'),
    test_jeu('prise refusée puis prise obligatoire jouée', 1, ["e5"-x, "f6"-o, "a3"-x], "a3\ne5\ng7\n",
             ["a3"-x, "f6"-e, "g7"-x]),
    test_jeu('prise simple, pas de suite',                1, ["d4"-x, "e5"-o], "d4\nf6\n",
             ["d4"-e, "e5"-e, "f6"-x]),
    test_jeu('rafle de pion d4 -> f6 -> h8',              1, ["d4"-x, "e5"-o, "g7"-o], "d4\nf6\nh8\n",
             ["d4"-e, "e5"-e, "f6"-e, "g7"-e, "h8"-x]),
    test_jeu('rafle finie si la pièce ne peut plus prendre', 1, ["d4"-x, "e5"-o, "g3"-x, "h4"-o], "d4\nf6\n",
             ["e5"-e, "f6"-x, "g3"-x, "h4"-o]),
    test_jeu('rafle de dame a1 -> e5 -> h2',              1, ["a1"-'X', "c3"-o, "g3"-o], "a1\ne5\nh2\n",
             ["a1"-e, "c3"-e, "e5"-e, "g3"-e, "h2"-'X']),
    test_jeu('saisie invalide au milieu d''une rafle',    1, ["d4"-x, "e5"-o, "g7"-o], "d4\nf6\na1\nh8\n",
             ["f6"-e, "g7"-e, "h8"-x]),
    test_jeu('promotion seulement en fin de rafle',       1, ["f6"-x, "g7"-o, "g9"-o], "f6\nh8\nf10\n",
             ["g7"-e, "h8"-e, "g9"-e, "f10"-'X']),
    test_jeu('rafle de pion en zigzag avec prise arrière', 1, ["d4"-x, "e5"-o, "e7"-o, "c7"-o], "d4\nf6\nd8\nb6\n",
             ["d4"-e, "e5"-e, "f6"-e, "e7"-e, "d8"-e, "c7"-e, "b6"-x]),
    test_jeu('passage par la dernière ligne sans promotion', 1, ["b8"-x, "c9"-o, "e9"-o], "b8\nd10\nf8\n",
             ["c9"-e, "d10"-e, "e9"-e, "f8"-x]).

%.......................................
tests_fin_de_partie :-
    section('Fin de partie'),
    test_fin('J1 bloqué (a1 coincé)',     1, ["a1"-x, "b2"-o, "c3"-o], over,     "O wins."),
    test_fin('J1 peut jouer',             1, ["a1"-x, "c5"-o],         continue, ""),
    test_fin('J2 n''a plus de pièces',    2, ["a1"-x],                 over,     "X wins."),
    test_fin('J1 avec une seule dame',    1, ["e5"-'X', "j10"-o],      continue, "").

%.......................................
% available_moves(B, P, L) : liste triée de tous les coups légaux [Départ, Arrivée]
test_tous_coups(Nom, P, B, Attendu) :-
    (   available_moves(B, P, L) -> Obtenu = L ; Obtenu = echoue ),
    verifier(Nom, Obtenu, Attendu).

tests_coups_possibles :-
    section('Tous les coups d''un joueur (available_moves)'),
    initialize, board(B0),
    test_tous_coups('position de départ, J1 : 9 coups', 1, B0,
        [["b4","a5"], ["b4","c5"], ["d4","c5"], ["d4","e5"], ["f4","e5"],
         ["f4","g5"], ["h4","g5"], ["h4","i5"], ["j4","i5"]]),
    plateau(["d4"-'X', "f6"-o, "a1"-x], B1),
    test_tous_coups('prise de dame obligatoire : seulement les prises', 1, B1,
        [["d4","g7"], ["d4","h8"], ["d4","i9"], ["d4","j10"]]),
    plateau(["a1"-x, "b2"-o, "c3"-o], B2),
    test_tous_coups('joueur bloqué : échoue', 1, B2, echoue),
    plateau(["d4"-'X', "j10"-o], B3),
    (   available_moves(B3, 1, L3) -> length(L3, N3) ; N3 = echoue ),
    verifier('dame seule en d4 : 14 coups', N3, 14).

%.......................................
% Règle de nulle : compteur coups_sans_prise/1 et partie_nulle/0
compteur(N) :- retractall(coups_sans_prise(_)), assertz(coups_sans_prise(N)).

test_compteur(Nom, P, Pieces, Saisie, Avant, Attendu) :-
    compteur(Avant),
    plateau(Pieces, B),
    jouer(P, B, Saisie, _),
    ( coups_sans_prise(N) -> true ; N = absent ),
    verifier(Nom, N, Attendu).

tests_nulle :-
    section('Règle de nulle'),
    test_compteur('coup simple : compteur 5 -> 6',  1, ["c3"-x, "j10"-o], "c3\nd4\n", 5, 6),
    test_compteur('prise : compteur 5 -> 0',        1, ["d4"-x, "e5"-o], "d4\nf6\n", 5, 0),
    test_compteur('rafle : compteur 7 -> 0',        1, ["d4"-x, "e5"-o, "g7"-o], "d4\nf6\nh8\n", 7, 0),
    test_compteur('coup de dame sans prise : 3 -> 4', 1, ["d4"-'X', "j10"-o], "d4\ng7\n", 3, 4),
    limite_nulle(L), Lm1 is L - 1,
    compteur(Lm1), ( partie_nulle -> R1 = nulle ; R1 = continue ),
    verifier('limite - 1 coups sans prise : la partie continue', R1, continue),
    compteur(L),   ( partie_nulle -> R2 = nulle ; R2 = continue ),
    verifier('limite atteinte : partie nulle', R2, nulle),
    plateau(["d4"-'X', "j10"-o], Bn),
    with_output_to(string(Msg), output_winner(Bn)),
    format(string(MsgAttendu), "Draw: ~w moves in a row without capture.", [L]),
    verifier('message de fin en cas de nulle', Msg, MsgAttendu),
    retractall(coups_sans_prise(_)),
    ( partie_nulle -> R3 = nulle ; R3 = continue ),
    verifier('sans compteur (avant initialize) : pas de nulle', R3, continue),
    initialize, ( coups_sans_prise(N0) -> true ; N0 = absent ),
    verifier('initialize remet le compteur à 0', N0, 0).
