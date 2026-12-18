%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% GAMEOVER.PL : FIN DE PARTIE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Le joueur a-t-il encore des pièces ? ...... pawn_left/2
%   2. Fin de partie pour un joueur .............. game_over/2
%   3. Partie nulle ............................... partie_nulle/0
%   4. Victoire ................................... win/2
%
% Un joueur perd quand c'est à lui de jouer et qu'il n'a plus de pièce
% ou plus aucun coup légal.


%.......................................
% pawn_left(B, P)
%.......................................
% Vrai si le joueur P a encore au moins une pièce (pion ou dame) sur le plateau B.

pawn_left(B,P):-
    player_mark(P,M),
    member(B,L), % on parcourt les lignes du plateau
    member(L,M), % on cherche une pièce du joueur dans la ligne
    !. % on s'arrête dès qu'on en trouve une

%.......................................
% game_over(P, B)
%.......................................
% Vrai si la partie est perdue pour le joueur P sur le plateau B.

% plus aucune pièce
game_over(P, B) :-
    \+ pawn_left(B,P)
    .

% plus aucun coup possible
game_over(P, B) :-
    \+ player_can_play(B,P)
    .

%.......................................
% partie_nulle
%.......................................
% vrai si limite_nulle(L) coups consécutifs ont été joués sans prise.
% Séparé de game_over/2 : win(B, x) est défini par game_over(2, B),
% une nulle ne doit pas être comptée comme une victoire (ni par minimax).

partie_nulle :-
    coups_sans_prise(N),
    limite_nulle(L),
    N >= L.

%.......................................
% win(B, Mark)
%.......................................
% Vrai si le joueur qui a la marque x (joueur 1) ou o (joueur 2) a gagné sur le plateau B :
% c'est-à-dire si son adversaire n'a plus de pièce ou plus aucun coup possible.

win(B, x) :-
    game_over(2, B),
    !.

win(B, o) :-
    game_over(1, B),
    !.
