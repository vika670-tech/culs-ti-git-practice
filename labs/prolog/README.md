# Prolog: reachability and search order

EIEC4E / INFOAN1 · Theoretical Informatics · Lab 04

Define when one node of a graph can reach another, then predict and trace how Prolog searches for the answers. The order of clauses and facts decides which answers come first, and whether any come at all.

## Submit

Work in your fork, as in the Git basics sections of [the DFA lab](../janet-dfa/README.md). Sync it first: `git sync` if you set up the alias.

Answer every exercise in one PDF and save it in your working copy as `homework/lab04/Prolog.pdf`. Then commit and push it:

```sh
git add homework/lab04/Prolog.pdf
git commit -m "Add Lab 04 Prolog answers"
git push origin main
```

## The graph

Exercises 01 to 05 use these facts:

```prolog
edge(a, b).
edge(b, c).
edge(a, d).
edge(d, e).
```

## Exercise 01

Define `reachable(X, Y)` using two clauses:

a) There is a direct edge from `X` to `Y`.

b) There is an edge from `X` to `Z` and a route from `Z` to `Y`.

## Exercise 02

Predict the answers using `reachable/2`:

a) `?- reachable(a, e).`

b) `?- reachable(a, a).`

c) `?- reachable(X, e).`

## Exercise 03

Trace the first proof of `?- reachable(a, e).`

- Which goal fails first?
- Which edge does Prolog try first from `a`?
- Where does it backtrack, and what makes it succeed?

## Exercise 04

Predict every answer of `?- reachable(a, X).`, in the order Prolog returns them.

## Exercise 05

Define `recursive_first/2` with the same two clauses as `reachable/2`, but with the recursive clause first. Then query `?- recursive_first(a, X).`

a) Does it finish? In what order do the answers appear?

b) Does this search return the shortest routes first?

## Exercise 06

Use `reachable/2` and add one more fact after the others:

```prolog
edge(c, e).
```

a) Which routes prove `reachable(a, e)`?

b) What does `?- reachable(a, X).` return, in order?

## Exercise 07

Use `reachable/2` with these facts instead:

```prolog
edge(a, b).
edge(b, c).
edge(a, d).
edge(d, e).
edge(c, a).
```

Query `?- reachable(a, e).`

a) Is there a route from `a` to `e`?

b) Does Prolog find it? Trace the recursive calls.

## Using AI

You may use AI, but plagiarism of any kind is not allowed and will be reported to the school administration. If you use AI, expect questions in the oral exam about any answer that looks generated. What matters is that you understand the problem, not who wrote the answer.
