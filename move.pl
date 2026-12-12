%.......................................
% move
%.......................................
% applies a move on the given board
% add a com
%

move(B,[SD, SA],M,B2) :-
    blank_mark(E),
    set_item(B,SA,M,B2),
    set_item(B,SD,E,B2)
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
    read(SD), % Square Depart
    valid_pawn(SD,B,M,LSA), % Liste Square Arrivee
    write(' move? '),
    read(SA), % Square Arrivee
    member(SA, LSA), 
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

valid_pawn(SD, B, P, LSA) :-
    get_item(B, SD, V),
    player_mark(P, V),
    valid_pawn_capture(SD, B, P, LSA1),
    LSA1 = [],
    valid_pawn_move(SD, B, P, LSA), !
    ;
    get_item(B, SD, V),
    player_mark(P, V),
    valid_pawn_capture(SD, B, P, LSA)
    .

valid_pawn_capture(SD, B, P, LSA) :-
    A = [],
    K = 0,
    valid_pawn_capture2(SD, B, P, A, K, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-
    K = 2,
    A = LSA
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :- %capture posssible à gauche pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C-2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    index(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture posssible à droite pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C+2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    index(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à gauche pour J1 dans le cas sans pion adversaire
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    player_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    ;
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à gauche pour J1 dans le cas sans case vide derrière
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C-2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à droite pour J1 dans le cas sans pion adversaire
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    player_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    ;
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à droite pour J1 dans le cas sans case vide derrière
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R-2,
    C2 is C+2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :- %capture posssible à gauche pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C-2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    index(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture posssible à droite pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C+2,
    blank_mark(E),
    get_item(B, [R2, C2], E),
    index(S,[R2,C2]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à gauche pour J2 dans le cas sans pion adversaire
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    player_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    ;
    P = 1,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à gauche pour J2 dans le cas sans case vide derrière
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C-2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à droite pour J2 dans le cas sans pion adversaire
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    player_mark(P, V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    ;
    P = 1,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_capture2(SD, B, P, A, K, LSA) :-  %capture imposssible à droite pour J2 dans le cas sans case vide derrière
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    opponent_mark(P, V),
    R2 is R+2,
    C2 is C+2,
    get_item(B, [R2, C2], V1),
    \+ blank_mark(V1),
    K1 is K + 1,
    valid_pawn_capture2(SD, B, P, A, K1, LSA)
    .

valid_pawn_move(SD, B, P, LSA) :-
    A = [],
    K = 0,
    valid_pawn_move2(SD, B, P, A, K, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :- %move posssible à gauche pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :-  %move posssible à droite pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :- %move imposssible à gauche pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :-  %move imposssible à droite pour J1
    P = 1,
    index(SD, [R, C]),
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :- %move posssible à gauche pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :-  %move posssible à droite pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A1, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :- %move imposssible à gauche pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A, K1, LSA)
    .

valid_pawn_move2(SD, B, P, A, K, LSA) :-  %move imposssible à droite pour J2
    P = 2,
    index(SD, [R, C]),
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(SD, B, P, A, K1, LSA)
    .

valid_move(SD, SA, B) :-
    blank_mark(E),
    square(B, SA, E)
    .

%% Moves spécifiques pour une dame
%% Transformer un pion en dame

