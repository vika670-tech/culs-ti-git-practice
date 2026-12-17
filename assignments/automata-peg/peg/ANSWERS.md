# Task 3: answers

Answer in a few sentences each, in your own words.

1. Is the set of valid command lines a regular language? Argue why or why not. If it is, why is a PEG still a good tool for this task?

   Answer: Yes, it is regular. There is no nesting and nothing has to be counted without a bound: the keywords are fixed, the quoted title is a simple loop with two escapes, and dates, times, durations and ids are fixed patterns. So a (large) regular expression or DFA could recognise it. A PEG is still better here, because we need more than yes/no: we need the parts as a dictionary with numbers and unescaped strings. Captures do that inside the grammar, and named rules like `:date` or `:wend` are much easier to read and reuse than one huge regex.

2. `add Pay rent due 2026-02-31` parses, but there is no 31 February. Is that a problem of syntax or of semantics? Where would you check it, and why not in the grammar?

   Answer: It is semantics. The text has the right form YYYY-MM-DD, but the meaning is wrong. I would check it after parsing, in normal code, using a calendar function. The grammar would get very complicated (month lengths, leap years), and it would mix "is the form correct?" with "does it make sense?".

3. What happens with `for 1h30m` if DURATION tries `Nh` before `NhMm`? Explain it with how ordered choice and the full-line match work.

   Answer: `Nh` matches `1h` and succeeds, so the ordered choice takes it and never tries `NhMm`. Then the rest of the grammar sees `30m`: it is not the end of a word, and the line must end with `-1`, so the whole match fails and `parse` returns nil. A PEG does not come back to try another alternative after one succeeded. That is why the longest form `NhMm` must come first.

4. A context-free grammar can be ambiguous: one string, two parse trees. Why can a PEG never return two different results for one input? What does it give up in exchange?

   Answer: In a PEG every choice is ordered: the first alternative that succeeds wins, and the others are never tried. So for a given input there is only one way to run the grammar, and one result. In exchange it gives up the "try everything" view of a CFG: the order of alternatives matters, a wrong order silently rejects valid input (like question 3), and some grammars are harder to write.

Sources and help used (if any): Janet PEG documentation.
