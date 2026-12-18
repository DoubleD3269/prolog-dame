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

% chaque section est exécutée une seule fois (once) : si le bilan échoue, Prolog ne doit
% pas revenir en arrière dans les sections déjà jouées (tirages au hasard, etc.)
lancer_tests :-
    maplist(once, [ tests_prises_pions,
                    tests_prise_obligatoire,
                    tests_deplacements_dame,
                    tests_prises_dame,
                    tests_move,
                    tests_promotion,
                    tests_rafles,
                    tests_fin_de_partie,
                    tests_coups_possibles,
                    tests_nulle,
                    tests_niveaux,
                    tests_rafles_ordi,
                    tests_exceptions,
                    tests_simulation ]),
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

%.......................................
% Niveaux de l'ordinateur, heuristique améliorée et alpha-bêta
% minimax complet de référence (sans élagage), avec l'heuristique améliorée
ref_minimax(D, B, P, V) :-
    max_depth(Max), D < Max, \+ win(B, x), \+ win(B, o), available_moves(B, P, Cs), !,
    D1 is D + 1, inverse_player(P, P2),
    findall(Vc, (member(Cs, C), simulate_move(B, C, B2), ref_minimax(D1, B2, P2, Vc)), Vs),
    ( maximizing(P) -> max_list(Vs, V) ; min_list(Vs, V) ).
ref_minimax(_, B, _, V) :- utility_avancee(B, V).

test_alphabeta(Nom, B, P, Prof) :-
    retractall(max_depth(_)), assertz(max_depth(Prof)),
    ref_minimax(0, B, P, VR),
    alphabeta(0, B, P, -100000, 100000, _, VA),
    verifier(Nom, VA, VR).

test_niveau_legal(Nom, P, Niveau, B) :-
    jouer_ordi(P, Niveau, B, B2),
    ( B2 \== echec, coup_legal_joue(P, B, B2) -> R = legal ; R = illegal ),
    verifier(Nom, R, legal).

tests_niveaux :-
    section('Niveaux de l''ordinateur'),
    ( avec_saisie("1\n", read_level(1, N1)) -> true ; N1 = echec ),
    verifier('menu : 1 = facile', N1, facile),
    ( avec_saisie("2\n", read_level(1, N2)) -> true ; N2 = echec ),
    verifier('menu : 2 = moyen', N2, moyen),
    ( avec_saisie("9\n3\n", read_level(1, N3)) -> true ; N3 = echec ),
    verifier('menu : saisie invalide puis 3 = difficile', N3, difficile),
    retractall(player(_,_)),
    ( avec_saisie("1\n3\n", set_players("0")) -> findall(P-T, player(P, T), L0), msort(L0, Ps) ; Ps = echec ),
    verifier('menu 0 humain : un niveau par ordinateur', Ps, [1-computer(facile), 2-computer(difficile)]),
    retractall(player(_,_)),
    ( avec_saisie("2\n", human_playing("x")) -> findall(P-T, player(P, T), L1), msort(L1, Ph) ; Ph = echec ),
    verifier('menu 1 humain (X) : niveau de l''ordinateur O', Ph, [1-human, 2-computer(moyen)]),
    retractall(player(_,_)),
    initialize, board(B0),
    test_niveau_legal('facile joue un coup légal (départ, J1)', 1, facile, B0),
    test_niveau_legal('moyen joue un coup légal (départ, J2)', 2, moyen, B0),
    max_depth(DM), verifier('moyen : profondeur 2', DM, 2),
    test_niveau_legal('difficile joue un coup légal (départ, J1)', 1, difficile, B0),
    max_depth(DD), verifier('difficile : profondeur 4', DD, 4),
    plateau(["d4"-'X', "f6"-o, "a1"-x, "j10"-o], Bp),
    test_niveau_legal('facile respecte la prise obligatoire de la dame', 1, facile, Bp),
    test_niveau_legal('difficile respecte la prise obligatoire de la dame', 1, difficile, Bp),
    plateau(["d4"-x, "f6"-o, "a1"-x, "j10"-o], Bt),
    jouer_ordi(1, difficile, Bt, Bt2),
    ( contenu(Bt2, ["e5"], ["e5"-x]) -> Rt = donne_le_pion ; Rt = evite ),
    verifier('difficile ne donne pas un pion (évite d4-e5)', Rt, evite),

    section('Heuristique améliorée et alpha-bêta'),
    utility_avancee(B0, U0),
    verifier('position de départ : valeur 0 (symétrique)', U0, 0),
    plateau(["d4"-'X', "j10"-o], Bd), utility_avancee(Bd, UD),
    plateau(["d4"-x, "j10"-o], Bpn), utility_avancee(Bpn, UP),
    ( UD > UP -> Rh = dame_plus ; Rh = pas_plus ),
    verifier('une dame vaut plus qu''un pion', Rh, dame_plus),
    plateau(["b8"-x, "j10"-o], Bav), utility_avancee(Bav, UAv),
    plateau(["b2"-x, "j10"-o], Bre), utility_avancee(Bre, URe),
    ( UAv > URe -> Ra = avance_plus ; Ra = pas_plus ),
    verifier('un pion avancé vaut plus qu''un pion en arrière', Ra, avance_plus),
    test_alphabeta('alpha-bêta = minimax complet (départ, prof 2)', B0, 1, 2),
    test_alphabeta('alpha-bêta = minimax complet (départ, prof 3, J2)', B0, 2, 3),
    plateau(["d4"-'X', "f6"-o, "c7"-o, "a3"-x, "h8"-'O', "e3"-x, "b8"-o], Bm),
    test_alphabeta('alpha-bêta = minimax complet (dames, prof 3)', Bm, 2, 3),
    retractall(max_depth(_)), assertz(max_depth(2)).

%.......................................
% Rafles de l'ordinateur
test_rafle_ordi(Nom, P, Niveau, Pieces, Attendu) :-
    plateau(Pieces, B),
    jouer_ordi(P, Niveau, B, B2),
    cles(Attendu, Cases),
    ( is_list(B2) -> contenu(B2, Cases, Obtenu) ; Obtenu = B2 ),
    verifier(Nom, Obtenu, Attendu).

tests_rafles_ordi :-
    section('Rafles de l''ordinateur'),
    test_rafle_ordi('facile : rafle de pion d4 -> f6 -> h8', 1, facile, ["d4"-x, "e5"-o, "g7"-o],
        ["d4"-e, "e5"-e, "f6"-e, "g7"-e, "h8"-x]),
    test_rafle_ordi('moyen : rafle de pion d4 -> f6 -> h8', 1, moyen, ["d4"-x, "e5"-o, "g7"-o],
        ["d4"-e, "e5"-e, "f6"-e, "g7"-e, "h8"-x]),
    test_rafle_ordi('difficile : rafle de pion d4 -> f6 -> h8', 1, difficile, ["d4"-x, "e5"-o, "g7"-o],
        ["d4"-e, "e5"-e, "f6"-e, "g7"-e, "h8"-x]),
    test_rafle_ordi('difficile : rafle en zigzag avec prise arrière', 1, difficile,
        ["d4"-x, "e5"-o, "e7"-o, "c7"-o],
        ["e5"-e, "e7"-e, "c7"-e, "b6"-x]),
    test_rafle_ordi('J2 difficile : rafle de pion e7 -> c5 -> a3', 2, difficile, ["e7"-o, "d6"-x, "b4"-x, "j2"-x],
        ["e7"-e, "d6"-e, "c5"-e, "b4"-e, "a3"-o]),
    % premiere prise forcee : a1 prend c3 et ne peut atterrir qu'en d4 (e5 occupe) ;
    % depuis d4 la dame peut encore prendre e5 : elle doit continuer
    test_rafle_ordi('dame : rafle a1 -> d4 -> prise de e5 (moyen)', 1, moyen, ["a1"-'X', "c3"-o, "e5"-o],
        ["a1"-e, "c3"-e, "d4"-e, "e5"-e]),
    test_rafle_ordi('rafle terminée sur la dernière ligne : promotion', 1, moyen, ["f6"-x, "g7"-o, "g9"-o],
        ["g7"-e, "g9"-e, "f10"-'X']),
    plateau(["d4"-x, "e5"-o, "a7"-o, "j10"-o], Bs), jouer_ordi(1, difficile, Bs, Bs2),
    contenu(Bs2, ["f6", "e5"], Rs),
    verifier('prise simple sans suite : le coup s''arrête', Rs, ["f6"-x, "e5"-e]).

%.......................................
% Exceptions : fin de saisie (throw / catch)
% exception_levee(Saisie, But, E) : exécute But avec la saisie simulée, E = exception levée (ou aucune)
exception_levee(Saisie, But, E) :-
    open_string(Saisie, In),
    stream_property(Ancien, alias(user_input)),
    set_stream(In, alias(user_input)),
    catch((with_output_to(string(_), But), E = aucune), E0, E = E0),
    set_stream(Ancien, alias(user_input)),
    close(In).

tests_exceptions :-
    section('Exceptions (fin de saisie)'),
    exception_levee("", read_input(_), E1),
    verifier('read_input en fin d''entrée lève fin_saisie', E1, fin_saisie),
    exception_levee("d4\n", read_input(_), E2),
    verifier('read_input normal : pas d''exception', E2, aucune),
    exception_levee("2\nd4\n", run, E3),
    verifier('run rattrape fin_saisie (pas de halt)', E3, aucune),
    ( board(_) -> R4 = board_restant ; R4 = nettoye ),
    verifier('partie interrompue : plateau nettoyé', R4, nettoye).

%.......................................
% Simulation d'un coup par l'IA (simulate_move) : les rafles doivent être simulées
tests_simulation :-
    section('Simulation des coups par l''IA'),
    plateau(["d4"-x, "e5"-o, "g7"-o], B1),
    simulate_move(B1, ["d4", "f6"], S1), contenu(S1, ["e5", "f6", "g7", "h8"], R1),
    verifier('simulate_move joue toute la rafle', R1, ["e5"-e, "f6"-e, "g7"-e, "h8"-x]),
    plateau(["d4"-x, "j10"-o], B2),
    simulate_move(B2, ["d4", "e5"], S2), contenu(S2, ["d4", "e5"], R2),
    verifier('simulate_move : déplacement simple', R2, ["d4"-e, "e5"-x]),
    plateau(["b2"-'X', "e5"-o], B3),
    ( prise_entre(B3, 1, [9, 2], "g7") -> R3 = prise ; R3 = pas_prise ),
    verifier('prise_entre : dame b2 -> g7 par-dessus e5', R3, prise),
    ( prise_entre(B3, 1, [9, 2], "d4") -> R4 = prise ; R4 = pas_prise ),
    verifier('prise_entre : dame b2 -> d4 sans prise', R4, pas_prise).
