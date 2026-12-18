%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% OUTILS DE TEST
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Charge le jeu et fournit de quoi construire des plateaux sur mesure
% et vérifier automatiquement le résultat des coups.
%
% Attention : member/2 est redéfini dans listProcessing.pl avec les
% arguments inversés (member(Liste, Element)). Ce fichier ne l'utilise pas.

:- style_check(-singleton).      % masque les avertissements du code du jeu au chargement
:- consult('../dame.pl').
:- style_check(+singleton).

:- dynamic nb_ok/1, nb_echec/1.
nb_ok(0).
nb_echec(0).

%.......................................
% Construction de plateaux
%.......................................

% plateau_vide(B) : cases jouables 'e', cases non jouables 'u'
plateau_vide(B) :-
    findall(Row,
            ( between(1, 10, R),
              findall(V, (between(1, 10, C), (0 is (R+C) mod 2 -> V = u ; V = e)), Row) ),
            B).

% placer(B, ["d4"-'X', "g7"-o, ...], B2)
placer(B, [], B).
placer(B, [S-M|T], B2) :-
    to_coords(S, C),
    set_item(B, C, M, B1),
    placer(B1, T, B2).

% plateau(Pieces, B) : plateau vide + les pièces données
plateau(Pieces, B) :-
    plateau_vide(B0),
    placer(B0, Pieces, B).

% contenu(B, ["d4", "e5"], ["d4"-V1, "e5"-V2]) : lit plusieurs cases
contenu(_, [], []).
contenu(B, [S|T], [S-V|R]) :-
    to_coords(S, C),
    get_item(B, C, V),
    contenu(B, T, R).

cles([], []).
cles([K-_|T], [K|R]) :- cles(T, R).

%.......................................
% Jouer un coup complet comme un humain
%.......................................
% jouer(P, B, Saisie, B2) : joue make_move(P, B) en simulant le clavier avec
% la chaîne Saisie (une case par ligne), sans rien afficher.
% Si la saisie est incomplète, read_input lève fin_saisie : le coup échoue (B2 = erreur(fin_saisie)).
jouer(P, B, Saisie, B2) :-
    retractall(board(_)),    asserta(board(B)),
    retractall(player(_,_)), asserta(player(1, human)), asserta(player(2, human)),
    open_string(Saisie, In),
    stream_property(Ancien, alias(user_input)),
    set_stream(In, alias(user_input)),
    (   catch(with_output_to(string(_), make_move(P, B)), E, true)
    ->  Ok = true
    ;   Ok = false
    ),
    set_stream(Ancien, alias(user_input)),
    close(In),
    (   nonvar(E)       -> B2 = erreur(E)
    ;   Ok == false     -> B2 = echec
    ;   board(B2)
    ).

%.......................................
% Vérifications
%.......................................

verifier(Nom, Obtenu, Attendu) :-
    (   Obtenu == Attendu
    ->  format("  [OK]     ~w~n", [Nom]),
        retract(nb_ok(N)), N1 is N + 1, assertz(nb_ok(N1))
    ;   format("  [ÉCHEC]  ~w~n           attendu : ~q~n           obtenu  : ~q~n", [Nom, Attendu, Obtenu]),
        retract(nb_echec(N)), N1 is N + 1, assertz(nb_echec(N1))
    ).

% Coups proposés par valid_pawn pour la pièce en Dep (ordre ignoré),
% ou l'atome refuse si valid_pawn échoue.
test_coups(Nom, P, Pieces, Dep, Attendu) :-
    plateau(Pieces, B),
    (   valid_pawn(Dep, B, P, L) -> msort(L, Obtenu) ; Obtenu = refuse ),
    (   Attendu == refuse        -> A = refuse      ; msort(Attendu, A) ),
    verifier(Nom, Obtenu, A).

% Applique move/4 directement et vérifie des cases.
test_move(Nom, Pieces, Dep, Arr, Attendu) :-
    plateau(Pieces, B),
    to_coords(Dep, CD),
    get_item(B, CD, M),
    cles(Attendu, Cases),
    (   move(B, [Dep, Arr], M, B2) -> contenu(B2, Cases, Obtenu) ; Obtenu = echec ),
    verifier(Nom, Obtenu, Attendu).

% Joue un coup complet (saisie simulée) et vérifie des cases.
test_jeu(Nom, P, Pieces, Saisie, Attendu) :-
    plateau(Pieces, B),
    jouer(P, B, Saisie, B2),
    cles(Attendu, Cases),
    (   is_list(B2) -> contenu(B2, Cases, Obtenu) ; Obtenu = B2 ),
    verifier(Nom, Obtenu, Attendu).

% Fin de partie : over ou continue, et message du gagnant.
test_fin(Nom, P, Pieces, AttenduEtat, AttenduGagnant) :-
    plateau(Pieces, B),
    (   game_over(P, B)
    ->  Etat = over, with_output_to(string(G), output_winner(B))
    ;   Etat = continue, G = ""
    ),
    verifier(Nom, Etat-G, AttenduEtat-AttenduGagnant).

section(Titre) :- format("~n== ~w~n", [Titre]).

bilan :-
    nb_ok(Ok), nb_echec(Ko), Total is Ok + Ko,
    format("~n~w tests, ~w ok, ~w en échec~n", [Total, Ok, Ko]),
    Ko =:= 0.

%.......................................
% Faire jouer l'ordinateur
%.......................................
% jouer_ordi(P, Niveau, B, B2) : le joueur P est l'ordinateur de niveau Niveau ;
% joue un coup sur B (sans rien afficher) et renvoie le nouveau plateau B2.
jouer_ordi(P, Niveau, B, B2) :-
    retractall(board(_)),    asserta(board(B)),
    retractall(player(_,_)), asserta(player(P, computer(Niveau))),
    next_player(P, P2),      asserta(player(P2, human)),
    (   with_output_to(string(_), make_move(P, B)) -> board(B2) ; B2 = echec ).

% plateaux_legaux(B, P, Bs) : tous les plateaux obtenus par un coup légal de P
plateaux_legaux(B, P, Bs) :-
    available_moves(B, P, Coups),
    findall(B2, (member(Coups, C), simulate_move(B, C, B2)), Bs).

% coup_legal_joue(P, B, B2) : B2 résulte bien d'un coup légal de P sur B
coup_legal_joue(P, B, B2) :-
    plateaux_legaux(B, P, Bs),
    member(Bs, B2), !.

% avec_saisie(Saisie, But) : exécute But en simulant le clavier, sans rien afficher
avec_saisie(Saisie, But) :-
    open_string(Saisie, In),
    stream_property(Ancien, alias(user_input)),
    set_stream(In, alias(user_input)),
    (   catch(with_output_to(string(_), But), _, fail) -> Ok = true ; Ok = false ),
    set_stream(Ancien, alias(user_input)),
    close(In),
    Ok == true.
