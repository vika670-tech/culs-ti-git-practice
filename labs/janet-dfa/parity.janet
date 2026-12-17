# Run from the repository root: janet labs/janet-dfa/parity.janet
# Reference solution.

(def start :even)
(def transitions
  {:even {48 :even 49 :odd}
   :odd  {48 :odd  49 :even}})

(defn step [state byte]
  (def next-state (get (get transitions state) byte))
  (if (= next-state nil)
    (error "Invalid input byte or incomplete transition table")
    next-state))

(defn final-state [input]
  (var state start)
  (each byte input
    (set state (step state byte)))
  state)

(defn accepts? [input]
  (= (final-state input) :even))

(assert (= true (accepts? "")) "empty input")
(assert (= true (accepts? "0")) "zero preserves even")
(assert (= false (accepts? "1")) "one flips to odd")
(assert (= true (accepts? "101")) "two ones")
(assert (= false (accepts? "1011")) "three ones")
(print "All five DFA checks passed.")
