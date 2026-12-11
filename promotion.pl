%.......................................
% promote a pawn to Dame
%.......................................
% when a pawn reaches the last line, it promotes to a Dame !
% Remplace un x par X, un o par O, sinon ne change rien
to_dame(x, 'X') :- !.
to_dame(C, C).

to_dame_o(o, 'O') :- !.
to_dame_o(C, C).

promote([L1, L2, L3, L4, L5], [N1, L2, L3, L4, N5]) :-
    maplist(to_dame, L1, N1),
    maplist(to_dame_o, L5, N5).

test_promote :-
    promote([[x,v,o,x,v],
            [v,v,v,v,v],
            [v,v,x,v,v],
            [v,o,v,v,v],
            [o,x,o,o,v]], N),
    maplist(writeln, N).

