# Task 1: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write Q, Σ, δ, q₀ and F? Why did you choose it?

   Answer: A DFA is a struct with one field for each part of the 5-tuple. `:states` is a tuple of state names (Q), `:alphabet` is a tuple of bytes (Σ), `:delta` is a nested table state → byte → next state (δ), `:start` is q₀ and `:accept` is a tuple of accepting states (F). I chose it because it follows the definition directly, and the nested table is the same idea as in the parity lab. A missing entry in `:delta` just means "no transition", so incomplete automata work too. State names can be any value, so task 2 can name states after sets.

2. Why is the empty word accepted by `even-as` and `div-by-3`? Which state does your automaton end in on it?

   Answer: The empty word reads no symbols, so the automaton stays in its start state. For `even-as` that is `:even`: zero a's is an even number. For `div-by-3` it is `:r0`: the empty word counts as 0, and 0 is divisible by 3. In both cases the start state is accepting.

3. `exactly-ab` is incomplete. Add the missing dead state on paper. Which transitions lead to it? Compare two choices for a byte outside Σ: rejecting it, as `accepts?` must, or raising an error. Why is rejecting consistent with the definition of a language over Σ?

   Answer: Add a state `dead` that is not accepting and loops to itself on `a` and `b`. These transitions go to it: start on `b`, `:a` on `a`, and `:ab` on both `a` and `b`. A language over Σ is a set of words made only of symbols from Σ. A word with a byte outside Σ is simply not in the language, so the correct answer is "no" (reject), not an error. An error would treat a normal "not in the language" answer as a crash.

4. Why can `div-by-3` not have fewer than 3 states? Give, for each pair of its states, a word that is accepted from one state and rejected from the other.

   Answer: Each pair of states can be told apart by some word, so no two of them can be merged. r0 vs r1: the empty word (accepted from r0, rejected from r1). r0 vs r2: the empty word (accepted from r0, rejected from r2). r1 vs r2: the word `1` (r1 goes to r0 and accepts, r2 stays in r2 and rejects). Since all 3 states are pairwise distinguishable, the minimal DFA needs 3 states.

Sources and help used (if any): Lecture slides and the parity lab.
