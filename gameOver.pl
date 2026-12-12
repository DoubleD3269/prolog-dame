%.......................................
% game_over
%.......................................
% determines when the game is over
% plus de pions ou plus de coups possibles pour le joueur actif

player_mark(1, 'x').    %%% the mark for the given player
player_mark(1, 'X').
player_mark(2, 'o').
player_mark(2, 'O').

% a encore un pion
pawn_left(B,P):-
    player_mark(P,M),
    member(L,B), % on check les ss listes
    member(M,L), % on verifie s'il y a un pion du joueur
    !. %s'arrete dès qu'il trouve

% quand on a plus de pièces
game_over(P, B) :-
    \+ pawn_left(B,P)
    .
 
% quand y a plus de coups possibles
 
%.......................................
% win
%.......................................
% add a com
% Vérifie si le joueur ayant x ou o a gagné sur le plateau Board.

% condition 1 : adversaire a plus de pions
% condition 2 : plus de coups possibles
% condition 3 : declarer forfait ou interrompre le match
% 2 IA jouent : égalité, on arrête au bout de n tours
% tu perds quand ton dernier coup t'empêche de jouer pour le prochain tour

% morpion
win(B, x) :-
    game_over(2, B),
    !.

win(B, o) :-
    game_over(1, B),
    !.


