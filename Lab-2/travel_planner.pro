/* ===============================================================
   MCA ARTIFICIAL INTELLIGENCE - LAB TEST 2
   ASSIGNMENT: SET 9 - INTELLIGENT TRAVEL PLANNER
   STUDENT: TUSHAR KHARADE (ROLL NO: IC-2K23-96)
   ENVIRONMENT: TURBO PROLOG 2.0 / PDC PROLOG / DOSBox
   =============================================================== */

DOMAINS
    city       = symbol
    city_list  = city*
    preference = symbol
    cost       = integer
    time       = integer
    dist       = integer
    metric     = integer

DATABASE
    best_solution(city_list, metric, cost, time, dist)
    blocked_node(city)
    blocked_link(city, city)

PREDICATES
    edge(city, city, cost, time, dist)
    connected(city, city, cost, time, dist)
    is_valid_step(city, city_list)
    find_path(city, city, city_list, city_list, cost, time, dist)
    get_metric(preference, cost, time, dist, metric)
    update_best(city_list, metric, cost, time, dist)
    retractall_best
    display_result(city, city, preference)
    print_path(city_list)
    print_reason(preference)
    member(city, city_list)
    reverse_list(city_list, city_list, city_list)

    /* Core User Goals */
    plan_travel(city, city, preference)
    plan_travel_avoid(city, city, preference, city)
    block_road(city, city)
    unblock_road(city, city)
    display_all_routes(city, city)
    compare_cheapest_fastest(city, city)

CLAUSES
    /* -------------------------------------------------------------
       1. KNOWLEDGE BASE: GRAPH REPRESENTATION (6 Cities: a, b, c, d, e, f)
       edge(City1, City2, Cost_in_Rs, Time_in_Hours, Distance_in_Km)
       ------------------------------------------------------------- */
    edge(a, b, 250, 2, 100).
    edge(a, c, 400, 2, 120).
    edge(b, d, 300, 3, 150).
    edge(b, f, 600, 4, 250).
    edge(c, d, 200, 1, 80).
    edge(c, f, 700, 3, 200).
    edge(d, e, 150, 2, 90).
    edge(e, f, 200, 2, 110).

    /* Bidirectional road connections with blocked-link checks */
    connected(X, Y, C, T, D) :-
        edge(X, Y, C, T, D),
        not(blocked_link(X, Y)),
        not(blocked_link(Y, X)).
    connected(X, Y, C, T, D) :-
        edge(Y, X, C, T, D),
        not(blocked_link(X, Y)),
        not(blocked_link(Y, X)).

    /* Helper: check if destination city is unvisited and not blocked */
    is_valid_step(ToCity, Visited) :-
        not(member(ToCity, Visited)),
        not(blocked_node(ToCity)).

    /* List utilities */
    member(H, [H|_]) :- !.
    member(H, [_|T]) :-
        member(H, T).

    reverse_list([], Acc, Acc).
    reverse_list([H|T], Acc, Res) :-
        reverse_list(T, [H|Acc], Res).

    /* -------------------------------------------------------------
       2. PATH FINDING (Depth-First Search with Loop Prevention)
       ------------------------------------------------------------- */
    /* Base Case: Direct road from Current to Dest */
    find_path(Current, Dest, Visited, [Dest|Visited], Cost, Time, Dist) :-
        connected(Current, Dest, Cost, Time, Dist),
        not(blocked_node(Dest)).

    /* Recursive Step: Traverse through an intermediate unvisited city */
    find_path(Current, Dest, Visited, FinalPath, TotalCost, TotalTime, TotalDist) :-
        connected(Current, Next, C1, T1, D1),
        not(Next = Dest),
        is_valid_step(Next, Visited),
        find_path(Next, Dest, [Next|Visited], FinalPath, C2, T2, D2),
        TotalCost = C1 + C2,
        TotalTime = T1 + T2,
        TotalDist = D1 + D2.

    /* -------------------------------------------------------------
       3. PREFERENCE METRIC MAPPING
       ------------------------------------------------------------- */
    get_metric(cheapest, Cost, _, _, Cost).
    get_metric(fastest, _, Time, _, Time).
    get_metric(shortest, _, _, Dist, Dist).

    /* -------------------------------------------------------------
       4. OPTIMAL ROUTE SELECTION (Dynamic Database Memory)
       ------------------------------------------------------------- */
    update_best(Path, Metric, Cost, Time, Dist) :-
        best_solution(_, OldMetric, _, _, _),
        Metric < OldMetric,
        !,
        retract(best_solution(_, _, _, _, _)),
        assertz(best_solution(Path, Metric, Cost, Time, Dist)).
    update_best(Path, Metric, Cost, Time, Dist) :-
        not(best_solution(_, _, _, _, _)),
        !,
        assertz(best_solution(Path, Metric, Cost, Time, Dist)).
    update_best(_, _, _, _, _).

    retractall_best :-
        retract(best_solution(_, _, _, _, _)),
        retractall_best.
    retractall_best.

    /* -------------------------------------------------------------
       5. MAIN CONTROLLER: plan_travel(Source, Dest, Preference)
       ------------------------------------------------------------- */
    plan_travel(Source, Dest, Pref) :-
        retractall_best,
        not(blocked_node(Source)),
        find_path(Source, Dest, [Source], RevPath, Cost, Time, Dist),
        get_metric(Pref, Cost, Time, Dist, Metric),
        reverse_list(RevPath, [], Path),
        update_best(Path, Metric, Cost, Time, Dist),
        fail.
    plan_travel(Source, Dest, Pref) :-
        display_result(Source, Dest, Pref).

    /* -------------------------------------------------------------
       6. FORMATTED OUTPUT DISPLAY
       ------------------------------------------------------------- */
    display_result(Source, Dest, Pref) :-
        best_solution(Path, _, Cost, Time, Dist),
        !,
        nl,
        write("=================================================="), nl,
        write("          INTELLIGENT TRAVEL PLANNER              "), nl,
        write("=================================================="), nl,
        write("Source: City "), write(Source), nl,
        write("Destination: City "), write(Dest), nl,
        write("Preference: "), write(Pref), nl,
        write("--------------------------------------------------"), nl,
        write("Recommended Route: "), print_path(Path), nl,
        write("Total Cost: Rs. "), write(Cost), nl,
        write("Estimated Travel Time: "), write(Time), write(" hours"), nl,
        write("Total Distance: "), write(Dist), write(" km"), nl,
        write("Reason: "), print_reason(Pref), nl,
        write("=================================================="), nl.
    display_result(Source, Dest, _) :-
        nl,
        write("=================================================="), nl,
        write("No valid route found between City "), write(Source),
        write(" and City "), write(Dest), write("."), nl,
        write("=================================================="), nl.

    print_path([City]) :-
        !,
        write("City "), write(City).
    print_path([City|Rest]) :-
        write("City "), write(City), write(" -> "),
        print_path(Rest).

    print_reason(cheapest) :-
        write("This route has the lowest total cost among the available routes.").
    print_reason(fastest) :-
        write("This route has the shortest travel time among the available routes.").
    print_reason(shortest) :-
        write("This route has the minimum physical distance among the available routes.").

    /* -------------------------------------------------------------
       ADDITIONAL CHALLENGE 1: AVOID SPECIFIED CITY
       Usage: plan_travel_avoid(a, f, cheapest, b).
       ------------------------------------------------------------- */
    plan_travel_avoid(Source, Dest, Pref, AvoidCity) :-
        assertz(blocked_node(AvoidCity)),
        plan_travel(Source, Dest, Pref),
        retract(blocked_node(AvoidCity)).

    /* -------------------------------------------------------------
       ADDITIONAL CHALLENGE 2: HANDLE UNAVAILABLE CONNECTIONS
       Usage: block_road(a, b).  /  unblock_road(a, b).
       ------------------------------------------------------------- */
    block_road(City1, City2) :-
        assertz(blocked_link(City1, City2)),
        write("Blocked road between City "), write(City1),
        write(" and City "), write(City2), write("."), nl.

    unblock_road(City1, City2) :-
        retract(blocked_link(City1, City2)),
        unblock_road(City1, City2).
    unblock_road(City1, City2) :-
        retract(blocked_link(City2, City1)),
        unblock_road(City1, City2).
    unblock_road(_, _).

    /* -------------------------------------------------------------
       ADDITIONAL CHALLENGE 3: DISPLAY ALL CANDIDATE ROUTES
       Usage: display_all_routes(a, f).
       ------------------------------------------------------------- */
    display_all_routes(Source, Dest) :-
        nl,
        write("All Available Routes from City "), write(Source),
        write(" to City "), write(Dest), write(":"), nl,
        write("--------------------------------------------------"), nl,
        not(blocked_node(Source)),
        find_path(Source, Dest, [Source], RevPath, Cost, Time, Dist),
        reverse_list(RevPath, [], Path),
        print_path(Path), nl,
        write("   Cost: Rs. "), write(Cost),
        write(" | Time: "), write(Time), write(" hrs"),
        write(" | Dist: "), write(Dist), write(" km"), nl,
        fail.
    display_all_routes(_, _) :-
        write("--------------------------------------------------"), nl.

    /* -------------------------------------------------------------
       ADDITIONAL CHALLENGE 4: COMPARE CHEAPEST VS FASTEST ROUTE
       Usage: compare_cheapest_fastest(a, f).
       ------------------------------------------------------------- */
    compare_cheapest_fastest(Source, Dest) :-
        nl,
        write(">>> COMPARISON: CHEAPEST vs FASTEST ROUTE <<<"), nl,
        plan_travel(Source, Dest, cheapest),
        plan_travel(Source, Dest, fastest).
