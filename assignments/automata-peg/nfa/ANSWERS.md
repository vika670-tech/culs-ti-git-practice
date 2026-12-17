# Task 2: answers

Answer in a few sentences each, in your own words.

1. Your representation: how do you write an NFA, and how is a DFA state named after a set of NFA states? Did you have to change task 1 for it?

   Answer: An NFA is the same struct as my DFA, but `:delta` gives a tuple of next states (missing means ∅), and an optional `:eps` field gives the ε-transitions. A set of NFA states is a sorted tuple without duplicates. Equal tuples are equal table keys in Janet, so a DFA state can simply be that tuple. I did not have to change task 1, because there state names can already be any value.

2. An NFA with n states can need a DFA with up to 2ⁿ states. Why exactly 2ⁿ, and why is that an upper bound?

   Answer: Every DFA state of the subset construction is a subset of the n NFA states. A set with n elements has exactly 2ⁿ subsets (each state is either in or out). The construction never creates anything else, so it can never produce more than 2ⁿ states.

3. Why does `third-from-end-a` need all 8 states, so that no smaller DFA exists? Hint: what must the DFA remember about the last three symbols? Find two words that end in different states and a suffix that tells them apart.

   Answer: The DFA must remember the last three symbols, because any of them can become the third from the end later. There are 2³ = 8 possibilities. Take two different 3-letter endings. They differ at some position. Add enough `b`s so that this position becomes the third from the end. Then one word is accepted and the other is rejected. Example: `aab` and `bab` differ in the first symbol, so the empty suffix already separates them. `aba` and `aaa` differ in the second symbol, so the suffix `b` separates them: `abab` is rejected, `aaab` is accepted. So all 8 states are needed.

4. Your construction builds only reachable subsets. For `third-from-end-a`, how many of the 16 subsets of {q0, q1, q2, q3} are never reached, and why do all reached ones contain q0?

   Answer: 8 subsets are reached and 8 are never reached. q0 loops on both `a` and `b`, and the start subset is {q0}. So after any word, q0 is still in the set. The subsets without q0 (8 of them, including ∅) can never appear.

5. Bonus only: what is the ε-closure, and where in `nfa-accepts?` and `nfa->dfa` did you have to apply it?

   Answer: The ε-closure of a set S is S plus every state that can be reached from S using only ε-transitions, also several in a row. I apply it in two places: to the start set ({q₀} becomes its ε-closure), and after every move on a symbol ("move on x, then close"). Both functions use the same `move` helper, so they handle ε the same way.

Sources and help used (if any): Lecture slides.
