%.......................................
% promote a pawn to Dame
%.......................................
% when a pawn reaches the last line, it promotes to a Dame !
% Remplace un x par X, un o par O, sinon ne change rien
to_dame(x, 'X') :- !.
to_dame(C, C).

to_dame_o(o, 'O') :- !.
to_dame_o(C, C).

promote([L1, L2, L3, L4, L5, L6, L7, L8, L9, L10], [N1, L2, L3, L4, L5, L6, L7, L8, L9, N10]) :-
    maplist(to_dame, L1, N1),
    maplist(to_dame_o, L10, N10).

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

