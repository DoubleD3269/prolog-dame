%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% PROMOTION.PL : PROMOTION DES PIONS EN DAMES
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Promotion ................ to_dame/2, to_dame_o/2, promote/2
%   2. Test manuel (conservé) ... test_promote/0
%
% promote/2 est appelé par make_move après chaque coup complet (rafle comprise) :
% un pion qui ne fait que passer par la dernière ligne pendant une rafle n'est pas promu.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. PROMOTION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% to_dame(C, C2) / to_dame_o(C, C2)
%.......................................
% Remplace un x par X (resp. un o par O), sinon ne change rien.

to_dame(x, 'X') :- !.
to_dame(C, C).

to_dame_o(o, 'O') :- !.
to_dame_o(C, C).

%.......................................
% promote(B, B2)
%.......................................
% when a pawn reaches the last line, it promotes to a Dame !
% Les x arrivés sur la ligne 1 (rang 10) deviennent X,
% les o arrivés sur la ligne 10 (rang 1) deviennent O.

promote([L1, L2, L3, L4, L5, L6, L7, L8, L9, L10], [N1, L2, L3, L4, L5, L6, L7, L8, L9, N10]) :-
    maplist(to_dame, L1, N1),
    maplist(to_dame_o, L10, N10).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. TEST MANUEL (conservé)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% ?- test_promote. affiche le plateau après promotion.
% La promotion est aussi testée dans tests/run_tests.pl.

test_promote :-
    promote([[x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v],
            [x,v,o,x,v,x,v,o,x,v]], N),
    maplist(writeln, N).
