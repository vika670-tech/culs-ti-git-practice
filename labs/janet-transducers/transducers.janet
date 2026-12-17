# Run from the repository root: janet labs/janet-transducers/transducers.janet
# Complete the functions and tables marked TODO, in order.

# The parity DFA from Lecture 7.
(def start :even)
(def transitions
  {:even {48 :even 49 :odd}
   :odd  {48 :odd  49 :even}})

(defn step [state byte]
  (def next-state (get (get transitions state) byte))
  (if (= next-state nil)
    (error "Expected 0 or 1")
    next-state))

(defn parity-symbol [state]
  (if (= state :even) "E" "O"))

# 1. Mealy parity: after each byte, the symbol of the state entered.
(defn mealy-parity [input]
  (var state start)
  (def output @"")
  (each byte input
    (set state (step state byte))
    (buffer/push-string output (parity-symbol state)))
  (string output))

# 2. Moore parity: the start state's symbol, then one per state entered.
(defn moore-parity [input]
  (var state start)
  (def output @"")
  (buffer/push-string output (parity-symbol state))
  (each byte input
    (set state (step state byte))
    (buffer/push-string output (parity-symbol state)))
  (string output))

# 3. Any Mealy machine: each cell of its table is [next-state output].
(def copier
  {:start :q
   :table {:q {48 [:q "0"] 49 [:q "1"]}}})

(defn run-mealy [machine input]
  (var state (machine :start))
  (def output @"")
  (each byte input
    (def cell (get (get (machine :table) state) byte))
    (if (= cell nil)
      (error "Expected 0 or 1"))
    (def [next-state out] cell)
    (set state next-state)
    (buffer/push-string output out))
  (string output))

# 4. Parity as a Mealy table.
(def parity-machine
  {:start :even
   :table {:even {48 [:even "E"] 49 [:odd "O"]}
           :odd  {48 [:odd "O"]  49 [:even "E"]}}})

# 5. Bonus: a Moore machine names an output for each state.
(def moore-copier
  {:start :q0
   :outputs {:q0 "0" :q1 "1"}
   :transitions {:q0 {48 :q0 49 :q1}
                 :q1 {48 :q0 49 :q1}}})

(defn run-moore [machine input]
  (var state (machine :start))
  (def output @"")
  (buffer/push-string output (get (machine :outputs) state))
  (each byte input
    (def next-state (get (get (machine :transitions) state) byte))
    (if (= next-state nil)
      (error "Expected 0 or 1"))
    (set state next-state)
    (buffer/push-string output (get (machine :outputs) state)))
  (string output))

# Checks. You do not need to change anything below.

(defn words
  "Every binary word up to `max-len` long, the empty one first."
  [max-len]
  (def out @[""])
  (var layer @[""])
  (repeat max-len
    (set layer (seq [w :in layer c :in ["0" "1"]] (string w c)))
    (array/concat out layer))
  out)

(assert (= "" (mealy-parity "")) "Mealy: nothing in, nothing out")
(assert (= "OOE" (mealy-parity "101")) "Mealy: 101")
(assert (= "OOEO" (mealy-parity "1011")) "Mealy: 1011")
(assert (not (first (protect (mealy-parity "10x")))) "Mealy: 10x is invalid")
(assert (= "E" (moore-parity "")) "Moore: the start state's output")
(assert (= "EOOE" (moore-parity "101")) "Moore: 101")
(each w (words 4)
  (assert (= (length w) (length (mealy-parity w))) (string "Mealy length: " w))
  (assert (= (inc (length w)) (length (moore-parity w))) (string "Moore length: " w)))
(each w (words 4)
  (assert (= w (run-mealy copier w)) (string "copier: " w)))
(assert (not (first (protect (run-mealy copier "10x")))) "run-mealy: 10x is invalid")
(each w (words 4)
  (def [ok got] (protect (run-mealy parity-machine w)))
  (assert (and ok (= (mealy-parity w) got))
          (string "parity-machine: " w (if ok "" (string " raised " got)))))
(if (nil? (run-moore moore-copier ""))
  (print "Bonus skipped: run-moore is not done yet.")
  (each w (words 4)
    (def [ok got] (protect (run-moore moore-copier w)))
    (assert (and ok (= w (string/slice got 1)))
            (string "moore-copier: " w (if ok "" (string " raised " got))))))
(print "All transducer checks passed.")
