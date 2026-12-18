%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% TESTS UNITAIRES AVEC PLUNIT (bibliothèque standard de SWI-Prolog)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Lancement, depuis la racine du projet :
%
%     swipl -g run_tests -t halt tests/plunit_tests.pl
%
% Chaque unité (begin_tests / end_tests) regroupe les tests d'une règle.
% Options utilisées :
%   true(Condition) : le test réussit et Condition doit être vraie à la fin ;
%   fail            : le test doit échouer ;
%   throws(E)       : le test doit lever l'exception E ;
%   nondet          : le test peut laisser des points de choix (sinon plunit avertit).
%
% Les outils plateau/2, contenu/3, jouer/4, jouer_ordi/4 et coup_legal_joue/3 viennent de
% outils_test.pl. La suite complète des règles est dans run_tests.pl.
% Attention : member/2 est redéfini dans le projet (arguments inversés) : on utilise memberchk/2.

:- use_module(library(plunit)).
:- consult('outils_test.pl').


%.......................................
% Prises des pions
%.......................................
:- begin_tests(prises_pions).

test(prise_vers_l_avant, [true(L == ["f6"])]) :-
    plateau(["d4"-x, "e5"-o], B),
    valid_pawn("d4", B, 1, L).

test(prise_vers_l_arriere, [true(L == ["b2"])]) :-
    plateau(["d4"-x, "c3"-o], B),
    valid_pawn("d4", B, 1, L).

test(prise_d_une_dame, [true(L == ["g5"])]) :-
    plateau(["e7"-o, "f6"-'X'], B),
    valid_pawn("e7", B, 2, L).

test(pas_de_prise_hors_du_plateau, [true(L == ["b8"])]) :-
    plateau(["a9"-o, "b10"-x], B),
    valid_pawn("a9", B, 2, L).

test(un_pion_ne_recule_pas_sans_prendre, [fail]) :-
    plateau(["d4"-x, "j10"-o], B),
    valid_pawn("d4", B, 1, L),
    memberchk("c3", L).

:- end_tests(prises_pions).


%.......................................
% Prise obligatoire
%.......................................
:- begin_tests(prise_obligatoire).

test(une_autre_piece_peut_prendre_donc_refus, [fail]) :-
    plateau(["e5"-x, "f6"-o, "a3"-x], B),
    valid_pawn("a3", B, 1, _).

test(la_piece_qui_peut_prendre_ne_propose_que_la_prise, [true(L == ["g7"])]) :-
    plateau(["e5"-x, "f6"-o, "a3"-x], B),
    valid_pawn("e5", B, 1, L).

test(une_dame_qui_peut_prendre_bloque_les_pions, [fail]) :-
    plateau(["d4"-'X', "f6"-o, "a3"-x], B),
    valid_pawn("a3", B, 1, _).

:- end_tests(prise_obligatoire).


%.......................................
% Dames
%.......................................
:- begin_tests(dames).

test(dame_volante_quatre_diagonales, [true(N == 15)]) :-
    plateau(["d4"-'X'], B),
    valid_pawn("d4", B, 1, L),
    length(L, N).

test(prise_a_distance, [true(L == ["g7", "h8", "i9", "j10"])]) :-
    plateau(["d4"-'X', "f6"-o], B),
    valid_pawn("d4", B, 1, L0),
    msort(L0, L).

test(deux_pieces_collees_bloquent_la_prise, [fail]) :-
    plateau(["d4"-'X', "f6"-o, "g7"-o], B),
    valid_dame_capture([7, 4], B, 1, L),
    L \== [].

test(move_dame_avec_prise, [true(R == ["b2"-e, "e5"-e, "g7"-'X'])]) :-
    plateau(["b2"-'X', "e5"-o], B),
    move(B, ["b2", "g7"], 'X', B2),
    contenu(B2, ["b2", "e5", "g7"], R).

:- end_tests(dames).


%.......................................
% Promotion et rafles (saisie au clavier simulée)
%.......................................
:- begin_tests(promotion_et_rafles).

test(promotion_en_fin_de_coup, [true(R == ["b10"-'X'])]) :-
    plateau(["a9"-x], B),
    jouer(1, B, "a9\nb10\n", B2),
    contenu(B2, ["b10"], R).

test(rafle_de_pion, [true(R == ["e5"-e, "g7"-e, "h8"-x])]) :-
    plateau(["d4"-x, "e5"-o, "g7"-o], B),
    jouer(1, B, "d4\nf6\nh8\n", B2),
    contenu(B2, ["e5", "g7", "h8"], R).

test(pas_de_promotion_en_passant_pendant_une_rafle, [true(R == ["f8"-x])]) :-
    plateau(["b8"-x, "c9"-o, "e9"-o], B),
    jouer(1, B, "b8\nd10\nf8\n", B2),
    contenu(B2, ["f8"], R).

:- end_tests(promotion_et_rafles).


%.......................................
% Fin de partie et coups possibles
%.......................................
:- begin_tests(fin_de_partie).

test(joueur_bloque) :-
    plateau(["a1"-x, "b2"-o, "c3"-o], B),
    game_over(1, B).

test(joueur_qui_peut_jouer, [fail]) :-
    plateau(["a1"-x, "c5"-o], B),
    game_over(1, B).

test(neuf_coups_au_depart, [true(N == 9)]) :-
    initialize,
    once(board(B)),
    available_moves(B, 1, L),
    length(L, N).

test(aucun_coup_setof_echoue, [fail]) :-
    plateau(["a1"-x, "b2"-o, "c3"-o], B),
    available_moves(B, 1, _).

% le compteur est un fait du module user : dans une unité plunit (qui est un module),
% il faut préfixer assertz / retractall par user: pour modifier le bon fait
test(nulle_a_la_limite, [cleanup(user:retractall(coups_sans_prise(_)))]) :-
    limite_nulle(L),
    user:retractall(coups_sans_prise(_)),
    user:assertz(coups_sans_prise(L)),
    partie_nulle.

:- end_tests(fin_de_partie).


%.......................................
% Intelligence artificielle
%.......................................
:- begin_tests(ia).

test(facile_joue_un_coup_legal) :-
    initialize,
    once(board(B)),
    jouer_ordi(1, facile, B, B2),
    coup_legal_joue(1, B, B2).

test(difficile_ne_donne_pas_un_pion, [true(R \== ["e5"-x])]) :-
    plateau(["d4"-x, "f6"-o, "a1"-x, "j10"-o], B),
    jouer_ordi(1, difficile, B, B2),
    contenu(B2, ["e5"], R).

test(une_dame_vaut_plus_qu_un_pion, [true(UD > UP)]) :-
    plateau(["d4"-'X', "j10"-o], BD), utility_avancee(BD, UD),
    plateau(["d4"-x, "j10"-o], BP), utility_avancee(BP, UP).

test(rafle_de_l_ordinateur, [true(R == ["e5"-e, "g7"-e, "h8"-x])]) :-
    plateau(["d4"-x, "e5"-o, "g7"-o], B),
    jouer_ordi(1, moyen, B, B2),
    contenu(B2, ["e5", "g7", "h8"], R).

:- end_tests(ia).


%.......................................
% Exceptions
%.......................................
:- begin_tests(exceptions).

test(fin_de_saisie, [throws(fin_saisie)]) :-
    open_string("", In),
    stream_property(Ancien, alias(user_input)),
    setup_call_cleanup(set_stream(In, alias(user_input)),
                       read_input(_),
                       set_stream(Ancien, alias(user_input))).

:- end_tests(exceptions).
