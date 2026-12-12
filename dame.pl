%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Hexanôme 14
%%% Final Project
%%% Due December 18, 2026
%%% Source : https://github.com/DoubleD3269/prolog-dame
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% A Prolog Implementation of Checkers
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

/*

The following conventions are used in this program...

Single letter variables represent:

L - a list
N - a number, position, index, or counter
V - a value (usually a string)
A - an accumulator
H - the head of a list
T - the tail of a list

For this implementation, these single letter variables represent:

P - a player number (1 or 2)
B - the board (a 50 item list representing a 5x10 matrix)
    each "square" on the board can contain one of 3 values: x ,o, or e (for empty)
C - the coordinates of a square on the board ((0, 0); ...; (5, 5))
M - a mark on a square (x or o)
E - the mark used to represent an empty square ('e').
U - the utility value of a board position
R - a random number
D - the depth of the minimax search tree (for outputting utility values, and for debugging)

Variables with a numeric suffix represent a variable based on another variable.
(e.g. B2 is a new board position based on B)

For predicates, the last variable is usually the "return" value.
(e.g. opponent_mark(P,M), returns the opposing mark in variable M)

Predicates with a numeric suffix represent a "nested" predicate.

e.g. myrule2(...) is meant to be called from myrule(...)
     and myrule3(...) is meant to be called from myrule2(...)


There are only two assertions that are used in this implementation

asserta( board(B) ) - the current board
asserta( player(P, Type) ) - indicates which players are human/computer.

*/
:- use_module(library(readutil)).
:- load_files(['gameOver.pl', 'listProcessing.pl', 'minimax.pl', 'move.pl', 'output.pl', 'pseudoRandomNumbers.pl', 'promotion.pl'],[if(not_loaded)]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     FACTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

next_player(1, 2).      %%% determines the next player after the given player
next_player(2, 1).

inverse_mark('x', 'o'). %%% determines the opposite of the given mark
inverse_mark('o', 'x').

player_mark(1, 'x').    %%% the mark for the given player
player_mark(2, 'o').

opponent_mark(1, 'o').  %%% shorthand for the inverse mark of the given player
opponent_mark(2, 'x').

blank_mark('e').        %%% the mark used in an empty square
unplayable_mark('u').   %%% mark used in an unplayable square

maximizing('x').        %%% the player playing x is always trying to maximize the utility of the board position
minimizing('o').        %%% the player playing o is always trying to minimize the utility of the board position

from_coords(_,[]) :- !,fail.
to_coords("",_) :- !,fail.

from_coords(String,[R,C]) :- % cas coordonnées connues, string à déduire
    R < 11,
    R > 0,
    letter_to_column(H,C),
    IR is 11-R, % Les lignes de la liste et la numérotation du plateau sont inversées
    number_string(IR,SR), % SR vaut le numéro de ligne en string (même 10), converti en nombre dans IR
    string_chars(SR,T), % T contient le numéro de ligne (1 ou 2 chiffres), on veut éviter de séparer 10 en [1,0]
    string_chars(String,[H|T]), % prend la string et la découpe en une liste
    !. 

to_coords(String,[R,C]) :- % cas string connu, coordonnées à déduire
    string_chars(String,[H|T]), % prend la string et la découpe en une liste
    string_chars(SR,T), % T contient le numéro de ligne (1 ou 2 chiffres), on veut éviter de séparer 10 en [1,0]
    number_string(IR,SR), % SR vaut le numéro de ligne en string (même 10), converti en nombre dans IR
    R is 11-IR, % Les lignes de la liste et la numérotation du plateau sont inversées
    R < 11,
    R > 0,
    letter_to_column(H,C),
    !.


letter_to_column('a',1).
letter_to_column('b',2).
letter_to_column('c',3).
letter_to_column('d',4).
letter_to_column('e',5).
letter_to_column('f',6).
letter_to_column('g',7).
letter_to_column('h',8).
letter_to_column('i',9).
letter_to_column('j',10).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%     MAIN PROGRAM
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

run :-
    hello,          %%% Display welcome message, initialize game

    play(1),        %%% Play the game starting with player 1

    goodbye         %%% Display end of game message
    .

run :-
    goodbye
    .


hello :-
    initialize,
%    cls,
    nl,
    nl,
    nl,
    write('Welcome to Checkers.'),
    read_players,
    output_players
    .

initialize :-
    random_seed,          %%% use current time to initialize random number generator
    blank_mark(E),
    unplayable_mark(U),
    asserta( board([[ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    ['o', U ,'o', U ,'o', U ,'o', U ,'o', U ],
                    [ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    [ E , U , E , U , E , U , E , U , E , U ],
                    [ U , E , U , E , U , E , U , E , U , E ],
                    [ E , U , E , U , E , U , E , U , E , U ],
                    [ U ,'x', U , E , U , E , U , E , U , E ],
                    [ E , U ,'x', U ,'x', U ,'x', U ,'x', U ],
                    [ U ,'x', U ,'x', U ,'x', U ,'x', U ,'x'],
                    ['x', U ,'x', U ,'x', U ,'x', U ,'x', U ]]) )  %%% create a new board
    .

goodbye :-
    board(B),
    nl,
    nl,
    write('Game over: '),
    output_winner(B),
    retract(board(_)),
    retract(player(_,_)),
    read_play_again(V), !,
    (V == 'Y' ; V == 'y'),
    !,
    run
    .

read_play_again(V) :-
    nl,
    nl,
    write('Play again (Y/N)? '),
    read_line_to_string(user_input,V),
    (V == "y" ; V == "Y" ; V == "n" ; V == "N"), !
    .

read_play_again(V) :-
    nl,
    nl,
    write('Please enter Y or N.'),
    read_play_again(V)
    .


read_players :-
    nl,
    nl,
    write('Number of human players? '),
    read_line_to_string(user_input,N),
    set_players(N)
    .

set_players("0") :-
    asserta( player(1, computer) ),
    asserta( player(2, computer) ), !
    .

set_players("1") :-
    nl,
    write('Is human playing X or O (X moves first)? '),
    read_line_to_string(user_input,M),
    human_playing(M), !
    .

set_players("2") :-
    asserta( player(1, human) ),
    asserta( player(2, human) ), !
    .

set_players(N) :-
    nl,
    write('Please enter 0, 1, or 2.'),
    read_players
    .


human_playing(M) :-
    (M == 'x' ; M == 'X'),
    asserta( player(1, human) ),
    asserta( player(2, computer) ), !
    .

human_playing(M) :-
    (M == 'o' ; M == 'O'),
    asserta( player(1, computer) ),
    asserta( player(2, human) ), !
    .

human_playing(M) :-
    nl,
    write('Please enter X or O.'),
    set_players(1)
    .


play(P) :-
    board(B), !,
    output_board(B), !,
    not(game_over(P, B)), !,
    make_move(P, B), !,
    next_player(P, P2), !,
    play(P2), !
    .

%.......................................
% square
%.......................................
% The mark in a square(N) corresponds to an item in a list, as follows:

square([[M,_,_,_,_],_,_,_,_,_,_,_,_,_],'B10',M).
square([[_,M,_,_,_],_,_,_,_,_,_,_,_,_],'D10',M).
square([[_,_,M,_,_],_,_,_,_,_,_,_,_,_],'F10',M).
square([[_,_,_,M,_],_,_,_,_,_,_,_,_,_],'H10',M).
square([[_,_,_,_,M],_,_,_,_,_,_,_,_,_],'J10',M).

square([_,[M,_,_,_,_],_,_,_,_,_,_,_,_],'A9',M).
square([_,[_,M,_,_,_],_,_,_,_,_,_,_,_],'C9',M).
square([_,[_,_,M,_,_],_,_,_,_,_,_,_,_],'E9',M).
square([_,[_,_,_,M,_],_,_,_,_,_,_,_,_],'G9',M).
square([_,[_,_,_,_,M],_,_,_,_,_,_,_,_],'I9',M).

square([_,_,[M,_,_,_,_],_,_,_,_,_,_,_],'B8',M).
square([_,_,[_,M,_,_,_],_,_,_,_,_,_,_],'D8',M).
square([_,_,[_,_,M,_,_],_,_,_,_,_,_,_],'F8',M).
square([_,_,[_,_,_,M,_],_,_,_,_,_,_,_],'H8',M).
square([_,_,[_,_,_,_,M],_,_,_,_,_,_,_],'J8',M).

square([_,_,_,[M,_,_,_,_],_,_,_,_,_,_],'A7',M).
square([_,_,_,[_,M,_,_,_],_,_,_,_,_,_],'C7',M).
square([_,_,_,[_,_,M,_,_],_,_,_,_,_,_],'E7',M).
square([_,_,_,[_,_,_,M,_],_,_,_,_,_,_],'G7',M).
square([_,_,_,[_,_,_,_,M],_,_,_,_,_,_],'I7',M).

square([_,_,_,_,[M,_,_,_,_],_,_,_,_,_],'B6',M).
square([_,_,_,_,[_,M,_,_,_],_,_,_,_,_],'D6',M).
square([_,_,_,_,[_,_,M,_,_],_,_,_,_,_],'F6',M).
square([_,_,_,_,[_,_,_,M,_],_,_,_,_,_],'H6',M).
square([_,_,_,_,[_,_,_,_,M],_,_,_,_,_],'J6',M).

square([_,_,_,_,_,[M,_,_,_,_],_,_,_,_],'A5',M).
square([_,_,_,_,_,[_,M,_,_,_],_,_,_,_],'C5',M).
square([_,_,_,_,_,[_,_,M,_,_],_,_,_,_],'E5',M).
square([_,_,_,_,_,[_,_,_,M,_],_,_,_,_],'G5',M).
square([_,_,_,_,_,[_,_,_,_,M],_,_,_,_],'I5',M).

square([_,_,_,_,_,_,[M,_,_,_,_],_,_,_],'B4',M).
square([_,_,_,_,_,_,[_,M,_,_,_],_,_,_],'D4',M).
square([_,_,_,_,_,_,[_,_,M,_,_],_,_,_],'F4',M).
square([_,_,_,_,_,_,[_,_,_,M,_],_,_,_],'H4',M).
square([_,_,_,_,_,_,[_,_,_,_,M],_,_,_],'J4',M).

square([_,_,_,_,_,_,_,[M,_,_,_,_],_,_],'A3',M).
square([_,_,_,_,_,_,_,[_,M,_,_,_],_,_],'C3',M).
square([_,_,_,_,_,_,_,[_,_,M,_,_],_,_],'E3',M).
square([_,_,_,_,_,_,_,[_,_,_,M,_],_,_],'G3',M).
square([_,_,_,_,_,_,_,[_,_,_,_,M],_,_],'I3',M).

square([_,_,_,_,_,_,_,_,[M,_,_,_,_],_],'B2',M).
square([_,_,_,_,_,_,_,_,[_,M,_,_,_],_],'D2',M).
square([_,_,_,_,_,_,_,_,[_,_,M,_,_],_],'F2',M).
square([_,_,_,_,_,_,_,_,[_,_,_,M,_],_],'H2',M).
square([_,_,_,_,_,_,_,_,[_,_,_,_,M],_],'J2',M).

square([_,_,_,_,_,_,_,_,_,[M,_,_,_,_]],'A1',M).
square([_,_,_,_,_,_,_,_,_,[_,M,_,_,_]],'C1',M).
square([_,_,_,_,_,_,_,_,_,[_,_,M,_,_]],'E1',M).
square([_,_,_,_,_,_,_,_,_,[_,_,_,M,_]],'G1',M).
square([_,_,_,_,_,_,_,_,_,[_,_,_,_,M]],'I1',M).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% End of program
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

