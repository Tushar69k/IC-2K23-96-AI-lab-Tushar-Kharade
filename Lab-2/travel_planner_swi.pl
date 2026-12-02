/* ===============================================================
   SWI-PROLOG / ONLINE SWISH COMPATIBLE VERSION
   CAN BE RUN AT: https://swish.swi-prolog.org/ OR IN SWI-PROLOG
   PROJECT: INTELLIGENT TRAVEL PLANNER (SET 9 - ROLL NO: IC-2K23-96)
   STUDENT: TUSHAR KHARADE
   =============================================================== */

:- dynamic best_solution/5.
:- dynamic blocked_node/1.
:- dynamic blocked_link/2.

/* 1. Knowledge Base: 6 Cities (a, b, c, d, e, f) */
/* edge(City1, City2, Cost_in_Rs, Time_in_Hours, Distance_in_Km) */
edge(a, b, 250, 2, 100).
edge(a, c, 400, 2, 120).
edge(b, d, 300, 3, 150).
edge(b, f, 600, 4, 250).
edge(c, d, 200, 1, 80).
edge(c, f, 700, 3, 200).
edge(d, e, 150, 2, 90).
edge(e, f, 200, 2, 110).

/* Bidirectional Road Connections with Blocked-Link Checks */
connected(X, Y, C, T, D) :-
    edge(X, Y, C, T, D),
    \+ blocked_link(X, Y),
    \+ blocked_link(Y, X).
connected(X, Y, C, T, D) :-
    edge(Y, X, C, T, D),
    \+ blocked_link(X, Y),
    \+ blocked_link(Y, X).

/* Step Validation */
is_valid_step(ToCity, Visited) :-
    \+ member(ToCity, Visited),
    \+ blocked_node(ToCity).

/* 2. Depth-First Path Search with Loop Prevention */
find_path(Current, Dest, _Visited, [Current, Dest], Cost, Time, Dist) :-
    connected(Current, Dest, Cost, Time, Dist),
    \+ blocked_node(Dest).

find_path(Current, Dest, Visited, [Current|Rest], TotalCost, TotalTime, TotalDist) :-
    connected(Current, Next, C1, T1, D1),
    Next \== Dest,
    is_valid_step(Next, Visited),
    find_path(Next, Dest, [Next|Visited], Rest, C2, T2, D2),
    TotalCost is C1 + C2,
    TotalTime is T1 + T2,
    TotalDist is D1 + D2.

/* 3. Preference Metric Mapping */
get_metric(cheapest, Cost, _, _, Cost).
get_metric(fastest, _, Time, _, Time).
get_metric(shortest, _, _, Dist, Dist).

/* 4. Optimal Solution Tracking */
update_best(Path, Metric, Cost, Time, Dist) :-
    best_solution(_, OldMetric, _, _, _),
    Metric < OldMetric,
    !,
    retractall(best_solution(_, _, _, _, _)),
    assertz(best_solution(Path, Metric, Cost, Time, Dist)).
update_best(Path, Metric, Cost, Time, Dist) :-
    \+ best_solution(_, _, _, _, _),
    !,
    assertz(best_solution(Path, Metric, Cost, Time, Dist)).
update_best(_, _, _, _, _).

/* 5. Main Controller: plan_travel(Source, Dest, Preference) */
plan_travel(Source, Dest, Pref) :-
    retractall(best_solution(_, _, _, _, _)),
    (
        \+ blocked_node(Source),
        find_path(Source, Dest, [Source], Path, Cost, Time, Dist),
        get_metric(Pref, Cost, Time, Dist, Metric),
        update_best(Path, Metric, Cost, Time, Dist),
        fail
    ;
        display_result(Source, Dest, Pref)
    ).

/* 6. Formatted Output Display */
display_result(Source, Dest, Pref) :-
    best_solution(Path, _, Cost, Time, Dist),
    !,
    nl,
    writeln('=================================================='),
    writeln('          INTELLIGENT TRAVEL PLANNER              '),
    writeln('=================================================='),
    format('Source: City ~w~n', [Source]),
    format('Destination: City ~w~n', [Dest]),
    format('Preference: ~w~n', [Pref]),
    writeln('--------------------------------------------------'),
    write('Recommended Route: '), print_path(Path), nl,
    format('Total Cost: Rs. ~w~n', [Cost]),
    format('Estimated Travel Time: ~w hours~n', [Time]),
    format('Total Distance: ~w km~n', [Dist]),
    write('Reason: '), print_reason(Pref), nl,
    writeln('==================================================').
display_result(Source, Dest, _) :-
    nl,
    writeln('=================================================='),
    format('No valid route found between City ~w and City ~w.~n', [Source, Dest]),
    writeln('==================================================').

print_path([City]) :-
    !,
    format('City ~w', [City]).
print_path([City|Rest]) :-
    format('City ~w -> ', [City]),
    print_path(Rest).

print_reason(cheapest) :-
    write('This route has the lowest total cost among the available routes.').
print_reason(fastest) :-
    write('This route has the shortest travel time among the available routes.').
print_reason(shortest) :-
    write('This route has the minimum physical distance among the available routes.').

/* Additional Challenge 1: Avoid Specified City */
plan_travel_avoid(Source, Dest, Pref, AvoidCity) :-
    assertz(blocked_node(AvoidCity)),
    plan_travel(Source, Dest, Pref),
    retractall(blocked_node(AvoidCity)).

/* Additional Challenge 2: Handle Unavailable Connections */
block_road(City1, City2) :-
    assertz(blocked_link(City1, City2)),
    format('Blocked road between City ~w and City ~w.~n', [City1, City2]).

unblock_road(City1, City2) :-
    retractall(blocked_link(City1, City2)),
    retractall(blocked_link(City2, City1)),
    format('Unblocked road between City ~w and City ~w.~n', [City1, City2]).

/* Additional Challenge 3: Display All Available Routes */
display_all_routes(Source, Dest) :-
    nl,
    format('All Available Routes from City ~w to City ~w:~n', [Source, Dest]),
    writeln('--------------------------------------------------'),
    (   \+ blocked_node(Source),
        forall(
            find_path(Source, Dest, [Source], Path, Cost, Time, Dist),
            (
                print_path(Path), nl,
                format('   Cost: Rs. ~w | Time: ~w hrs | Dist: ~w km~n', [Cost, Time, Dist])
            )
        )
    ;   true
    ),
    writeln('--------------------------------------------------').

/* Additional Challenge 4: Compare Cheapest vs Fastest Route */
compare_cheapest_fastest(Source, Dest) :-
    nl,
    writeln('>>> COMPARISON: CHEAPEST vs FASTEST ROUTE <<<'),
    plan_travel(Source, Dest, cheapest),
    plan_travel(Source, Dest, fastest).
