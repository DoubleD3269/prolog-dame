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

%.......................................
% available_move / available_moves
%.......................................
% available_move(B, P, SD, SA) : réussit une fois par coup légal du joueur P,
% de la case SD vers la case SA (chaînes, ex. "d4" et "e5").
% valid_pawn gère déjà les pions, les dames et la prise obligatoire :
% si une prise existe, les pièces qui ne peuvent pas prendre sont refusées.
available_move(B, P, SD, SA) :-
    between(1, 10, R),
    between(1, 10, C),
    from_coords(SD, [R, C]),
    valid_pawn(SD, B, P, LSA),
    member(LSA, SA).              % member du projet : member(Liste, Element)

% available_moves(B, P, LMoves) : liste triée et sans doublons de tous les
% coups légaux [SD, SA] du joueur P. Échoue si P n'a aucun coup
% (contrairement à findall, setof échoue quand il n'y a aucune solution).
available_moves(B, P, LMoves) :-
    setof([SD, SA], available_move(B, P, SD, SA), LMoves).

make_move(P, B) :-
    player(P, Type),
    % prise obligatoire : si une prise est possible avant le coup, le coup joué en est une
    ( player_can_capture(B, P) -> Prise = oui ; Prise = non ),

    make_move2(Type, P, B, B1),
    promote(B1, B2),          % un pion arrivé sur la dernière ligne devient une dame

    retract( board(_) ),
    asserta( board(B2) ),
    maj_coups_sans_prise(Prise)   % règle de nulle
    .

% maj_coups_sans_prise(Prise) : remet le compteur à 0 après une prise, sinon l'augmente de 1.
% Seul make_move modifie ce compteur : move/4 reste pur, car minimax l'appelle sur des coups simulés.
maj_coups_sans_prise(oui) :-
    !,
    retractall(coups_sans_prise(_)),
    assertz(coups_sans_prise(0)).
maj_coups_sans_prise(non) :-
    ( retract(coups_sans_prise(N)) -> true ; N = 0 ),   % 0 si le compteur n'existe pas encore
    N1 is N + 1,
    assertz(coups_sans_prise(N1)).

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
    minimax(0, B, P, [SD,SA], _U), % Choisir la profondeur de recherche
    % (   computer_can_capture(B, P, LCP)
    % ->  %nl, write(LCP), nl
    %     random_member([SD, LCaptures], LCP), % on choisit un duo piece de depart, destinations captures possibles
    %     random_member(SA, LCaptures)         % on choisit une destination de captures pour SD
    % ;   computer_can_move(B, P, LMP),        % Sinon, on check les déplacements simples
    %     random_member([SD, LMoves], LMP),
    %     random_member(SA, LMoves)
    % ),
    to_coords(SD, CD),
    get_item(B, CD, M),
    move(B, [SD, SA], M, B2),
    nl,
    nl,
    write('Computer moves '),
    write(M),
    write(' from '),
    write(SD),
    write(' to '),
    write(SA),
    write('.')
    .

%.......................................
% moves de l'ordinateur
%.......................................
computer_can_move(B, P, LMP) :-
    findall([SD, L],
        (
            between(1, 10, R),
            between(1, 10, C),
            get_item(B, [R, C], V),
            player_mark(P, V),
            valid_pawn_move([R, C], B, P, L),
            L \= [],
            from_coords(SD, [R, C])
        ),
        LMP),
    LMP \= []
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

pawn_capture(B,P,[R,C],DR,DC, [R2,C2], [R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    get_item(B,[R1,C1],V),
    opponent_mark(P,V),
    R2 is R + 2*DR,
    C2 is C + 2*DC,
    case_libre(B,[R2,C2])
    .

% Renvoie une liste de éléments de la forme [SD, L] où :
%   - SD est la case de départ au format string/atome (ex: 'C3')
%   - L est la liste des cases d'arrivée possibles pour une capture (ex: ['A5', 'E5'])
computer_can_capture(B, P, LCP) :-
    findall([SD, L],
        (
            between(1, 10, R),
            between(1, 10, C),
            get_item(B, [R, C], V),
            player_mark(P, V),
            valid_pawn_capture([R, C], B, P, L),
            L \= [],
            from_coords(SD, [R, C]) % Conversion en format string pour move/4
        ),
        LCP),
    LCP \= []  % Échoue s'il n'y a aucune capture possible
    .

valid_pawn_capture(CD, B, P, LSA) :-
    findall(SA, (direction(DR,DC), pawn_capture(B,P,CD,DR,DC,Case,_), from_coords(SA,Case)), LSA)
    .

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



