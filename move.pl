%.......................................
% move
%.......................................
% applies a move on the given board
% add a com
%

move(B, [SD, SA], M, B3) :-
    to_coords(SD, CD),
    to_coords(SA, CA),
    CD = [RD, ColD],
    CA = [RA, ColA],
    DirR is sign(RA - RD),
    DirC is sign(ColA - ColD),
    parcourt_dame(B, CA, DirR, DirC, CD, B2),
    set_item(B2, CA, M, B3),
    !.

parcourt_dame(B, CA, _ , _ , Pos, B2) :-
    Pos = CA,
    B = B2,
    !.

parcourt_dame(B, CA, DirR, DirC, Pos, B3) :-
    blank_mark(E),
    Pos = [PosR, PosC],
    set_item(B, [PosR, PosC], E, B2),
    PosR1 is PosR + DirR,
    PosC1 is PosC + DirC,
    parcourt_dame(B2, CA, DirR, DirC, [PosR1, PosC1], B3)
    .

%.......................................
% make_move
%.......................................
% requests next move from human/computer,
% then applies that move to the given board
%

make_move(P, B) :-
    player(P, Type),

    make_move2(Type, P, B, B1),
    promote(B1, B2),          % un pion arrivé sur la dernière ligne devient une dame

    retract( board(_) ),
    asserta( board(B2) )
    .

make_move2(human, P, B, B3) :-
    nl,
    nl,
    write('Player '),
    write(P),
    write(' pick a pawn :'),
    read_input(SD),
    valid_pawn(SD,B,P,LSA),
    to_coords(SD, CD),
    get_item(B, CD, M), % la pièce déplacée garde sa marque (pion x/o ou dame X/O)
    write(' move? '),
    read_input(SA),
    member(LSA,SA),
    ( player_can_capture(B, P)
        -> move(B, [SD, SA], M, B2),
           to_coords(SA, CA),
           continuer_rafle(B2, CA, P, B3), !
        ;
        move(B, [SD, SA], M, B3)
    ), !
    .

make_move2(human, P, B, B2) :-
    nl,
    nl,
    (   player_can_capture(B, P)
    ->  write('Please make a valid move (capture is mandatory).')
    ;   write('Please make a valid move.')
    ),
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
    \+ dame(V),
    (
        valid_pawn_capture(CD, B, P, []),   % ce pion ne peut pas prendre
        \+ player_can_capture(B, P),        % et aucun autre pion du joueur non plus
        valid_pawn_move(CD, B, P, LSA), !
        ;
        valid_pawn_capture(CD, B, P, LSA),
        LSA \= [], !
    )
    .

valid_pawn(SD, B, P, LSA) :- % SD=StringDepart B=board, P=player, LSA=ListeCoupsPossibles
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    dame(V),
    (
        valid_dame_capture(CD, B, P, []),   % cette dame ne peut pas prendre
        \+ player_can_capture(B, P),        % et aucun autre pion du joueur non plus
        valid_dame_move(CD, B, LSA), !
        ;
        valid_dame_capture(CD, B, P, LSA),
        LSA \= [], !
    )
    .

% vrai si au moins un pion du joueur P peut faire une prise (prise obligatoire)
player_can_capture(B, P) :-
    between(1, 10, R),
    between(1, 10, C),
    get_item(B, [R, C], V),
    player_mark(P, V),
   (   dame(V)
    ->  valid_dame_capture([R, C], B, P, L)     % c'est une dame
    ;   valid_pawn_capture([R, C], B, P, L)     % c'est un pion
    ),

    L \= [],
    !.
player_can_play(B,P):-
    between(1, 10, R),
    between(1, 10, C),
    from_coords(SD,[R,C]),
    valid_pawn(SD,B,P,L),
    L \= [],
    !.

valid_pawn_capture(CD, B, P, LSA) :- valid_pawn_capture2(CD, B, P, [], 0, LSA).

valid_pawn_capture2(CD, B, P, LSA, 2, LSA) :- !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture impossible à gauche: pas assez d'espace à gauche
    K = 0, % à gauche
    CD = [R,C],
    C < 3,
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_capture2(CD, B, P, A, K, LSA) :- %capture impossible à droite: pas assez d'espace à droite
    K = 1, % à droite
    CD = [R,C],
    C > 8,
    K1 is K + 1,
    valid_pawn_capture2(CD, B, P, A, K1, LSA),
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
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à droite: pas de case existante à droite
    K = 1, % à droite
    CD = [R,C],
    C = 10,
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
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

case_libre(B,[R,C]):-
    between(1,10,R),
    between(1,10,C),
    get_item(B,[R,C],V),
    blank_mark(V).
%mouvement possible de la dame dans une direction donnée (DR,DC) jusqu'à atteindre une case libre (Case)
dame_atteint(B,[R,C],DR,DC,[R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]).
dame_atteint(B,[R,C],DR,DC,Case) :-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]),
    dame_atteint(B,[R1,C1],DR,DC,Case).

valid_dame_move(CD,B,LSA) :-
    findall(SA, (direction(DR,DC), dame_atteint(B,CD,DR,DC,Case), from_coords(SA,Case)), LSA).
% 1 : la voisine est une pièce adverse
dame_prend(B,P,[R,C],DR,DC,Case,[R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    get_item(B,[R1,C1],V),
    opponent_mark(P,V),
    dame_atteint(B,[R1,C1],DR,DC,Case). %la dame peut se poser sur n'importe quelle case libre derrière la pièce
% 2 : la voisine est libre, je continue
dame_prend(B,P,[R,C],DR,DC,Case,Prise):-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]),
    dame_prend(B,P,[R1,C1],DR,DC,Case,Prise).
valid_dame_capture(CD,B,P,LSA) :-
    findall(SA, (direction(DR,DC), dame_prend(B,P,CD,DR,DC,Case,Prise), from_coords(SA,Case)), LSA).

continuer_rafle(B, CD, P, B3) :-
    get_item(B, CD, V),
    (dame(V) -> valid_dame_capture(CD,B,P,LSA) ; valid_pawn_capture(CD, B, P, LSA)),
    LSA = [],
    B = B3,
    !.

continuer_rafle(B, CD, P, B3) :-
    output_board(B),
    nl,
    nl,
    write('Player '),
    write(P),
    write(' must play again : capture is still possible.'),
    nl,
    from_coords(SD, CD),
    valid_pawn(SD,B,P,LSA),
    get_item(B, CD, M), % la pièce déplacée garde sa marque (pion x/o ou dame X/O)
    write(' move? '),
    read_input(SA),
    (
    member(LSA,SA)
        -> move(B, [SD, SA], M, B2),
           to_coords(SA, CA),
           continuer_rafle(B2, CA, P, B3)
    ;
    nl,
    write('Please make a valid move (capture is mandatory).'),
    continuer_rafle(B,CD,P,B3)
    )
    .



