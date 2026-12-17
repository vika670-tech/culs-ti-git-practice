# Janet: from DFA to transducers

EIEC4E / INFOAN1 · Theoretical Informatics · Seminar after Lecture 8

A DFA answers once, at the end. A transducer answers as it goes. Today you turn the parity DFA into a Mealy machine and a Moore machine. Then you write one function that runs any Mealy machine from its table. Work in [transducers.janet](transducers.janet).

Sync your fork first, as in [the DFA lab](../janet-dfa/README.md): `git sync` if you set up the alias.

Run the file from the root of your working copy:

```sh
janet labs/janet-transducers/transducers.janet
```

The starter stops at the first unfinished task and names it. Each task you finish moves the stop further down.

## 1. Mealy parity

`start`, `transitions` and `step` are the same as in Lecture 7. `parity-symbol` turns a state into `"E"` or `"O"`.

Complete `mealy-parity`. For each input byte, take the transition first, then append the symbol of the state you just entered. Collect the output in a fresh `@""` buffer and return `(string output)`.

Predict before you run it:

| Input | Mealy output |
| --- | --- |
| `""` | ? |
| `"101"` | ? |
| `"1011"` | ? |

How long is the output for an input of length n?

## 2. Moore parity

Use today's Moore convention: emit the start state's symbol before reading anything, then the symbol of each state you enter.

Complete `moore-parity`. What does it return for `""`, and for `"101"`? How long is its output for an input of length n?

## 3. One table, any Mealy machine

The parity shortcut (output = the destination's symbol) does not work for every machine. The one-state copier from the lecture shows why: its output depends on the input bit, not on the state.

A general Mealy machine keeps both answers in each cell of its table, as `[next-state output]`:

```janet
(def copier
  {:start :q
   :table {:q {48 [:q "0"] 49 [:q "1"]}}})
```

Complete `run-mealy`, which runs any such machine on an input. A missing cell is invalid input: raise `"Expected 0 or 1"`, as `step` does.

What should the copier return for `""`? For `"0110"`?

## 4. Parity as a table

Fill in `parity-machine` in the same shape as `copier`, using the table from the lecture's "Fill the Mealy table" slide. The checks compare `(run-mealy parity-machine w)` with your `mealy-parity` on every binary word up to length 4.

## 5. Bonus: a two-state Moore copier

Complete `run-moore`, which emits the start state's output and then the output of every state it enters. Its machine names an output for each state and a next state for each cell:

```janet
{:start :q0
 :outputs {:q0 "0" :q1 "1"}
 :transitions {:q0 {48 ... 49 ...} :q1 {48 ... 49 ...}}}
```

Fill in `moore-copier` so that, once its first symbol (the initial output) is dropped, it copies its input. Why can no one-state Moore machine do this?

## 6. Predict, run, and commit

When the file prints `All transducer checks passed.`, temporarily add `(mealy-parity "10x")` at the end and run again. Expect an invalid-input error, with no `"OO"` printed first. Remove the line before committing.

Use the Git loop: edit, inspect, stage, review, commit and push. On GitHub, open your commit and show your partner `run-mealy` and your `parity-machine` table.
