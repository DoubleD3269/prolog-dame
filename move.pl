%.......................................
% move
%.......................................
% applies a move on the given board
% add a com
%

% déplacement simple : le pion avance d'une ligne
move(B,[SD, SA],M,B2) :-
    to_coords(SD,CD),
    to_coords(SA,CA),
    CD = [RD, _ColD],
    CA = [RA, _ColA],
    1 is abs(RA - RD),
    blank_mark(E),
    set_item(B,CA,M,B1),
    set_item(B1,CD,E,B2),
    !.

% capture : le pion saute 2 lignes, on vide la case du milieu (pion adverse pris)
move(B,[SD, SA],M,B3) :-
    to_coords(SD,CD),
    to_coords(SA,CA),
    CD = [RD, ColD],
    CA = [RA, ColA],
    2 is abs(RA - RD),
    RM is (RA + RD) // 2,
    ColM is (ColA + ColD) // 2,
    blank_mark(E),
    set_item(B,CA,M,B1),
    set_item(B1,CD,E,B2),
    set_item(B2,[RM, ColM],E,B3),
    !.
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

make_move2(human, P, B, B2) :-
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
    move(B, [SD, SA], M, B2), !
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
    valid_pawn_capture(CD, B, P, []),   % ce pion ne peut pas prendre
    \+ player_can_capture(B, P),        % et aucun autre pion du joueur non plus
    valid_pawn_move(CD, B, P, LSA), !
    ;
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    valid_pawn_capture(CD, B, P, LSA),
    LSA \= [],                          % ce pion doit pouvoir prendre
    !.

% vrai si au moins un pion du joueur P peut faire une prise (prise obligatoire)
player_can_capture(B, P) :-
    between(1, 10, R),
    between(1, 10, C),
    get_item(B, [R, C], V),
    player_mark(P, V),
    valid_pawn_capture([R, C], B, P, L),
    L \= [],
    !.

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


%% Moves spécifiques pour une dame
%% Transformer un pion en dame

