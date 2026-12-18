%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% MINIMAX.PL : INTELLIGENCE ARTIFICIELLE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Contenu du fichier :
%   1. Évaluation d'une position ........ count_pawns/3, utility/2
%   2. Simulation d'un coup ............. simulate_move/3, prise_entre/4, rafle_simulee/4
%   3. Minimax .......................... minimax/5
%   4. Choix du meilleur coup ........... best/6, evaluate/5, better/7
%   5. Heuristique améliorée ............ utility_avancee/2, valeur_joueur/3, valeur_piece/4
%   6. Élagage alpha-bêta ............... alphabeta/7, ab_meilleur/8, ab_suite/10
%
% Niveaux (voir make_move2 dans move.pl) : moyen = minimax + utility/2 (parties 1 à 4),
% difficile = alpha-bêta + utility_avancee/2 (parties 5 et 6).
%
% Le joueur 1 (x) maximise l'utilité, le joueur 2 (o) la minimise.
% Les coups légaux viennent de available_moves/3 (move.pl), qui gère pions,
% dames et prise obligatoire. Profondeur de recherche : max_depth/1 (dame.pl).
%
% TODO :
%   - gérer fin de partie si Dames


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 1. ÉVALUATION D'UNE POSITION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% count_pawns(B, P, N)
%.......................................
% Count the pawns of the player P (1 or 2) and return the value in N
% (pions et dames confondus : player_mark/2 contient les deux).

count_pawns(B,P,N) :-
    append(B, C),
    include(player_mark(P), C, L),
    length(L,N)
    .

%.......................................
% utility(B, U)
%.......................................
% determines the value of a given board position :
% +1000 si x a gagné, -1000 si o a gagné, sinon l'heuristique.

utility(B,U) :-
    win(B,'x'),
    U = 1000,
    !
    .

utility(B,U) :-
    win(B,'o'),
    U = (-1000),
    !
    .

% Heuristique of minimax :
% La difference des pions de X avec ceux de O
% X veut maximiser la position donc plus il a de pions plus il est proche de gagner
utility(B,U) :-
    count_pawns(B, 1, N1), % Joueur x
    count_pawns(B, 2, N2), % Joueur o
    U is N1 - N2
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 2. SIMULATION D'UN COUP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% simulate_move(B, [SD, SA], B2)
%.......................................
% Applique un coup pour la simulation : la marque est lue sur la case de départ.
% Sans effet de bord : ne touche ni à board/1 ni au compteur de la règle de nulle.
% Si le coup est une prise, la rafle continue comme en vraie partie (rafle_simulee) :
% sans cela, la recherche croit qu'un échange coûte une seule pièce alors que
% l'adversaire enchaîne une rafle, et une recherche profonde se fait piéger
% (mesuré : le niveau difficile perdait contre le niveau moyen).

simulate_move(B, [SD, SA], B2) :-
    to_coords(SD, CD),
    get_item(B, CD, M),
    player_mark(P, M),
    ( prise_entre(B, P, CD, SA) -> Prise = oui ; Prise = non ),
    move(B, [SD, SA], M, B1),
    (   Prise == oui
    ->  to_coords(SA, CA),
        rafle_simulee(P, B1, CA, B1b)
    ;   B1b = B1
    ),
    promote(B1b, B2).

%.......................................
% prise_entre(B, P, CD, SA)
%.......................................
% Vrai si une pièce adverse du joueur P se trouve entre la case CD et la case SA
% (le coup CD -> SA est donc une prise). Moins coûteux que player_can_capture/2.

prise_entre(B, P, [RD, CDc], SA) :-
    to_coords(SA, [RA, CAc]),
    DR is sign(RA - RD),
    DC is sign(CAc - CDc),
    case_entre(RD, CDc, RA, DR, DC, R, C),
    get_item(B, [R, C], V),
    opponent_mark(P, V),
    !.

% case_entre(R0, C0, RA, DR, DC, R, C) : énumère les cases [R, C] strictement entre
% [R0, C0] et la ligne d'arrivée RA, dans la direction (DR, DC)
case_entre(R0, C0, RA, DR, DC, R, C) :-
    R1 is R0 + DR,
    C1 is C0 + DC,
    R1 =\= RA,
    (   R = R1, C = C1
    ;   case_entre(R1, C1, RA, DR, DC, R, C)
    ).

%.......................................
% rafle_simulee(P, B, CA, B2)
%.......................................
% Version silencieuse de rafle_ordinateur (move.pl) : tant que la pièce en CA peut
% prendre, elle enchaîne la prise choisie par choisir_suite_rafle.

rafle_simulee(P, B, CA, B2) :-
    get_item(B, CA, M),
    (dame(M) -> valid_dame_capture(CA, B, P, L) ; valid_pawn_capture(CA, B, P, L)),
    L \= [],
    !,
    from_coords(SD, CA),
    choisir_suite_rafle(moyen, P, B, SD, M, L, SA),
    move(B, [SD, SA], M, B1),
    to_coords(SA, CA1),
    rafle_simulee(P, B1, CA1, B2).

rafle_simulee(_P, B, _CA, B).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 3. MINIMAX
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% minimax(D, B, P, S, U)
%.......................................
% D : profondeur courante, B : plateau, P : joueur qui doit jouer,
% S : meilleur coup trouvé ([SD, SA], ou none), U : sa valeur.

% tant que la profondeur maximale n'est pas atteinte et que la partie continue :
% on évalue chacun des coups possibles
minimax(D,B,P,S,U) :-
    max_depth(Max),
    D < Max,
    \+ win(B,'x'),
    \+ win(B,'o'),
    available_moves(B, P, L),
    L \== [],
    !,
    D2 is D + 1,
    best(D2,B,P,L,S,U)
    .

% if there are no more available moves,
% then the minimax value is the utility of the given board position

minimax(_,B,_,none,U) :-
    utility(B,U)
    .


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 4. CHOIX DU MEILLEUR COUP
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% best(D, B, P, Coups, S, U)
%.......................................
% determines the best move in a given list of moves by recursively calling minimax

% un seul coup restant
best(D,B,P,[M],M,U) :-
    !,
    evaluate(D, B, P, M, U),
    output_value(D,M,U)
    .

% if there is more than one move in the list...
best(D,B,P,[M|T],S,U) :-
    evaluate(D, B, P, M, U1),
    best(D,B,P,T,S2,U2),         %%% determine the best move of the remaining moves,
    output_value(D,M,U1),
    better(P,M,U1,S2,U2,S,U)  %%% and choose the better of the two moves (based on their respective utility values)
    .

%.......................................
% evaluate(D, B, P, S, U)
%.......................................
% Valeur U du coup S : on le simule, puis on lance minimax pour l'adversaire.

evaluate(D, B, P, S, U) :-
    simulate_move(B, S, B2),
    inverse_player(P, P2),
    minimax(D, B2, P2, _, U).

%.......................................
% better(P, S1, U1, S2, U2, S, U)
%.......................................
% returns the better of two moves based on their respective utility values.
%
% if both moves have the same utility value, then one is chosen at random.

better(P,S1,U1,_S2,U2,S1,U1) :-
    maximizing(P),                     %%% if the player is maximizing
    U1 > U2,                           %%% then greater is better.
    % S = S1,
    % U = U1,
    !
    .

better(P,S1,U1,_S2,U2,S1,U1) :-
    minimizing(P),                     %%% if the player is minimizing,
    U1 < U2,                           %%% then lesser is better.
    % S = S1,
    % U = U1,
    !
    .

better(_P,S1,U1,S2,U2,S,U) :-
    U1 =:= U2,                         %%% if moves have equal utility,
    !,
    random_between(1,10,R),               %%% then pick one of them at random
    ( R < 6 ->
        S = S1, U = U1
    ;   S = S2, U = U2
    )
    .

better(_P,_S1,_U1,S2,U2,S2,U2).        %%% otherwise, second move is better


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 5. HEURISTIQUE AMÉLIORÉE (niveau difficile)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%.......................................
% utility_avancee(B, U)
%.......................................
% Valeur de la position B du point de vue du joueur 1 (x, qui maximise) :
% +10000 si x a gagné, -10000 si o a gagné, sinon la différence des valeurs
% des pièces de chaque joueur (voir valeur_piece/4).

utility_avancee(B, 10000) :-
    win(B, x),
    !.

utility_avancee(B, -10000) :-
    win(B, o),
    !.

utility_avancee(B, U) :-
    valeur_joueur(B, 1, V1),
    valeur_joueur(B, 2, V2),
    U is V1 - V2.

%.......................................
% valeur_joueur(B, P, V)
%.......................................
% Somme des valeurs de toutes les pièces du joueur P sur le plateau B.

valeur_joueur(B, P, V) :-
    findall(VP,
            ( nth1(R, B, Ligne),
              nth1(_C, Ligne, M),
              player_mark(P, M),
              valeur_piece(P, M, R, VP) ),
            Valeurs),
    sum_list(Valeurs, V).

%.......................................
% valeur_piece(P, M, R, V)
%.......................................
% Valeur d'une pièce M du joueur P sur la ligne R (choix de conception) :
%   - dame : 30 (vaut trois pions) ;
%   - pion : 10, plus 1 par rangée d'avance vers la promotion
%     (x part du bas, ligne 10, et monte ; o part du haut, ligne 1, et descend).
% L'avance (au plus 9) reste inférieure à la valeur d'un pion : le matériel prime.

valeur_piece(_P, M, _R, 30) :-
    dame(M),
    !.

valeur_piece(1, _M, R, V) :-
    V is 10 + (10 - R).

valeur_piece(2, _M, R, V) :-
    V is 10 + (R - 1).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% 6. ÉLAGAGE ALPHA-BÊTA (niveau difficile)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Même recherche que minimax, avec deux bornes :
%   Alpha : valeur que le joueur 1 (MAX) est déjà sûr d'obtenir ailleurs ;
%   Beta  : valeur que le joueur 2 (MIN) est déjà sûr d'obtenir ailleurs.
% Si un coup donne une valeur hors de [Alpha, Beta], l'adversaire ne laissera
% jamais la partie arriver là : les coups restants ne sont pas examinés (coupure).
% Résultat identique à minimax (avec la même heuristique), mais beaucoup moins de positions évaluées.

%.......................................
% alphabeta(D, B, P, Alpha, Beta, Coup, Val)
%.......................................
% D : profondeur courante, B : plateau, P : joueur qui doit jouer,
% Coup : meilleur coup trouvé ([SD, SA], ou none), Val : sa valeur.
% Appel initial : alphabeta(0, B, P, -100000, 100000, Coup, Val).

% tant que la profondeur maximale n'est pas atteinte et que la partie continue
alphabeta(D, B, P, Alpha, Beta, Coup, Val) :-
    max_depth(Max),
    D < Max,
    \+ win(B, x),
    \+ win(B, o),
    available_moves(B, P, Coups),
    !,
    D1 is D + 1,
    ab_meilleur(Coups, D1, B, P, Alpha, Beta, Coup, Val).

% feuille (profondeur maximale, partie finie ou aucun coup) : on évalue la position
alphabeta(_D, B, _P, _Alpha, _Beta, none, Val) :-
    utility_avancee(B, Val).

%.......................................
% ab_meilleur(Coups, D, B, P, Alpha, Beta, MeilleurCoup, MeilleureVal)
%.......................................
% Évalue le premier coup de la liste (en lançant alpha-bêta pour l'adversaire),
% puis décide avec ab_suite s'il faut examiner les coups restants.

ab_meilleur([Coup|Coups], D, B, P, Alpha, Beta, MCoup, MVal) :-
    simulate_move(B, Coup, B2),
    inverse_player(P, P2),
    alphabeta(D, B2, P2, Alpha, Beta, _, Val),
    ab_suite(Coups, D, B, P, Alpha, Beta, Coup, Val, MCoup, MVal).

%.......................................
% ab_suite(Coups, D, B, P, Alpha, Beta, Coup, Val, MCoup, MVal)
%.......................................
% Coup / Val : le coup qui vient d'être évalué. Coups : ceux qui restent.

% plus aucun coup à examiner : le coup évalué est le meilleur
ab_suite([], _D, _B, _P, _Alpha, _Beta, Coup, Val, Coup, Val) :-
    !.

% coupure bêta : MAX a trouvé au moins Beta, MIN ne choisira jamais cette branche
ab_suite(_Coups, _D, _B, P, _Alpha, Beta, Coup, Val, Coup, Val) :-
    maximizing(P),
    Val >= Beta,
    !.

% coupure alpha : MIN a trouvé au plus Alpha, MAX ne choisira jamais cette branche
ab_suite(_Coups, _D, _B, P, Alpha, _Beta, Coup, Val, Coup, Val) :-
    minimizing(P),
    Val =< Alpha,
    !.

% pas de coupure : on resserre les bornes, on cherche le meilleur des coups restants
% et on garde le meilleur des deux
ab_suite(Coups, D, B, P, Alpha, Beta, Coup, Val, MCoup, MVal) :-
    nouvelles_bornes(P, Alpha, Beta, Val, Alpha1, Beta1),
    ab_meilleur(Coups, D, B, P, Alpha1, Beta1, Coup2, Val2),
    ab_choisir(P, Coup, Val, Coup2, Val2, MCoup, MVal).

%.......................................
% nouvelles_bornes(P, Alpha, Beta, Val, Alpha1, Beta1)
%.......................................
% MAX relève Alpha, MIN abaisse Beta.

nouvelles_bornes(P, Alpha, Beta, Val, Alpha1, Beta) :-
    maximizing(P),
    !,
    Alpha1 is max(Alpha, Val).

nouvelles_bornes(_P, Alpha, Beta, Val, Alpha, Beta1) :-
    Beta1 is min(Beta, Val).

%.......................................
% ab_choisir(P, Coup1, Val1, Coup2, Val2, Coup, Val)
%.......................................
% Le meilleur des deux coups pour le joueur P (à égalité, le premier).

ab_choisir(P, Coup1, Val1, _Coup2, Val2, Coup1, Val1) :-
    maximizing(P),
    Val1 >= Val2,
    !.

ab_choisir(P, Coup1, Val1, _Coup2, Val2, Coup1, Val1) :-
    minimizing(P),
    Val1 =< Val2,
    !.

ab_choisir(_P, _Coup1, _Val1, Coup2, Val2, Coup2, Val2).
