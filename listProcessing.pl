%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% LIST PROCESSING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

member([V|T], V).
member([_|T], V) :- member(T,V).

append([], L, L).
append([H|T1], L2, [H|T3]) :- append(T1, L2, T3).


%.......................................
% set_item
%.......................................
% Given a list L, replace the item at position N with V
% return the new list in list L2
%

set_item(L, N, V, L2) :-
    set_item2(L, N, V, 1, L2)
    .
% recherche de l'indice de la sous liste dans la matrice
set_item2( [[], [], [], [], [], [], [], [], [], []], N, V, A, L2) :-
    % on a parcouru toute la matrice et on a trouve qd n vaut -1
    % si n vaut pas -1 on a pas trouve la case
    N == -1,
    L2 = [[], [], [], [], [], [], [], [], [], []]
    .

set_item2( [H|T1], N, V, A, [V1|T2] ) :-
    % verifier si on trouve la bonne sous liste
    index(N, [ A | _ ]), % qd on trouve la bonne sous liste
    set_item3( H, N, V, 1, V1), % on cherche la position ds la ss liste
    A1 is A + 1,
    set_item2( T1, -1, V, A1, T2 )
    .

set_item2( [H|T1], N, V, A, [H|T2] ) :-
% on incremente pour chercher le bon A (indice de ss liste)
    A1 is A + 1,
    set_item2( T1, N, V, A1, T2 )
    .
% parcourt pour la sous liste
set_item3( [], N, V, A, L2) :-
    N == -1,
    L2 = []
    .
% on reutilise le meme code que le morpion comme c'est une liste simple
set_item3( [_|T1], N, V, A, [V|T2] ) :-
    index(N, [_, A]),
    A1 is A + 1,
    set_item3( T1, -1, V, A1, T2 )
    .

set_item3( [H|T1], N, V, A, [H|T2] ) :-
    A1 is A + 1,
    set_item3( T1, N, V, A1, T2 )
    .

%.......................................
% get_item
%.......................................
% Given a list L, retrieve the item at position N and return it as value V
%

get_item(L, N, V) :-
    get_item2(L, N, 1, V)
    .

get_item2( [], _N, _A, V) :-
    V = [], !,
    fail
    .

get_item2( [H|_T], N, A, V) :-
    index(N, [ A | _ ]),
    get_item3(H, N, 1, V)
    .

get_item2( [_|T], N, A, V) :-
    A1 is A + 1,
    get_item2( T, N, A1, V)
    .

get_item3(L, N, A, V) :-
    V = [], !,
    fail
    .

get_item3( [H|_T], N, A, V) :-
    index(N, [ _ | A ]),
    V = H
    .

