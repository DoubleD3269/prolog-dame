%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% OUTPUT.PL : AFFICHAGE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Joueurs et résultat ...... output_players/0, output_winner/1
%   2. Plateau .................. output_board/0-1 et prédicats auxiliaires
%   3. Débogage de minimax ...... output_value/3
%   4. Non utilisé (conservé) ... output_letter_line/0, output_line/0


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. JOUEURS ET RÉSULTAT
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% output_players
%.......................................
% Affiche le type (human / computer) de chaque joueur.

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

%.......................................
% output_winner(B)
%.......................................
% Affiche le résultat de la partie. L'ordre des clauses compte :
% victoire de X, victoire de O, nulle, puis "No winner." en dernier recours.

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

output_winner(_) :-
    partie_nulle,
    limite_nulle(L),
    format('Draw: ~w moves in a row without capture.', [L]),
    !
    .

output_winner(_B) :-
    write('No winner.')
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. PLATEAU
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% output_board(B) / output_board
%.......................................
% Affiche le plateau B (ou le plateau courant board/1) avec les lettres
% des colonnes en haut et en bas, et le numéro de rang à droite de chaque ligne.

output_board(B) :-
    nl,
    output_letters,
    output_lines(B),
    output_letters,
    !.

output_board :-
    board(B),
    output_board(B),
    !.

output_letters :-
    write('  a   b   c   d   e   f   g   h   i   j'), nl
    .

output_interline :-
    write('+---+---+---+---+---+---+---+---+---+---+'), nl
    .

%.......................................
% output_lines(B) / output_line(B, N)
%.......................................
% Affiche les 10 lignes du plateau, puis chaque ligne case par case.

output_lines(B) :- output_lines2(B,1).

output_lines2(_B,11) :- % bottom of the board
    output_interline,
    !.

output_lines2(B,A) :- % line A
    output_interline,
    output_line(B,A),
    A1 is A+1,
    output_lines2(B,A1),
    !.

output_line(B,N) :- output_line2(B,N,1).

output_line2(_B,N,11) :- % end of the line
    write('| '),
    N1 is 11-N,
    write(N1),
    nl,
    !.

output_line2(B,N,A) :- % line N, column A
    output_square(B,N,A),
    A1 is A+1,
    output_line2(B,N,A1),
    !.

%.......................................
% output_square(B, R, C)
%.......................................
% Affiche une case : vide ("   "), non jouable ("///") ou la pièce qu'elle contient.

output_square(B,R,C) :-
    get_item(B,[R,C],M),
    write('|'),
    output_square2(M),
    !.

output_square2(E) :-
    blank_mark(E),
    write('   '),              %%% if square is empty, empty space
    !.

output_square2(U) :-
    unplayable_mark(U),
    write('///'),             %%% if square is unplayable,
    !.

output_square2(M) :-
    write(' '),
    write(M),
    write(' '),              %%% if square is marked, output the mark
    !.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. DÉBOGAGE DE MINIMAX
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% output_value(D, S, U)
%.......................................
% Affiche la valeur U du coup S évalué par minimax, au premier niveau (D = 1) seulement.

output_value(D,S,U) :-
    D == 1,
    nl,
    write('Square '),
    write(S),
    write(', utility: '),
    write(U), !
    .

output_value(_D,_S,_U) :-
    true
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 4. NON UTILISÉ (conservé)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Restes d'une ancienne version de l'affichage (plateau 8 colonnes) : plus appelés nulle part.

output_letter_line :-
    nl,
    write('    a   b   c   d   e   f   g   h   i   j'),
    !.

output_line :-
    nl,
    write('  +---+---+---+---+---+---+---+---+'),
    !.
