# Task 3: a command language parsed with a PEG.
# Self-check from assignments/automata-peg: janet peg/test.janet
#
# Write the grammar from the spec as rules of one PEG. Convert numbers,
# escapes and durations with captures inside the grammar, so that :main
# captures exactly one value: the finished dictionary.
#
# Every command rule pushes key, value, key, value ... captures, and
# `(/ ... struct)` turns them into the finished dictionary. Optional
# parts that are absent push nothing, so their keys are missing.

(defn- minutes [h m] (+ (* 60 h) m))
(defn- hours [h] (* 60 h))

(def grammar
  (peg/compile
    ~{:S (some " ")
      :_ (any " ")
      # The end of a word: a space or the end of the line, not consumed.
      :wend (+ -1 (> 0 " "))
      :digits (some (range "09"))

      # TITLE: quoted with \" and \\ escapes, or bare words.
      :escape (+ (/ `\"` `"`) (/ `\\` `\`))
      :plain (<- (if-not (set "\"\\") 1))
      :quoted (* `"` (% (some (+ :escape :plain))) `"` :wend)
      :keyword (* (+ "due" "at" "for") :wend)
      :word (* (! :keyword) (! "#") (some (if-not (set " \"") 1)))
      :bare (<- (* :word (any (* :S :word))))
      :title (* (constant :title) (+ :quoted :bare))

      # TAGS: always present, possibly empty.
      :tag (* :S "#" (<- (some (+ (range "az" "09") "-"))) :wend)
      :tags (* (constant :tags) (group (any :tag)))

      # DATE, TIME, DURATION, ID.
      :month (+ (* "0" (range "19")) (* "1" (range "02")))
      :day (+ (* "0" (range "19")) (* (set "12") (range "09")) (* "3" (set "01")))
      :date (/ (* (constant :year) (number (4 (range "09"))) "-"
                  (constant :month) (number :month) "-"
                  (constant :day) (number :day) :wend)
               ,struct)
      :hour (+ (* (set "01") (range "09")) (* "2" (range "03")))
      :minute (* (range "05") (range "09"))
      :time (/ (* (constant :hour) (number :hour) ":"
                  (constant :minute) (number :minute) :wend)
               ,struct)
      # Longest form first: ordered choice never comes back to try it.
      :duration (+ (* (/ (* (number :digits) "h" (number :digits) "m") ,minutes) :wend)
                   (* (/ (* (number :digits) "h") ,hours) :wend)
                   (* (number :digits) "m" :wend))
      :id (* (number (* (range "19") (any (range "09")))) :wend)

      # Optional parts, each with its leading space.
      :at (* :S "at" :wend :S (constant :time) :time)
      :due (* :S "due" :wend :S (constant :date) :date (? :at))
      :for (* :S "for" :wend :S (constant :duration) :duration)
      :range (* (constant :range)
                (+ (* "today" (constant :today))
                   (* "week" (constant :week))
                   (* "all" (constant :all)))
                :wend)

      # The five commands.
      :add (/ (* "add" :wend (constant :command) (constant :add)
                 :S :title :tags (? :due) (? :for))
              ,struct)
      :start (/ (* "start" :wend (constant :command) (constant :start)
                   :S :title :tags (? :at))
                ,struct)
      :stop (/ (* "stop" :wend (constant :command) (constant :stop) (? :at))
               ,struct)
      :done (/ (* "done" :wend (constant :command) (constant :done)
                  :S (constant :id) :id)
               ,struct)
      :list (/ (* "list" :wend (constant :command) (constant :list)
                  (? (* :S :range)) :tags)
               ,struct)

      :main (* :_ (+ :add :start :stop :done :list) :_ -1)}))

(defn parse
  "The command `line` as a dictionary, or nil when it is not a command."
  [line]
  (first (peg/match grammar line)))
