# Task 1: deterministic finite automata.
# Self-check from assignments/automata-peg: janet dfa/test.janet
#
# Representation: a DFA is a struct with five fields, one per part of
# the 5-tuple (Q, Σ, δ, q₀, F):
#   :states   Q, a tuple of state names (any value usable as a table key)
#   :alphabet Σ, a tuple of bytes, e.g. [(chr "a") (chr "b")]
#   :delta    δ, nested tables: state -> byte -> next state
#   :start    q₀
#   :accept   F, a tuple of accepting states
# A missing entry in :delta means "no transition" (incomplete automaton).

(defn- member? [x xs]
  (truthy? (find |(= x $) xs)))

(defn- next-state [dfa state byte]
  (get-in dfa [:delta state byte]))

(defn accepts?
  ```
  True when `dfa` accepts the string `input`, false otherwise. A byte
  outside the alphabet, or a missing transition, rejects: never an error.
  ```
  [dfa input]
  (var state (dfa :start))
  (var ok true)
  (each byte input
    (when ok
      (if (member? byte (dfa :alphabet))
        (do
          (set state (next-state dfa state byte))
          (when (nil? state) (set ok false)))
        (set ok false))))
  (and ok (member? state (dfa :accept))))

(defn complete?
  "True when `dfa` has a transition for every state and every symbol of its alphabet."
  [dfa]
  (truthy?
    (all (fn [q]
           (all (fn [x] (not (nil? (next-state dfa q x))))
                (dfa :alphabet)))
         (dfa :states))))

(defn state-count
  "The number of states of `dfa`."
  [dfa]
  (length (dfa :states)))

(def- a (chr "a"))
(def- b (chr "b"))
(def- zero (chr "0"))
(def- one (chr "1"))

# Even number of `a`s, over {a, b}. Minimal and complete.
# :even = even number of a's so far, :odd = odd.
(def even-as
  {:states [:even :odd]
   :alphabet [a b]
   :start :even
   :accept [:even]
   :delta {:even {a :odd  b :even}
           :odd  {a :even b :odd}}})

# Binary numbers divisible by 3, over {0, 1}. Minimal and complete.
# State = value read so far mod 3. Reading bit x: r -> (2r + x) mod 3.
(def div-by-3
  {:states [:r0 :r1 :r2]
   :alphabet [zero one]
   :start :r0
   :accept [:r0]
   :delta {:r0 {zero :r0 one :r1}
           :r1 {zero :r2 one :r0}
           :r2 {zero :r1 one :r2}}})

# Words that end with `ab`, over {a, b}. Minimal and complete.
# :none = no useful suffix, :a = ends with a, :ab = ends with ab.
(def ends-with-ab
  {:states [:none :a :ab]
   :alphabet [a b]
   :start :none
   :accept [:ab]
   :delta {:none {a :a b :none}
           :a    {a :a b :ab}
           :ab   {a :a b :none}}})

# Exactly the word `ab`, over {a, b}, with no dead state, so incomplete.
(def exactly-ab
  {:states [:start :a :ab]
   :alphabet [a b]
   :start :start
   :accept [:ab]
   :delta {:start {a :a}
           :a     {b :ab}
           :ab    {}}})
