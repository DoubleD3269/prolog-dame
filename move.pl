%.......................................
% move
%.......................................
% applies a move on the given board
% add a com
%

move(B,[SD, SA],M,B2) :-
    to_coords(SD,CD),
    to_coords(SA,CA),
    blank_mark(E),
    set_item(B,CA,M,B1),
    set_item(B1,CD,E,B2)
    .

%.......................................
% make_move
%.......................................
% requests next move from human/computer,
% then applies that move to the given board
%

make_move(P, B) :-
    player(P, Type),

    make_move2(Type, P, B, B2),

    retract( board(_) ),
    asserta( board(B2) )
    .

make_move2(human, P, B, B2) :-
    nl,
    nl,
    write('Player '),
    write(P),
    player_mark(P, M),
    write(' pick a pawn :'),
    read_line_to_string(user_input,SD),
    valid_pawn(SD,B,P,LSA),
    write(' move? '),
    read_line_to_string(user_input,SA),
    member(LSA,SA),
    move(B, [SD, SA], M, B2), !
    .

make_move2(human, P, B, B2) :-
    nl,
    nl,
    write('Please make a valid move.'),
    make_move2(human,P,B,B2)
    .

make_move2(computer, P, B, B2) :-
    nl,
    nl,
    write('Computer is thinking about next move...'),
    player_mark(P, M),
    minimax(0, B, M, S, U),
    move(B,S,M,B2),

    nl,
    nl,
    write('Computer places '),
    write(M),
    write(' in square '),
    write(S),
    write('.')
    .


%.......................................
% moves
%.......................................
% retrieves a list of available moves (empty squares) on a board.
%

moves(B,L) :-
    not(win(B,x)),                %%% if either player already won, then there are no available moves
    not(win(B,o)),
    blank_mark(E),
    findall(N, square(B,N,E), L),
    L \= []
    .

valid_pawn(SD, B, P, LSA) :- % SD=StringDepart B=board, P=player, LSA=ListeCoupsPossibles
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    valid_pawn_capture(CD, B, P, []),
    valid_pawn_move(CD, B, P, LSA), !
    ;
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    valid_pawn_capture(CD, B, P, LSA),
    !.

valid_pawn_capture(CD, B, P, LSA) :- valid_pawn_capture2(CD, B, P, [], 0, LSA).

valid_pawn_capture2(CD, B, P, LSA, 2, LSA) :- !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture impossible à gauche: pas assez d'espace à gauche
    K = 0, % à gauche
    CD = [R,C],
    C < 3,
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture impossible à droite: pas assez d'espace à droite
    K = 1, % à droite
    CD = [R,C],
    C > 8,
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA),
    !.

%%% Joueur 1

valid_pawn_capture2(CD, B, P, A, K, LSA) :- % J1 sur les 2 dernières lignes : pas de capture en avant possible
    P = 1, % J1 remonte le plateau
    CD = [R,C],
    R < 3, 
    valid_pawn_capture2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture possible à gauche pour J1
    K = 0, % à gauche
    P = 1,
    CD = [R,C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1,C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C-2,
    blank_mark(E),
    get_item(B, [R2,C2], E),
    from_coords(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture possible à droite pour J1
    K = 1, % à droite
    P = 1,
    CD=[R,C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C+2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    from_coords(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à gauche pour J1 dans le cas sans pion adversaire
    K = 0, % à gauche
    P = 1,
    CD=[R,C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ opponent_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à gauche pour J1 dans le cas sans case vide derrière
    K = 0, % à gauche
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C-2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à droite pour J1 dans le cas sans pion adversaire
    K = 1, % à droite
    P = 1,
    CD=[R,C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ opponent_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à droite pour J1 dans le cas sans case vide derrière
    K = 1, % à droite
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C+2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

%%% Joueur 2

valid_pawn_capture2(CD, B, P, A, K, LSA) :- % J2 sur les 2 dernières lignes : pas de capture en avant possible
    P = 2, % J2 descend le plateau
    CD = [R,C],
    R > 8, 
    valid_pawn_capture2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture possible à gauche pour J2
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C-2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    from_coords(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture possible à droite pour J2
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C+2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    from_coords(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à gauche pour J2 dans le cas sans pion adversaire
    K = 0, % à gauche
    P = 2,
    CD=[R,C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ opponent_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à gauche pour J2 dans le cas sans case vide derrière
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C-2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à droite pour J2 dans le cas sans pion adversaire
    K = 1, % à droite
    P = 2,
    CD=[R,C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ opponent_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :-  %capture impossible à droite pour J2 dans le cas sans case vide derrière
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C+2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move(CD, B, P, LSA) :- valid_pawn_move2(CD, B, P, [], 0, LSA).

valid_pawn_move2(CD, B, P, LSA, 2, LSA) :- !.


valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche: pas de case existante à gauche
    K = 0, % à gauche
    CD = [R,C],
    C = 1,
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à droite: pas de case existante à droite
    K = 1, % à droite
    CD = [R,C],
    C = 10,
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- % J1 sur la dernière ligne : pas de move en avant possible
    P = 1, % J1 remonte le plateau
    CD = [R,C],
    R = 1, 
    valid_pawn_move2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move possible à gauche pour J1
    K = 0, % à gauche
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move possible à droite pour J1
    K = 1, % à droite
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche pour J1
    K = 0, % à gauche
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move impossible à droite pour J1
    K = 1, % à droite
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- % J2 sur la dernière ligne : pas de move en avant possible
    P = 2, % J2 descend le plateau
    CD = [R,C],
    R = 10, 
    valid_pawn_move2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move possible à gauche pour J2
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move possible à droite pour J2
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche pour J2
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move impossible à droite pour J2
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.


%% Moves spécifiques pour une dame
%% Transformer un pion en dame

