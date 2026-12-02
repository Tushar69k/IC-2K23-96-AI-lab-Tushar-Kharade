# Artificial Intelligence Lab — Lab Test 2

**Course:** Artificial Intelligence Laboratory  
**Assignment:** Lab Test 2 — Set 9: Intelligent Travel Planner  
**Programming Language:** Prolog (Turbo Prolog 2.0 / SWI-Prolog)  
**Student Name:** Tushar Kharade  
**Roll Number:** IC-2K23-96  

---

## 1. Problem Statement & Objectives

A traveller wants to travel between two cities in a connected road network. Multiple routes may exist between the source and destination, each with different **travel cost (Rs.)**, **travel time (hours)**, and **physical distance (km)**.

The objective is to develop a Prolog-based **Intelligent Travel Planner** that:
- Represents at least **6 cities** and their weighted connections as Prolog facts.
- Supports bidirectional travel between connected cities.
- Accepts a **source city**, **destination city**, and **traveller preference** (`cheapest`, `fastest`, or `shortest`).
- Computes total cost, total travel time, and total distance along candidate routes while preventing infinite loops.
- Selects and displays the optimal route along with a clear justification.
- Handles additional challenges: avoiding a specified city, blocking/unblocking unavailable road connections, displaying all candidate routes, and comparing cheapest vs. fastest routes.

---

## 2. Directory Structure

```text
Lab-2/
│
├── travel_planner.pro      # Borland Turbo Prolog 2.0 / DOSBox source code (Submission file)
├── travel_planner_swi.pl   # SWI-Prolog & Online SWISH compatible version
└── README.md               # Documentation, logic explanation, run guide & test cases
```

---

## 3. City Network Graph & Knowledge Base

The road network consists of **6 cities** (`a`, `b`, `c`, `d`, `e`, `f`) connected by **8 bidirectional edges**:

```mermaid
graph LR
    A((City a)) ---|"Rs.250 | 2h | 100km"| B((City b))
    A ---|"Rs.400 | 2h | 120km"| C((City c))
    B ---|"Rs.300 | 3h | 150km"| D((City d))
    B ---|"Rs.600 | 4h | 250km"| F((City f))
    C ---|"Rs.200 | 1h | 80km"| D
    C ---|"Rs.700 | 3h | 200km"| F
    D ---|"Rs.150 | 2h | 90km"| E((City e))
    E ---|"Rs.200 | 2h | 110km"| F
```

| Connection | Cost (Rs.) | Travel Time (Hours) | Distance (km) |
| :--- | :---: | :---: | :---: |
| `City a` ↔ `City b` | 250 | 2 | 100 |
| `City a` ↔ `City c` | 400 | 2 | 120 |
| `City b` ↔ `City d` | 300 | 3 | 150 |
| `City b` ↔ `City f` | 600 | 4 | 250 |
| `City c` ↔ `City d` | 200 | 1 | 80 |
| `City c` ↔ `City f` | 700 | 3 | 200 |
| `City d` ↔ `City e` | 150 | 2 | 90 |
| `City e` ↔ `City f` | 200 | 2 | 110 |

---

## 4. Explanation of Facts, Rules, and Approach

### 4.1 Facts Representation
Each direct road segment is declared using the `edge/5` predicate:
```prolog
edge(City1, City2, Cost, Time, Dist).
```

### 4.2 Bidirectional Connections & Dynamic Constraints
The `connected/5` rule treats every road as two-way unless explicitly marked unavailable in `blocked_link/2`:
```prolog
connected(X, Y, C, T, D) :-
    edge(X, Y, C, T, D),
    not(blocked_link(X, Y)),
    not(blocked_link(Y, X)).
connected(X, Y, C, T, D) :-
    edge(Y, X, C, T, D),
    not(blocked_link(X, Y)),
    not(blocked_link(Y, X)).
```

### 4.3 Graph Search & Cycle Prevention
Because the graph is undirected and contains cycles (e.g., `a -> b -> d -> c -> a`), naive recursion would loop infinitely.
- `find_path/7` performs **Depth-First Search (DFS)** while carrying a `Visited` list.
- Before moving to an intermediate city `Next`, `is_valid_step/2` verifies:
  1. `not(member(Next, Visited))` — prevents revisiting cities on the current path.
  2. `not(blocked_node(Next))` — skips any city the traveller wants to avoid.

### 4.4 Optimization via Failure-Driven Loop & Dynamic Database
Turbo Prolog evaluates optimal routes using its dynamic `DATABASE` section:
1. `retractall_best` clears any previously stored solution.
2. `find_path` generates valid routes via backtracking.
3. `get_metric/5` extracts the target value (`Cost` for `cheapest`, `Time` for `fastest`, `Dist` for `shortest`).
4. `update_best/5` compares the candidate route's metric against the currently stored `best_solution` and replaces it whenever a strictly lower value is found.
5. `fail` forces Prolog to backtrack and exhaustively evaluate all simple paths before `display_result/3` prints the winning route.

### 4.5 Algorithm Flowchart

```mermaid
flowchart TD
    S([Start Query: plan_travel]) --> A[Clear Previous best_solution]
    A --> B[Find Next Simple Path via DFS]
    B --> C{Path Found?}
    C -->|Yes| D[Extract Metric: Cost / Time / Dist]
    D --> E{Better than stored best_solution?}
    E -->|Yes| F[Update best_solution in DATABASE]
    E -->|No| G[Trigger fail to Backtrack]
    F --> G
    G --> B
    C -->|No more paths| H{best_solution Exists?}
    H -->|Yes| I[Display Optimal Route & Reason]
    H -->|No| J[Display No Valid Route Found]
    I --> K([End])
    J --> K
```

---

## 5. How to Run This Prolog Program

You can run this assignment in **three ways** depending on your environment:

### Option A: Borland Turbo Prolog 2.0 (DOSBox / College Lab)
Use **`travel_planner.pro`**.

1. Copy `travel_planner.pro` into your Turbo Prolog working directory (e.g., `C:\TP\TRAVEL.PRO`).
2. Launch **Turbo Prolog 2.0** (or via **DOSBox**).
3. Press **`F3`** (Load), enter `TRAVEL.PRO`, and press **Enter**.
4. Press **`Alt + C`** to compile to memory.
5. Press **`Alt + R`** to run.
6. In the **Dialog (`Goal:`)** window, type any query (no trailing period required in Turbo Prolog's Dialog prompt) and press **Enter**:
   ```prolog
   plan_travel(a, f, cheapest)
   ```

---

### Option B: SWI-Prolog (Desktop — Windows / Linux / macOS)
Use **`travel_planner_swi.pl`**.

1. Install [SWI-Prolog](https://www.swi-prolog.org/Download.html).
2. Open **SWI-Prolog**, go to **File → Consult...**, and select `travel_planner_swi.pl` (or run from terminal):
   ```bash
   swipl travel_planner_swi.pl
   ```
3. Run queries at the `?-` prompt *(end every query with a period `.`)*:
   ```prolog
   ?- plan_travel(a, f, cheapest).
   ?- plan_travel(a, f, fastest).
   ?- plan_travel(b, e, shortest).
   ```

---

### Option C: Online in Browser via SWISH (Zero Installation)
Use **`travel_planner_swi.pl`**.

1. Open **[https://swish.swi-prolog.org/](https://swish.swi-prolog.org/)**.
2. Click **Program** to open an empty editor.
3. Copy and paste the contents of `travel_planner_swi.pl` into the left editor pane.
4. Type a query in the bottom-right query box (e.g., `plan_travel(a, f, cheapest).`) and click **Run!**.

---

## 6. Test Cases and Outputs

### Test Case 1: Cheapest Route (`City a` → `City f`)
**Query:**
```prolog
plan_travel(a, f, cheapest).
```
**Output:**
```text
==================================================
          INTELLIGENT TRAVEL PLANNER              
==================================================
Source: City a
Destination: City f
Preference: cheapest
--------------------------------------------------
Recommended Route: City a -> City b -> City f
Total Cost: Rs. 850
Estimated Travel Time: 6 hours
Total Distance: 350 km
Reason: This route has the lowest total cost among the available routes.
==================================================
```

---

### Test Case 2: Fastest Route (`City a` → `City f`)
**Query:**
```prolog
plan_travel(a, f, fastest).
```
**Output:**
```text
==================================================
          INTELLIGENT TRAVEL PLANNER              
==================================================
Source: City a
Destination: City f
Preference: fastest
--------------------------------------------------
Recommended Route: City a -> City c -> City f
Total Cost: Rs. 1100
Estimated Travel Time: 5 hours
Total Distance: 320 km
Reason: This route has the shortest travel time among the available routes.
==================================================
```

---

### Test Case 3: Shortest Distance Route (`City b` → `City e`)
**Query:**
```prolog
plan_travel(b, e, shortest).
```
**Output:**
```text
==================================================
          INTELLIGENT TRAVEL PLANNER              
==================================================
Source: City b
Destination: City e
Preference: shortest
--------------------------------------------------
Recommended Route: City b -> City d -> City e
Total Cost: Rs. 450
Estimated Travel Time: 5 hours
Total Distance: 240 km
Reason: This route has the minimum physical distance among the available routes.
==================================================
```

---

### Additional Challenges Demonstrated

#### 1. Avoid a Specified City (`City b` blocked)
**Query:**
```prolog
plan_travel_avoid(a, f, cheapest, b).
```
**Output:**
```text
==================================================
          INTELLIGENT TRAVEL PLANNER              
==================================================
Source: City a
Destination: City f
Preference: cheapest
--------------------------------------------------
Recommended Route: City a -> City c -> City d -> City e -> City f
Total Cost: Rs. 950
Estimated Travel Time: 7 hours
Total Distance: 400 km
Reason: This route has the lowest total cost among the available routes.
==================================================
```

#### 2. Handle Unavailable Road Connections
```prolog
block_road(a, b).            % Temporarily close road a-b
plan_travel(a, f, cheapest). % Recommends: a -> c -> d -> e -> f (Rs. 950)
unblock_road(a, b).          % Reopen road a-b
```

#### 3. Display All Available Routes for Comparison
**Query:**
```prolog
display_all_routes(a, f).
```
**Output:**
```text
All Available Routes from City a to City f:
--------------------------------------------------
City a -> City b -> City d -> City c -> City f
   Cost: Rs. 1450 | Time: 9 hrs | Dist: 530 km
City a -> City b -> City d -> City e -> City f
   Cost: Rs. 900 | Time: 9 hrs | Dist: 450 km
City a -> City b -> City f
   Cost: Rs. 850 | Time: 6 hrs | Dist: 350 km
City a -> City c -> City d -> City b -> City f
   Cost: Rs. 1500 | Time: 10 hrs | Dist: 600 km
City a -> City c -> City d -> City e -> City f
   Cost: Rs. 950 | Time: 7 hrs | Dist: 400 km
City a -> City c -> City f
   Cost: Rs. 1100 | Time: 5 hrs | Dist: 320 km
--------------------------------------------------
```

#### 4. Compare Cheapest vs. Fastest Route Side-by-Side
**Query:**
```prolog
compare_cheapest_fastest(a, f).
```

---

## 7. Viva Preparation & Live Modification Notes

- **Cycle Prevention:** Maintains a `Visited` list and checks `not(member(Next, Visited))` before stepping into an intermediate city.
- **Role of Cut (`!`):** Prevents unnecessary backtracking in `member/2`, `update_best/5`, `display_result/3`, and `print_path/1`.
- **Role of `fail`:** Drives exhaustive backtracking across all candidate routes so the minimum metric is guaranteed to be found.
- **Live Modification Example:** To add a new express route between `City a` and `City f` (Cost Rs. 1500, Time 1 hr, Distance 250 km), add:
  ```prolog
  edge(a, f, 1500, 1, 250).
  ```
  Running `plan_travel(a, f, fastest)` immediately selects `City a -> City f`.

---

**Student:** Tushar Kharade  
**Roll Number:** IC-2K23-96  
**Subject:** Artificial Intelligence Laboratory  
**Language:** Prolog (Turbo Prolog 2.0 / SWI-Prolog)
