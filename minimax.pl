%.......................................
% utility
%.......................................
% determines the value of a given board position
%

% Count the pawns of the player P (1 or 2) and return the value in N
count_pawns(B,P,N) :-
    append(B, C),
    include(player_mark(P), C, L),
    length(L,N)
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
    count_pawns(B, 1, N1), % Joueur x
    count_pawns(B, 2, N2), % Joueur o
    U is N1 - N2
    .


%.......................................
% minimax
% TODO : 
%   - gérer fin de partie si Dames
%   - Rajouter Elagage Alpha et Beta pour optimiser minimax
%.......................................

%%% get the list of available moves : [a7,[b6]],[c7,[b6,d6]],[e7,[d6,f6]],[g7,[f6,h6]],[i7,[h6,j6]]]
available_moves(B, P, Moves) :-
    (   computer_can_capture(B, P, L), L \== []
    ->  true
    ;   computer_can_move(B, P, L)
    ),
    flatten_moves(L, Moves).

% [[a7,[b6]],[c7,[b6,d6]]]  ->  [[a7,b6],[c7,b6],[c7,d6]]
% flatten_moves(Grouped, Moves) :-
%     findall([From, To],
%             ( lists:member([From, Tos], Grouped), lists:member(To, Tos) ),
%             Moves).
flatten_moves([], []).
flatten_moves([[From, Tos]|Rest], Moves) :-
    maplist(make_pair(From), Tos, Here),
    flatten_moves(Rest, More),
    append(Here, More, Moves).

make_pair(From, To, [From, To]).


% Applique un coup pour la simulation : la marque est lue sur la case de départ
simulate_move(B, [SD, SA], B2) :-
    to_coords(SD, CD),
    get_item(B, CD, M),
    move(B, [SD, SA], M, B1),
    promote(B1, B2).



minimax(D,B,P,S,U) :-
    max_depth(Max),
    D < Max,
    \+ win(B,'x'),
    \+ win(B,'o'),
    available_moves(B, P, L),
    L \== [],
    !,
    D2 is D + 1,
    best(D2,B,P,L,S,U)
    .

% if there are no more available moves,
% then the minimax value is the utility of the given board position

minimax(_,B,_,none,U) :-
    utility(B,U)
    .


%.......................................
% best
%.......................................
% determines the best move in a given list of moves by recursively calling minimax
%

% un seul coup restant
best(D,B,P,[M],M,U) :-
    !,
    evaluate(D, B, P, M, U),
    output_value(D,M,U)
    .

% if there is more than one move in the list...
best(D,B,P,[M|T],S,U) :-
    evaluate(D, B, P, M, U1),
    best(D,B,P,T,S2,U2),         %%% determine the best move of the remaining moves,
    output_value(D,M,U1),
    better(P,M,U1,S2,U2,S,U)  %%% and choose the better of the two moves (based on their respective utility values)
    .

evaluate(D, B, P, S, U) :-
    simulate_move(B, S, B2),
    inverse_player(P, P2),
    minimax(D, B2, P2, _, U).

%.......................................
% better
%.......................................
% returns the better of two moves based on their respective utility values.
%
% if both moves have the same utility value, then one is chosen at random.

better(P,S1,U1,S2,U2,S1,U1) :-
    maximizing(P),                     %%% if the player is maximizing
    U1 > U2,                           %%% then greater is better.
    % S = S1,
    % U = U1,
    !
    .

better(P,S1,U1,S2,U2,S1,U1) :-
    minimizing(P),                     %%% if the player is minimizing,
    U1 < U2,                           %%% then lesser is better.
    % S = S1,
    % U = U1,
    !
    .

better(P,S1,U1,S2,U2,S,U) :-
    U1 =:= U2,                         %%% if moves have equal utility,
    !,
    random_between(1,10,R),               %%% then pick one of them at random
    ( R < 6 -> 
        S = S1, U = U1
    ;   S = S2, U = U2
    )
    .

better(P,S1,U1,S2,U2,S2,U2).        %%% otherwise, second move is better