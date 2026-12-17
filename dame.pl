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

inverse_player(1, 2).
inverse_player(2, 1).

player_mark(1, 'x').    %%% the mark for the given player
player_mark(1, 'X').
player_mark(2, 'o').
player_mark(2, 'O').

opponent_mark(1, 'o').  %%% shorthand for the inverse mark of the given player
opponent_mark(1, 'O').
opponent_mark(2, 'x').
opponent_mark(2, 'X').

dame('X').
dame('O').

blank_mark('e').        %%% the mark used in an empty square
unplayable_mark('u').   %%% mark used in an unplayable square

maximizing(1).        %%% the player playing x is always trying to maximize the utility of the board position
minimizing(2).        %%% the player playing o is always trying to minimize the utility of the board position
max_depth(5).           %%% the depth of the minimax search

%%% Règle de nulle : la partie est nulle après limite_nulle(N) coups consécutifs sans prise
%%% (tous joueurs confondus). Évite les parties sans fin entre dames.
:- dynamic coups_sans_prise/1.  %%% nombre de coups consécutifs joués sans prise
limite_nulle(50).               %%% choix arbitraire : 50 coups (25 par joueur), à ajuster

% direction(DR, DC) : les 4 diagonales
direction(-1, -1).    % haut-gauche
direction(-1,  1).    % haut-droite
direction(1, -1).     % bas-gauche
direction(1,  1).     % bas-droite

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
    retractall(coups_sans_prise(_)),  %%% règle de nulle : compteur remis à zéro
    assertz(coups_sans_prise(0)),
    blank_mark(E),
    unplayable_mark(U),
    asserta( board([[ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    ['o', U ,'o', U ,'o', U ,'o', U ,'o', U ],
                    [ U ,'o', U ,'o', U ,'o', U ,'o', U ,'o'],
                    ['o', U ,'o', U ,'o', U ,'o', U ,'o', U ],
                    [ U , E , U , E , U , E , U , E , U , E ],
                    [ E , U , E , U , E , U , E , U , E , U ],
                    [ U ,'x', U ,'x', U ,'x', U ,'x', U ,'x'],
                    ['x', U ,'x', U ,'x', U ,'x', U ,'x', U ],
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
    retractall(coups_sans_prise(_)),
    read_play_again(V), !,
    (V == "Y" ; V == "y"),
    !,
    run
    .

% Lit une ligne sur l'entrée standard.
% En fin d'entrée (Ctrl-D ou fichier terminé), read_line_to_string renvoie
% l'atome end_of_file à chaque appel : on arrête le programme au lieu de
% boucler indéfiniment sur "Please make a valid move."
read_input(S) :-
    read_line_to_string(user_input, S0),
    (   S0 == end_of_file
    ->  nl, write('End of input, game aborted.'), nl,
        halt
    ;   normalize_space(string(S), S0) % Supprime les espaces parasites (ex: "x " -> "x")
    ).

read_play_again(V) :-
    nl,
    nl,
    write('Play again (Y/N)? '),
    read_input(V),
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
    read_input(N),
    set_players(N)
    .

set_players("0") :-
    asserta( player(1, computer) ),
    asserta( player(2, computer) ), !
    .

set_players("1") :-
    nl,
    write('Is human playing X or O (X moves first)? '),
    read_input(M),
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
    (M == "x" ; M == "X"),
    asserta( player(1, human) ),
    asserta( player(2, computer) ), 
    !.

human_playing(M) :-
    (M == "o" ; M == "O"),
    asserta( player(1, computer) ),
    asserta( player(2, human) ), 
    !.

human_playing(_M) :-
    nl,
    write('Please enter X or O.'),
    set_players("1")
    . % <-- "1" en string (et non 1 en entier) pour la cohérence !


play(P) :-
    board(B), !,
    output_board(B), !,
    not(game_over(P, B)), !,
    \+ partie_nulle, !,          %%% règle de nulle : trop de coups sans prise
    make_move(P, B), !,
    next_player(P, P2), !,
    play(P2), !
    .

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% End of program
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

