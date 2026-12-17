%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% MINIMAX.PL : INTELLIGENCE ARTIFICIELLE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Évaluation d'une position ........ count_pawns/3, utility/2
%   2. Simulation d'un coup ............. simulate_move/3
%   3. Minimax .......................... minimax/5
%   4. Choix du meilleur coup ........... best/6, evaluate/5, better/7
%
% Le joueur 1 (x) maximise l'utilité, le joueur 2 (o) la minimise.
% Les coups légaux viennent de available_moves/3 (move.pl), qui gère pions,
% dames et prise obligatoire. Profondeur de recherche : max_depth/1 (dame.pl).
%
% TODO :
%   - gérer fin de partie si Dames
%   - Rajouter Elagage Alpha et Beta pour optimiser minimax


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. ÉVALUATION D'UNE POSITION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% count_pawns(B, P, N)
%.......................................
% Count the pawns of the player P (1 or 2) and return the value in N
% (pions et dames confondus : player_mark/2 contient les deux).

count_pawns(B,P,N) :-
    append(B, C),
    include(player_mark(P), C, L),
    length(L,N)
    .

%.......................................
% utility(B, U)
%.......................................
% determines the value of a given board position :
% +1000 si x a gagné, -1000 si o a gagné, sinon l'heuristique.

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


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. SIMULATION D'UN COUP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% simulate_move(B, [SD, SA], B2)
%.......................................
% Applique un coup pour la simulation : la marque est lue sur la case de départ.
% Sans effet de bord : ne touche ni à board/1 ni au compteur de la règle de nulle.

simulate_move(B, [SD, SA], B2) :-
    to_coords(SD, CD),
    get_item(B, CD, M),
    move(B, [SD, SA], M, B1),
    promote(B1, B2).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. MINIMAX
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% minimax(D, B, P, S, U)
%.......................................
% D : profondeur courante, B : plateau, P : joueur qui doit jouer,
% S : meilleur coup trouvé ([SD, SA], ou none), U : sa valeur.

% tant que la profondeur maximale n'est pas atteinte et que la partie continue :
% on évalue chacun des coups possibles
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


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 4. CHOIX DU MEILLEUR COUP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% best(D, B, P, Coups, S, U)
%.......................................
% determines the best move in a given list of moves by recursively calling minimax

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

%.......................................
% evaluate(D, B, P, S, U)
%.......................................
% Valeur U du coup S : on le simule, puis on lance minimax pour l'adversaire.

evaluate(D, B, P, S, U) :-
    simulate_move(B, S, B2),
    inverse_player(P, P2),
    minimax(D, B2, P2, _, U).

%.......................................
% better(P, S1, U1, S2, U2, S, U)
%.......................................
% returns the better of two moves based on their respective utility values.
%
% if both moves have the same utility value, then one is chosen at random.

better(P,S1,U1,_S2,U2,S1,U1) :-
    maximizing(P),                     %%% if the player is maximizing
    U1 > U2,                           %%% then greater is better.
    % S = S1,
    % U = U1,
    !
    .

better(P,S1,U1,_S2,U2,S1,U1) :-
    minimizing(P),                     %%% if the player is minimizing,
    U1 < U2,                           %%% then lesser is better.
    % S = S1,
    % U = U1,
    !
    .

better(_P,S1,U1,S2,U2,S,U) :-
    U1 =:= U2,                         %%% if moves have equal utility,
    !,
    random_between(1,10,R),               %%% then pick one of them at random
    ( R < 6 ->
        S = S1, U = U1
    ;   S = S2, U = U2
    )
    .

better(_P,_S1,_U1,S2,U2,S2,U2).        %%% otherwise, second move is better
