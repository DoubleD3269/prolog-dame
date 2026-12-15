%.......................................
% utility
%.......................................
% determines the value of a given board position
%

% Count the pawns of the player P (1 or 2) and return the value in N
count_pawns(B,P,N) :-
    append(B, C),
    include(player_mark(P), C, L),
    length(L,N),
    .

utility(B,U) :-
    win(B,'x'),
    U = 1000,
    !
    .

utility(B,U) :-
    win(B,'o'),
    U = (-1000),
    !
    .

% Heuristique of minimax : 
% La difference des pions de X avec ceux de O
% X veut maximiser la position donc plus il a de pions plus il est proche de gagner
utility(B,U) :-
    U1 = count_pawn(B, 1, N1), % Joueur x
    U2 = count_pawn(B, 2, N2), % Joueur o
    U = U1 - U2,
    .


%.......................................
% minimax
% TODO : 
%   - changer fct moves pour récupérer la liste des coups possibles
%   - probablement changer M (Mark) to P (Player)
%   - gérer fin de partie si Dames
%   - etc.
%.......................................

minimax(D,B,M,S,U) :-
    D2 is D + 1,
    moves(B,L),          %%% get the list of available moves
    !,
    best(D2,B,M,L,S,U),  %%% recursively determine the best available move
    !
    .

% if there are no more available moves,
% then the minimax value is the utility of the given board position

minimax(D,B,M,S,U) :-
    utility(B,U)
    .


%.......................................
% best
%.......................................
% determines the best move in a given list of moves by recursively calling minimax
%

% if there is only one move left in the list...

best(D,B,M,[S1],S,U) :-
    move(B,S1,M,B2),        %%% apply that move to the board,
    inverse_mark(M,M2),
    !,
    minimax(D,B2,M2,_S,U),  %%% then recursively search for the utility value of that move.
    S = S1, !,
    output_value(D,S,U),
    !
    .

% if there is more than one move in the list...

best(D,B,M,[S1|T],S,U) :-
    move(B,S1,M,B2),             %%% apply the first move (in the list) to the board,
    inverse_mark(M,M2),
    !,
    minimax(D,B2,M2,_S,U1),      %%% recursively search for the utility value of that move,
    best(D,B,M,T,S2,U2),         %%% determine the best move of the remaining moves,
    output_value(D,S1,U1),
    better(D,M,S1,U1,S2,U2,S,U)  %%% and choose the better of the two moves (based on their respective utility values)
    .


%.......................................
% better
%.......................................
% returns the better of two moves based on their respective utility values.
%
% if both moves have the same utility value, then one is chosen at random.

better(D,M,S1,U1,S2,U2,     S,U) :-
    maximizing(M),                     %%% if the player is maximizing
    U1 > U2,                           %%% then greater is better.
    S = S1,
    U = U1,
    !
    .

better(D,M,S1,U1,S2,U2,     S,U) :-
    minimizing(M),                     %%% if the player is minimizing,
    U1 < U2,                           %%% then lesser is better.
    S = S1,
    U = U1,
    !
    .

better(D,M,S1,U1,S2,U2,     S,U) :-
    U1 == U2,                          %%% if moves have equal utility,
    random_int_1n(10,R),               %%% then pick one of them at random
    better2(D,R,M,S1,U1,S2,U2,S,U),
    !
    .

better(D,M,S1,U1,S2,U2,     S,U) :-        %%% otherwise, second move is better
    S = S2,
    U = U2,
    !
    .


%.......................................
% better2
%.......................................
% randomly selects two squares of the same utility value given a single probability
%

better2(D,R,M,S1,U1,S2,U2,  S,U) :-
    R < 6,
    S = S1,
    U = U1,
    !
    .

better2(D,R,M,S1,U1,S2,U2,  S,U) :-
    S = S2,
    U = U2,
    !
    . 

% Joue un coup Random IA 
% pioche un coup random dans liste des coups possibles
% random(0, B, M, S) :-