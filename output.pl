%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% OUTPUT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

output_players :-
    nl,
    player(1, V1),
    write('Player 1 is '),   %%% either human or computer
    write(V1),

    nl,
    player(2, V2),
    write('Player 2 is '),   %%% either human or computer
    write(V2),
    !
    .


output_winner(B) :-
    win(B,x),
    write('X wins.'),
    !
    .

output_winner(B) :-
    win(B,o),
    write('O wins.'),
    !
    .

output_winner(B) :-
    write('No winner.')
    .


output_board(B) :-
    nl,
    output_letters,
    output_lines(B),
    output_letters,
    !
    .

output_board :-
    board(B),
    output_board(B), !
    . 

output_letters :-
    write('  a   b   c   d   e   f   g   h   i   j'), nl
    .

output_interline :-
    write('+---+---+---+---+---+---+---+---+---+---+'), nl
    .

output_lines(B) :- output_lines2(B,1).

output_lines2(B,11) :- % bottom of the board
    output_interline
    .

output_lines2(B,A) :- % line A
    output_interline,
    output_line(B,A),
    A1 is A+1,
    output_lines2(B,A1)
    .

output_line(B,N) :- output_line2(B,N,1).

output_line2(B,N,11) :- % end of the line
    write('| '),
    N1 is 11-N,
    write(N1), 
    nl,
    !.

output_line2(B,N,A) :- % line N, column A
    output_square(B,N,A),
    A1 is A+1,
    output_line2(B,N,A1)
    .

output_square(B,L,C) :-
    1 is mod(L,2), % odd line +
    0 is mod(C,2), % even column = playable square
    C1 is C//2, % normalize to the 5-list index
    index(S,[L,C1]),
    square(B,S,M),
    write('| '),
    output_square2(S,M),
    write(' ')
    .

output_square(B,L,C) :-
    0 is mod(L,2), % even line +
    1 is mod(C,2), % odd column = playable square
    C1 is C//2+1, % normalize to the 5-list index (starts at 1)
    index(S,[L,C1]),
    square(B,S,M),
    write('| '),
    output_square2(S,M),
    write(' ')
    . 

output_square(B,L,C) :-
    % unplayable square
    1 is mod(L,2),
    1 is mod(C,2),
    write('|///');
    0 is mod(L,2),
    0 is mod(C,2),
    write('|///')
    . 

output_square2(S, E) :-
    blank_mark(E),
    write(' '), !              %%% if square is empty, empty space
    .

output_square2(S, M) :-
    write(M), !              %%% if square is marked, output the mark
    .

output_value(D,S,U) :-
    D == 1,
    nl,
    write('Square '),
    write(S),
    write(', utility: '),
    write(U), !
    .

output_value(D,S,U) :-
    true
    .

output_letter_line :-
    nl,
    write('    a   b   c   d   e   f   g   h   i   j'),
    . 

output_line :-
    nl,
    write('  +---+---+---+---+---+---+---+---+'),
    . 