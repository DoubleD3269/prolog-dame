%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% PSEUDORANDOMNUMBERS.PL : NOMBRES ALÉATOIRES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Repris du morpion d'origine (compatibilité avec d'autres compilateurs Prolog).
% random_seed/0 est appelé par initialize (dame.pl).
% random_int_1n/2 n'est plus utilisé : minimax utilise random_between/3 de SWI-Prolog.

%.......................................
% random_seed
%.......................................
% Initialise le générateur de nombres aléatoires
% (si aucune graine n'est donnée, l'heure courante serait utilisée)
%

random_seed :-
    random_seed(_),
    !
    .

random_seed(N) :-
    nonvar(N),
% Ne fait rien : SWI-Prolog initialise déjà son générateur aléatoire
    !
    .

random_seed(N) :-
    var(N),
% Ne fait rien : SWI-Prolog initialise déjà son générateur aléatoire
    !
    .

/*****************************************
 VERSION POUR D'AUTRES COMPILATEURS PROLOG (en commentaire)
******************************************

arity_prolog___random_seed(N) :-
    nonvar(N),
    randomize(N),
    !
    .

arity_prolog___random_seed(N) :-
    var(N),
    time(time(Hour,Minute,Second,Tick)),
    N is ( (Hour+1) * (Minute+1) * (Second+1) * (Tick+1)),
    randomize(N),
    !
    .

******************************************/



%.......................................
% random_int_1n
%.......................................
% renvoie un entier aléatoire entre 1 et N (NON UTILISÉ)
%
random_int_1n(N, V) :-
    V is random(N) + 1,
    !
    .

/*****************************************
 VERSION POUR D'AUTRES COMPILATEURS PROLOG (en commentaire)
******************************************

arity_prolog___random_int_1n(N, V) :-
    R is random,
    V2 is (R * N) - 0.5,
    float_text(V2,V3,fixed(0)),
    int_text(V4,V3),
    V is V4 + 1,
    !
    .

******************************************/
