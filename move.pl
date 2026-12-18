%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% MOVE.PL : LES COUPS DU JEU
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Appliquer un coup sur le plateau ............ move/4, parcourt_dame/6
%   2. Jouer un tour (humain ou ordinateur) ........ make_move/2, make_move2/4, appliquer_coup_ordinateur/5
%   3. Règle de nulle : compteur de coups .......... maj_coups_sans_prise/1
%   4. Rafles (prises enchaînées) .................. continuer_rafle/4 (humain), rafle_ordinateur/5
%   5. Valider le coup d'une pièce ................. valid_pawn/4
%   6. Prise obligatoire / reste-t-il un coup ? .... player_can_capture/2, player_can_play/2
%   7. Tous les coups légaux d'un joueur ........... available_move/4, available_moves/3
%   8. Pions : déplacements ........................ valid_pawn_move/4, valid_pawn_move2/6
%   9. Pions : prises .............................. pawn_capture/7, valid_pawn_capture/4
%  10. Dames : déplacements ........................ case_libre/2, dame_atteint/5, valid_dame_move/3
%  11. Dames : prises .............................. dame_prend/7, valid_dame_capture/4
%  12. Code non utilisé (conservé) ................. computer_can_move/3, computer_can_capture/3, moves/2
%
% Conventions :
%   - une case est notée [R, C] : ligne R (1 = rang 10, en haut) et colonne C (1 = a) ;
%   - pour le joueur, une case est une chaîne : "d4" (voir to_coords / from_coords dans dame.pl) ;
%   - un coup est une liste [Départ, Arrivée] de chaînes, ex. ["d4", "e5"] ;
%   - les pièces : x / o pions, X / O dames, e case vide, u case non jouable.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. APPLIQUER UN COUP SUR LE PLATEAU
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% move(B, [SD, SA], M, B3)
%.......................................
% Applique le coup SD -> SA de la pièce M sur le plateau B et renvoie B3.
% Valable pour tous les coups (pion ou dame, déplacement ou prise, toute distance) :
% on parcourt la diagonale du départ à l'arrivée en vidant chaque case traversée
% (la pièce prise s'il y en a une), puis on pose M sur l'arrivée.
% Le coup doit avoir été validé avant (valid_pawn) : move/4 ne vérifie rien.
% Prédicat pur (sans effet de bord) : minimax l'utilise aussi pour simuler des coups.

move(B, [SD, SA], M, B3) :-
    to_coords(SD, CD),
    to_coords(SA, CA),
    CD = [RD, ColD],
    CA = [RA, ColA],
    DirR is sign(RA - RD),
    DirC is sign(ColA - ColD),
    parcourt_dame(B, CA, DirR, DirC, CD, B2),
    set_item(B2, CA, M, B3),
    !.

%.......................................
% parcourt_dame(B, CA, DirR, DirC, Pos, B2)
%.......................................
% Parcourt la diagonale depuis Pos dans la direction (DirR, DirC) jusqu'à l'arrivée CA,
% en vidant chaque case (départ compris, arrivée non comprise).

% cas d'arrêt : on est sur la case d'arrivée, le plateau ne change plus
parcourt_dame(B, CA, _ , _ , Pos, B2) :-
    Pos = CA,
    B = B2,
    !.

% cas récursif : on vide la case courante, puis on avance d'un pas
parcourt_dame(B, CA, DirR, DirC, Pos, B3) :-
    blank_mark(E),
    Pos = [PosR, PosC],
    set_item(B, [PosR, PosC], E, B2),
    PosR1 is PosR + DirR,
    PosC1 is PosC + DirC,
    parcourt_dame(B2, CA, DirR, DirC, [PosR1, PosC1], B3)
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. JOUER UN TOUR (HUMAIN OU ORDINATEUR)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% make_move(P, B)
%.......................................
% Fait jouer le joueur P (humain ou ordinateur) sur le plateau B,
% applique la promotion, enregistre le nouveau plateau (board/1)
% et met à jour le compteur de la règle de nulle.

make_move(P, B) :-
    player(P, Type),
    % prise obligatoire : si une prise est possible avant le coup, le coup joué en est une
    ( player_can_capture(B, P) -> Prise = oui ; Prise = non ),

    make_move2(Type, P, B, B1),
    promote(B1, B2),          % un pion arrivé sur la dernière ligne devient une dame

    retract( board(_) ),
    asserta( board(B2) ),
    maj_coups_sans_prise(Prise)   % règle de nulle
    .

%.......................................
% make_move2(Type, P, B, B2)
%.......................................
% Demande un coup au joueur P selon son type (human, ou computer(Niveau)) et l'applique.
% Le type est enregistré par le menu (dame.pl) : c'est l'unification sur computer(facile),
% computer(moyen) ou computer(difficile) qui choisit la bonne clause.

% humain : choisit une pièce, puis une arrivée parmi les coups valides ;
% après une prise, la rafle continue tant que la même pièce peut prendre
make_move2(human, P, B, B3) :-
    nl,
    nl,
    write('Player '),
    write(P),
    write(' pick a pawn :'),
    read_input(SD),
    valid_pawn(SD,B,P,LSA),
    to_coords(SD, CD),
    get_item(B, CD, M), % la pièce déplacée garde sa marque (pion x/o ou dame X/O)
    write(' move? '),
    read_input(SA),
    member(LSA,SA),
    ( player_can_capture(B, P)
        -> move(B, [SD, SA], M, B2),
           to_coords(SA, CA),
           continuer_rafle(B2, CA, P, B3), !
        ;
        move(B, [SD, SA], M, B3)
    ), !
    .

% humain : saisie invalide, on redemande
make_move2(human, P, B, B2) :-
    nl,
    nl,
    (   player_can_capture(B, P)
    ->  write('Please make a valid move (capture is mandatory).')
    ;   write('Please make a valid move.')
    ),
    make_move2(human,P,B,B2)
    .

% ordinateur, niveau facile : un coup légal au hasard
% (available_moves gère les dames et la prise obligatoire)
make_move2(computer(facile), P, B, B2) :-
    nl,
    nl,
    write('Computer (easy) is choosing a move...'),
    available_moves(B, P, Coups),
    random_member([SD, SA], Coups),
    appliquer_coup_ordinateur(facile, P, B, [SD, SA], B2)
    .

% ordinateur, niveau moyen : minimax (voir minimax.pl, parties 1 à 4)
make_move2(computer(moyen), P, B, B2) :-
    profondeur(moyen, D),
    retractall(max_depth(_)),
    assertz(max_depth(D)),
    nl,
    nl,
    write('Computer (medium) is thinking about next move...'),
    minimax(0, B, P, [SD,SA], _U),
    appliquer_coup_ordinateur(moyen, P, B, [SD, SA], B2)
    .

% ordinateur, niveau difficile : minimax avec élagage alpha-bêta et
% heuristique améliorée (voir minimax.pl, parties 5 et 6)
make_move2(computer(difficile), P, B, B2) :-
    profondeur(difficile, D),
    retractall(max_depth(_)),
    assertz(max_depth(D)),
    nl,
    nl,
    write('Computer (hard) is thinking about next move...'),
    alphabeta(0, B, P, -100000, 100000, [SD,SA], _U),
    appliquer_coup_ordinateur(difficile, P, B, [SD, SA], B2)
    .

%.......................................
% appliquer_coup_ordinateur(Niveau, P, B, [SD, SA], B2)
%.......................................
% Applique et affiche le coup choisi par l'ordinateur P (la pièce est lue sur la case
% de départ). Si c'est une prise, la rafle continue automatiquement (rafle_ordinateur).

appliquer_coup_ordinateur(Niveau, P, B, [SD, SA], B2) :-
    % prise obligatoire : si une prise est possible avant le coup, le coup joué en est une
    ( player_can_capture(B, P) -> Prise = oui ; Prise = non ),
    to_coords(SD, CD),
    get_item(B, CD, M),
    move(B, [SD, SA], M, B1),
    afficher_coup_ordinateur(M, SD, SA),
    (   Prise == oui
    ->  to_coords(SA, CA),
        rafle_ordinateur(Niveau, P, B1, CA, B2)
    ;   B2 = B1
    ).

%.......................................
% rafle_ordinateur(Niveau, P, B, CA, B2)
%.......................................
% Tant que la pièce de l'ordinateur en CA peut encore prendre, elle enchaîne une prise
% (choisie par choisir_suite_rafle). Même règle que continuer_rafle pour un humain.

% la pièce peut encore prendre : elle saute, puis on continue depuis l'arrivée
rafle_ordinateur(Niveau, P, B, CA, B2) :-
    get_item(B, CA, M),
    (dame(M) -> valid_dame_capture(CA, B, P, L) ; valid_pawn_capture(CA, B, P, L)),
    L \= [],
    !,
    from_coords(SD, CA),
    choisir_suite_rafle(Niveau, P, B, SD, M, L, SA),
    move(B, [SD, SA], M, B1),
    afficher_coup_ordinateur(M, SD, SA),
    to_coords(SA, CA1),
    rafle_ordinateur(Niveau, P, B1, CA1, B2).

% plus aucune prise possible : la rafle est finie
rafle_ordinateur(_Niveau, _P, B, _CA, B).

%.......................................
% choisir_suite_rafle(Niveau, P, B, SD, M, L, SA)
%.......................................
% Choisit l'arrivée SA de la prise suivante parmi les arrivées possibles L.

% facile : au hasard
choisir_suite_rafle(facile, _P, _B, _SD, _M, L, SA) :-
    !,
    random_member(SA, L).

% moyen / difficile : la prise qui donne la meilleure position (heuristique améliorée)
choisir_suite_rafle(_Niveau, P, B, SD, M, L, SA) :-
    findall(V-S, (member(L, S), move(B, [SD, S], M, B1), utility_avancee(B1, V)), VS),
    keysort(VS, Tri),                           % valeurs croissantes
    (   maximizing(P)
    ->  last(Tri, _-SA)                         % x (joueur 1) prend la plus grande valeur
    ;   Tri = [_-SA|_]                          % o (joueur 2) prend la plus petite
    ).

%.......................................
% afficher_coup_ordinateur(M, SD, SA)
%.......................................

afficher_coup_ordinateur(M, SD, SA) :-
    nl,
    nl,
    write('Computer moves '),
    write(M),
    write(' from '),
    write(SD),
    write(' to '),
    write(SA),
    write('.')
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. RÈGLE DE NULLE : COMPTEUR DE COUPS SANS PRISE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% maj_coups_sans_prise(Prise)
%.......................................
% Remet le compteur coups_sans_prise/1 à 0 après une prise, sinon l'augmente de 1.
% Seul make_move modifie ce compteur : move/4 reste pur, car minimax l'appelle sur des coups simulés.
% (déclaration du compteur et de la limite : dame.pl ; test de nulle : partie_nulle dans gameOver.pl)

maj_coups_sans_prise(oui) :-
    !,
    retractall(coups_sans_prise(_)),
    assertz(coups_sans_prise(0)).
maj_coups_sans_prise(non) :-
    ( retract(coups_sans_prise(N)) -> true ; N = 0 ),   % 0 si le compteur n'existe pas encore
    N1 is N + 1,
    assertz(coups_sans_prise(N1)).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 4. RAFLES (PRISES ENCHAÎNÉES)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% continuer_rafle(B, CD, P, B3)
%.......................................
% Après une prise, la pièce en CD doit continuer à prendre tant qu'elle le peut.
% Saisie case par case : on redemande une arrivée au joueur P à chaque prise.
% Simplification : chaque pièce prise est retirée immédiatement (et non en fin de rafle).

% cas d'arrêt : la pièce ne peut plus prendre, la rafle est finie
continuer_rafle(B, CD, P, B3) :-
    get_item(B, CD, V),
    (dame(V) -> valid_dame_capture(CD,B,P,LSA) ; valid_pawn_capture(CD, B, P, LSA)),
    LSA = [],
    B = B3,
    !.

% cas récursif : afficher, lire l'arrivée, vérifier, appliquer la prise, continuer ;
% une saisie invalide redemande sans repartir du début du coup
continuer_rafle(B, CD, P, B3) :-
    output_board(B),
    nl,
    nl,
    write('Player '),
    write(P),
    write(' must play again : capture is still possible.'),
    nl,
    from_coords(SD, CD),
    valid_pawn(SD,B,P,LSA),
    get_item(B, CD, M), % la pièce déplacée garde sa marque (pion x/o ou dame X/O)
    write(' move? '),
    read_input(SA),
    (
    member(LSA,SA)
        -> move(B, [SD, SA], M, B2),
           to_coords(SA, CA),
           continuer_rafle(B2, CA, P, B3)
    ;
    nl,
    write('Please make a valid move (capture is mandatory).'),
    continuer_rafle(B,CD,P,B3)
    )
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 5. VALIDER LE COUP D'UNE PIÈCE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% valid_pawn(SD, B, P, LSA)
%.......................................
% SD : case de départ (chaîne), B : plateau, P : joueur,
% LSA : liste des cases d'arrivée possibles pour la pièce en SD.
% Échoue si la case ne contient pas une pièce du joueur P.
% Prise obligatoire : si la pièce peut prendre, seules ses prises sont proposées ;
% si elle ne peut pas prendre mais qu'une autre pièce du joueur le peut, elle est refusée.

% la pièce est un pion
valid_pawn(SD, B, P, LSA) :- % SD=StringDepart B=board, P=player, LSA=ListeCoupsPossibles
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    \+ dame(V),
    (
        valid_pawn_capture(CD, B, P, []),   % ce pion ne peut pas prendre
        \+ player_can_capture(B, P),        % et aucun autre pion du joueur non plus
        valid_pawn_move(CD, B, P, LSA), !
        ;
        valid_pawn_capture(CD, B, P, LSA),
        LSA \= [], !
    )
    .

% la pièce est une dame
valid_pawn(SD, B, P, LSA) :- % SD=StringDepart B=board, P=player, LSA=ListeCoupsPossibles
    to_coords(SD,CD),
    get_item(B, CD, V),
    player_mark(P, V),
    dame(V),
    (
        valid_dame_capture(CD, B, P, []),   % cette dame ne peut pas prendre
        \+ player_can_capture(B, P),        % et aucun autre pion du joueur non plus
        valid_dame_move(CD, B, LSA), !
        ;
        valid_dame_capture(CD, B, P, LSA),
        LSA \= [], !
    )
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 6. PRISE OBLIGATOIRE / RESTE-T-IL UN COUP ?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% player_can_capture(B, P)
%.......................................
% Vrai si au moins une pièce (pion ou dame) du joueur P peut faire une prise.

player_can_capture(B, P) :-
    between(1, 10, R),
    between(1, 10, C),
    get_item(B, [R, C], V),
    player_mark(P, V),
   (   dame(V)
    ->  valid_dame_capture([R, C], B, P, L)     % c'est une dame
    ;   valid_pawn_capture([R, C], B, P, L)     % c'est un pion
    ),

    L \= [],
    !.

%.......................................
% player_can_play(B, P)
%.......................................
% Vrai si le joueur P a au moins un coup légal (utilisé par game_over/2).
% S'arrête dès le premier coup trouvé (plus rapide que available_moves/3).

player_can_play(B,P):-
    between(1, 10, R),
    between(1, 10, C),
    from_coords(SD,[R,C]),
    valid_pawn(SD,B,P,L),
    L \= [],
    !.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 7. TOUS LES COUPS LÉGAUX D'UN JOUEUR (utilisé par minimax)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% available_move(B, P, SD, SA)
%.......................................
% Réussit une fois par coup légal du joueur P, de la case SD vers la case SA
% (chaînes, ex. "d4" et "e5").
% valid_pawn gère déjà les pions, les dames et la prise obligatoire :
% si une prise existe, les pièces qui ne peuvent pas prendre sont refusées.

available_move(B, P, SD, SA) :-
    between(1, 10, R),
    between(1, 10, C),
    from_coords(SD, [R, C]),
    valid_pawn(SD, B, P, LSA),
    member(LSA, SA).              % member du projet : member(Liste, Element)

%.......................................
% available_moves(B, P, LMoves)
%.......................................
% Liste triée et sans doublons de tous les coups légaux [SD, SA] du joueur P.
% Échoue si P n'a aucun coup (contrairement à findall, setof échoue quand il n'y a aucune solution).

available_moves(B, P, LMoves) :-
    setof([SD, SA], available_move(B, P, SD, SA), LMoves).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 8. PIONS : DÉPLACEMENTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% valid_pawn_move(CD, B, P, LSA)
%.......................................
% Cases où le pion en CD peut se déplacer sans prise : une case en diagonale,
% vers l'avant uniquement (J1 / x monte vers la ligne 1, J2 / o descend vers la ligne 10).
% valid_pawn_move2 essaie la gauche (K = 0) puis la droite (K = 1) avec un accumulateur A.

valid_pawn_move(CD, B, P, LSA) :- valid_pawn_move2(CD, B, P, [], 0, LSA).

% fin : les deux côtés ont été testés, l'accumulateur devient le résultat
valid_pawn_move2(_CD, _B, _P, LSA, 2, LSA) :- !.


valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche: pas de case existante à gauche
    K = 0, % à gauche
    CD = [_R,C],
    C = 1,
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à droite: pas de case existante à droite
    K = 1, % à droite
    CD = [_R,C],
    C = 10,
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

% --- Joueur 1 (x, monte le plateau) ---

valid_pawn_move2(CD, B, P, _A, _K, LSA) :- % J1 sur la dernière ligne : pas de move en avant possible
    P = 1, % J1 remonte le plateau
    CD = [R,_C],
    R = 1,
    valid_pawn_move2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move possible à gauche pour J1
    K = 0, % à gauche
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move possible à droite pour J1
    K = 1, % à droite
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche pour J1
    K = 0, % à gauche
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move impossible à droite pour J1
    K = 1, % à droite
    P = 1,
    CD=[R, C],
    R1 is R-1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

% --- Joueur 2 (o, descend le plateau) ---

valid_pawn_move2(CD, B, P, _A, _K, LSA) :- % J2 sur la dernière ligne : pas de move en avant possible
    P = 2, % J2 descend le plateau
    CD = [R,_C],
    R = 10,
    valid_pawn_move2(CD, B, P, LSA, 2, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move possible à gauche pour J2
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move possible à droite pour J2
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    blank_mark(V),
    from_coords(S,[R1,C1]),
    append(A, [S], A1),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A1, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :- %move impossible à gauche pour J2
    K = 0, % à gauche
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C-1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.

valid_pawn_move2(CD, B, P, A, K, LSA) :-  %move impossible à droite pour J2
    K = 1, % à droite
    P = 2,
    CD=[R, C],
    R1 is R+1,
    C1 is C+1,
    get_item(B, [R1, C1], V),
    \+ blank_mark(V),
    K1 is K + 1,
    valid_pawn_move2(CD, B, P, A, K1, LSA),
    !.


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 9. PIONS : PRISES (vers l'avant et vers l'arrière)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% pawn_capture(B, P, [R,C], DR, DC, Arrivee, Prise)
%.......................................
% Un saut du pion en [R,C] dans la direction (DR, DC) : la case voisine contient
% une pièce adverse (Prise) et la case juste derrière (Arrivee) est libre.

pawn_capture(B,P,[R,C],DR,DC, [R2,C2], [R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    get_item(B,[R1,C1],V),
    opponent_mark(P,V),
    R2 is R + 2*DR,
    C2 is C + 2*DC,
    case_libre(B,[R2,C2])
    .

%.......................................
% valid_pawn_capture(CD, B, P, LSA)
%.......................................
% Liste (chaînes) des arrivées de toutes les prises du pion en CD, dans les 4 directions.
% Liste vide si le pion ne peut pas prendre.

valid_pawn_capture(CD, B, P, LSA) :-
    findall(SA, (direction(DR,DC), pawn_capture(B,P,CD,DR,DC,Case,_), from_coords(SA,Case)), LSA)
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 10. DAMES : DÉPLACEMENTS (dame volante)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% case_libre(B, [R,C])
%.......................................
% Vrai si [R,C] est dans le plateau et vide.

case_libre(B,[R,C]):-
    between(1,10,R),
    between(1,10,C),
    get_item(B,[R,C],V),
    blank_mark(V).

%.......................................
% dame_atteint(B, [R,C], DR, DC, Case)
%.......................................
% Réussit une fois par case libre que la dame en [R,C] peut atteindre dans la
% direction (DR, DC) : elle avance tant que les cases sont libres.
% Le cas d'arrêt n'est pas écrit : c'est l'échec de case_libre (bord ou pièce) qui arrête.

% la case voisine, si elle est libre
dame_atteint(B,[R,C],DR,DC,[R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]).
% plus loin : on passe par la voisine libre et on continue
dame_atteint(B,[R,C],DR,DC,Case) :-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]),
    dame_atteint(B,[R1,C1],DR,DC,Case).

%.......................................
% valid_dame_move(CD, B, LSA)
%.......................................
% Liste (chaînes) de toutes les cases atteignables par la dame en CD, dans les 4 directions.

valid_dame_move(CD,B,LSA) :-
    findall(SA, (direction(DR,DC), dame_atteint(B,CD,DR,DC,Case), from_coords(SA,Case)), LSA).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 11. DAMES : PRISES (à distance)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% dame_prend(B, P, [R,C], DR, DC, Case, Prise)
%.......................................
% Une prise de la dame dans la direction (DR, DC) : des cases libres, puis UNE pièce
% adverse (Prise), puis n'importe quelle case libre derrière (Case).
% Deux pièces collées ou une pièce alliée bloquent la prise.

% 1 : la voisine est une pièce adverse
dame_prend(B,P,[R,C],DR,DC,Case,[R1,C1]):-
    R1 is R + DR,
    C1 is C + DC,
    get_item(B,[R1,C1],V),
    opponent_mark(P,V),
    dame_atteint(B,[R1,C1],DR,DC,Case). %la dame peut se poser sur n'importe quelle case libre derrière la pièce
% 2 : la voisine est libre, je continue
dame_prend(B,P,[R,C],DR,DC,Case,Prise):-
    R1 is R + DR,
    C1 is C + DC,
    case_libre(B,[R1,C1]),
    dame_prend(B,P,[R1,C1],DR,DC,Case,Prise).

%.......................................
% valid_dame_capture(CD, B, P, LSA)
%.......................................
% Liste (chaînes) des arrivées de toutes les prises de la dame en CD, dans les 4 directions.

valid_dame_capture(CD,B,P,LSA) :-
    findall(SA, (direction(DR,DC), dame_prend(B,P,CD,DR,DC,Case,_Prise), from_coords(SA,Case)), LSA).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 12. CODE NON UTILISÉ (conservé pour l'historique)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Ces prédicats ne sont plus appelés nulle part. Ils ignorent les dames :
% utiliser available_moves/3 (partie 7) à la place.

%.......................................
% computer_can_move(B, P, LMP)  -- NON UTILISÉ
%.......................................
% Ancienne génération des déplacements simples pour l'IA aléatoire.

computer_can_move(B, P, LMP) :-
    findall([SD, L],
        (
            between(1, 10, R),
            between(1, 10, C),
            get_item(B, [R, C], V),
            player_mark(P, V),
            valid_pawn_move([R, C], B, P, L),
            L \= [],
            from_coords(SD, [R, C])
        ),
        LMP),
    LMP \= []
    .

%.......................................
% computer_can_capture(B, P, LCP)  -- NON UTILISÉ
%.......................................
% Renvoie une liste de éléments de la forme [SD, L] où :
%   - SD est la case de départ au format string/atome (ex: 'C3')
%   - L est la liste des cases d'arrivée possibles pour une capture (ex: ['A5', 'E5'])

computer_can_capture(B, P, LCP) :-
    findall([SD, L],
        (
            between(1, 10, R),
            between(1, 10, C),
            get_item(B, [R, C], V),
            player_mark(P, V),
            valid_pawn_capture([R, C], B, P, L),
            L \= [],
            from_coords(SD, [R, C]) % Conversion en format string pour move/4
        ),
        LCP),
    LCP \= []  % Échoue s'il n'y a aucune capture possible
    .

%.......................................
% moves(B, L)  -- NON UTILISÉ (reste du morpion)
%.......................................
% Appelle square/3, qui n'existe pas dans ce projet.

moves(B,L) :-
    not(win(B,x)),                %%% if either player already won, then there are no available moves
    not(win(B,o)),
    blank_mark(E),
    findall(N, square(B,N,E), L),
    L \= []
    .
