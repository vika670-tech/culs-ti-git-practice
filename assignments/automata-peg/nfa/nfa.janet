# Task 2: from NFA to DFA.
# Self-check from assignments/automata-peg: janet nfa/test.janet
# Bonus self-check: janet nfa/test-epsilon.janet
#
# Representation: an NFA is a struct like a task 1 DFA, except that δ
# gives a tuple of next states, and an optional :eps field gives the
# ε-transitions:
#   :states   Q        :alphabet Σ (bytes)
#   :start    q₀       :accept   F
#   :delta    state -> byte -> tuple of next states (missing = ∅)
#   :eps      state -> tuple of states reachable by one ε step (optional)
# A set of states is a sorted tuple without duplicates. Equal tuples are
# equal table keys, so the DFA built by `nfa->dfa` names its states by
# these tuples and runs on the task 1 functions unchanged.

(import ../dfa/dfa)

(defn- member? [x xs]
  (truthy? (find |(= x $) xs)))

(defn- as-set
  "A sorted tuple of the distinct values in `xs`: a canonical set."
  [xs]
  (tuple ;(sorted (distinct xs))))

(defn- eps-closure
  "The set `states` plus every state reachable from it by ε steps alone."
  [nfa states]
  (def seen @[;states])
  (def todo @[;states])
  (while (not (empty? todo))
    (def q (array/pop todo))
    (each r (get-in nfa [:eps q] [])
      (unless (member? r seen)
        (array/push seen r)
        (array/push todo r))))
  (as-set seen))

(defn- move
  "The ε-closed set of states reached from the set `states` on `byte`."
  [nfa states byte]
  (def out @[])
  (each q states
    (array/concat out (get-in nfa [:delta q byte] [])))
  (eps-closure nfa out))

(defn- accepting? [nfa states]
  (truthy? (some |(member? $ (nfa :accept)) states)))

(defn nfa-accepts?
  ```
  True when `nfa` accepts the string `input`, false otherwise. Track the
  set of states the NFA can be in. A byte outside the alphabet rejects.
  ```
  [nfa input]
  (var current (eps-closure nfa [(nfa :start)]))
  (var ok true)
  (each byte input
    (if (member? byte (nfa :alphabet))
      (set current (move nfa current byte))
      (set ok false)))
  (and ok (accepting? nfa current)))

(defn nfa->dfa
  ```
  The DFA that the subset construction builds from `nfa`: one state for
  each subset of NFA states reachable from the start, and no others.
  ```
  [nfa]
  (def start (eps-closure nfa [(nfa :start)]))
  (def states @[start])
  (def delta @{})
  (def todo @[start])
  (while (not (empty? todo))
    (def s (array/pop todo))
    (def row @{})
    (each x (nfa :alphabet)
      (def t (move nfa s x))
      (put row x t)
      (unless (member? t states)
        (array/push states t)
        (array/push todo t)))
    (put delta s row))
  {:states (tuple ;states)
   :alphabet (nfa :alphabet)
   :start start
   :accept (tuple ;(filter |(accepting? nfa $) states))
   :delta delta})

(def- a (chr "a"))
(def- b (chr "b"))

# Words whose third symbol from the end is `a`, over {a, b}. The 4-state
# NFA from the spec: q0 loops on a and b, guesses the `a`, counts two more.
(def third-from-end-a
  {:states [:q0 :q1 :q2 :q3]
   :alphabet [a b]
   :start :q0
   :accept [:q3]
   :delta {:q0 {a [:q0 :q1] b [:q0]}
           :q1 {a [:q2] b [:q2]}
           :q2 {a [:q3] b [:q3]}}})

# Words that end with `ab`, over {a, b}. The 3-state NFA from the spec.
(def ends-with-ab-nfa
  {:states [:p0 :p1 :p2]
   :alphabet [a b]
   :start :p0
   :accept [:p2]
   :delta {:p0 {a [:p0 :p1] b [:p0]}
           :p1 {b [:p2]}}})

# Bonus: ε-NFAs for a*b* and for a+ | b+, over {a, b}.
# a*b*: loop on a in :s, an ε step to :t, loop on b in :t.
(def a-star-b-star
  {:states [:s :t]
   :alphabet [a b]
   :start :s
   :accept [:t]
   :delta {:s {a [:s]}
           :t {b [:t]}}
   :eps {:s [:t]}})

# a+ | b+: ε to one of two branches, each reads one or more of its letter.
(def a-plus-or-b-plus
  {:states [:s :a1 :a2 :b1 :b2]
   :alphabet [a b]
   :start :s
   :accept [:a2 :b2]
   :delta {:a1 {a [:a2]}
           :a2 {a [:a2]}
           :b1 {b [:b2]}
           :b2 {b [:b2]}}
   :eps {:s [:a1 :b1]}})
