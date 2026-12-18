%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% LISTPROCESSING.PL : LISTES ET ACCÈS AU PLATEAU
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Prédicats de listes .......... member/2, append/3
%   2. Modifier une case ............ set_item/4
%   3. Lire une case ................ get_item/3
%
% Le plateau est une liste de 10 lignes de 10 cases ; une case est désignée
% par ses coordonnées [R, C] (ligne, colonne), numérotées à partir de 1.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. PRÉDICATS DE LISTES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% member(Liste, Element)
%.......................................
% Redéfinit le member/2 de la bibliothèque.

member([V|_], V).
member([_|T], V) :- member(T,V).

%.......................................
% append(L1, L2, L3)
%.......................................
% L3 est la concaténation de L1 et L2.

append([], L, L).
append([H|T1], L2, [H|T3]) :- append(T1, L2, T3).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. MODIFIER UNE CASE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% set_item(L, N, V, L2)
%.......................................
% Remplace par V la case de position N (paire d'indices [R, C]) du plateau L
% et renvoie le nouveau plateau L2.
% set_item2 cherche la bonne ligne (A = numéro de ligne courant),
% set_item3 cherche la bonne case dans cette ligne.
% Une fois la case remplacée, N vaut -1 : le reste est recopié tel quel.

set_item(L, N, V, L2) :- set_item2(L, N, V, 1, L2).

% recherche de l'indice de la sous liste dans la matrice
set_item2( [], N, _V, _A, L2) :-
    % on a parcouru toute la matrice : la case a été trouvée si N vaut -1
    % si N ne vaut pas -1, la case n'a pas été trouvée
    N == -1,
    L2 = [],
    !.

set_item2( [H|T1], N, V, A, [V1|T2] ) :-
    % est-ce la bonne ligne (sous-liste) ?
    N = [A,C], % la bonne ligne est trouvée
    set_item3( H, C, V, 1, V1), % on cherche la case dans cette ligne
    A1 is A + 1,
    set_item2( T1, -1, V, A1, T2 ),
    !.

set_item2( [H|T1], N, V, A, [H|T2] ) :-
% on passe à la ligne suivante (A = numéro de ligne)
    A1 is A + 1,
    set_item2( T1, N, V, A1, T2 ),
    !.

% parcours d'une ligne (sous-liste)
set_item3( [], N, _V, _A, L2) :-
    N == -1,
    L2 = [],
    !.

% la case cherchée : on la remplace par V, le reste de la ligne est recopié
set_item3( [_|T1], N, V, A, [V|T2] ) :-
    N = A,
    A1 is A + 1,
    set_item3( T1, -1, V, A1, T2 ),
    !.

set_item3( [H|T1], N, V, A, [H|T2] ) :-
    A1 is A + 1,
    set_item3( T1, N, V, A1, T2 ),
    !.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. LIRE UNE CASE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% get_item(L, N, V)
%.......................................
% Renvoie dans V le contenu de la case de position N (paire d'indices [R, C])
% du plateau L. Échoue si la case est hors du plateau.

get_item(L, N, V) :- get_item2(L, N, 1, V).

get_item2( [], _N, _A, V) :-
    V = [], !,
    fail
    .

get_item2( [H|_T], N, A, V) :-
    N = [A,C],
    !,
    get_item3(H, C, 1, V).

get_item2( [_H|T], N, A, V) :-
    A1 is A + 1,
    get_item2( T, N, A1, V),
    !.

get_item3([], _N, _A, V) :-
    V = [], !,
    fail
    .

get_item3( [H|_T], N, A, V) :-
    N = A,
    V = H,
    !.

get_item3( [_H|T], N, A, V) :-
    A1 is A + 1,
    get_item3( T, N, A1, V),
    !.
