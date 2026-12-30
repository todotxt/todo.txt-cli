#!/usr/bin/env bash

test_description='basic move functionality
'
. ./test-lib.sh

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
EOF
cat > done.txt <<EOF
x 2009-02-13 make the coffee +wakeup
x 2009-02-13 smell the coffee +wakeup
EOF

test_todo_session 'nonexistant files' <<EOF
>>> todo.sh move 1 garden.txt
TODO: Destination file garden.txt does not exist.
=== 1

>>> todo.sh move 1 done.txt garden.txt
TODO: Source file garden.txt does not exist.
=== 1
EOF

test_todo_session 'empty filename' <<EOF
>>> todo.sh move 1 ""
usage: todo.sh mv NR DEST [SRC]
=== 1

>>> todo.sh move 1 done.txt ""
usage: todo.sh mv NR DEST [SRC]
=== 1
EOF

test_todo_session 'basic move with implicit source' <<EOF
>>> todo.sh -f move 1 done.txt
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 moved to 3 in DONE.

>>> todo.sh -p ls
2 (A) notice the sunflowers
--
TODO: 1 of 1 tasks shown

>>> todo.sh -p listfile done.txt
3 (B) smell the uppercase Roses +flowers @outside
1 x 2009-02-13 make the coffee +wakeup
2 x 2009-02-13 smell the coffee +wakeup
--
DONE: 3 of 3 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
EOF
cat > done.txt <<EOF
x 2009-02-13 make the coffee +wakeup
x 2009-02-13 smell the coffee +wakeup
EOF
test_todo_session 'basic move with confirmation' <<EOF
>>> printf y | todo.sh move 1 done.txt 2>&1
\\
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 moved to 3 in DONE.

>>> todo.sh -p ls
2 (A) notice the sunflowers
--
TODO: 1 of 1 tasks shown

>>> todo.sh -p listfile done.txt
3 (B) smell the uppercase Roses +flowers @outside
1 x 2009-02-13 make the coffee +wakeup
2 x 2009-02-13 smell the coffee +wakeup
--
DONE: 3 of 3 tasks shown
EOF

test_todo_session 'basic move with passed source' <<EOF
>>> todo.sh -f move 2 todo.txt done.txt
2 x 2009-02-13 smell the coffee +wakeup
DONE: 2 moved to 3 in TODO.

>>> todo.sh -p ls
2 (A) notice the sunflowers
3 x 2009-02-13 smell the coffee +wakeup
--
TODO: 2 of 2 tasks shown

>>> todo.sh -p listfile done.txt
3 (B) smell the uppercase Roses +flowers @outside
1 x 2009-02-13 make the coffee +wakeup
--
DONE: 2 of 2 tasks shown
EOF

echo -n 'this is a first task without newline' > todo.txt
cat > done.txt <<EOF
x 2009-02-13 make the coffee +wakeup
x 2009-02-13 smell the coffee +wakeup
EOF
test_todo_session 'move to destination without EOL' <<EOF
>>> todo.sh -f move 2 todo.txt done.txt
2 x 2009-02-13 smell the coffee +wakeup
DONE: 2 moved to 2 in TODO.

>>> todo.sh -p ls
1 this is a first task without newline
2 x 2009-02-13 smell the coffee +wakeup
--
TODO: 2 of 2 tasks shown

>>> todo.sh -p listfile done.txt
1 x 2009-02-13 make the coffee +wakeup
--
DONE: 1 of 1 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
EOF
test_todo_session 'move within the same file' <<EOF
>>> todo.sh -f move 1 todo.txt
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 moved to 3 in TODO.

>>> todo.sh -p ls
2 (A) notice the sunflowers
3 (B) smell the uppercase Roses +flowers @outside
--
TODO: 2 of 2 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
EOF
cat > done.txt <<EOF
x 2009-02-13 make the coffee +wakeup
EOF
chmod a-w done.txt
# Some users can write to read-only files, e.g. root.
[ -w done.txt ] \
    || test_todo_session 'move to a destination that cannot be written' <<EOF
>>> todo.sh -f move 1 done.txt 2>/dev/null
=== 1

>>> todo.sh -f move 1 done.txt 2>&1 | tail -n 1
TODO: Error writing to $HOME/done.txt. No tasks moved.

>>> todo.sh -p ls
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
--
TODO: 2 of 2 tasks shown

>>> todo.sh -p listfile done.txt
1 x 2009-02-13 make the coffee +wakeup
--
DONE: 1 of 1 tasks shown
EOF
chmod u+w done.txt

mkdir readonly
cat > readonly/source.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
EOF
chmod a-w readonly readonly/source.txt  # Need to write-protect the directory as well, otherwise the file can be recreated.
[ -w readonly/source.txt ] \
    || test_todo_session 'move from a source that cannot be rewritten' <<EOF
>>> todo.sh -f move 1 done.txt readonly/source.txt 2>/dev/null
=== 1

>>> todo.sh -p listfile readonly/source.txt
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
--
SOURCE: 2 of 2 tasks shown

>>> todo.sh -p listfile done.txt
2 (B) smell the uppercase Roses +flowers @outside
1 x 2009-02-13 make the coffee +wakeup
--
DONE: 2 of 2 tasks shown

>>> todo.sh -f move 1 done.txt readonly/source.txt 2>&1 | tail -n 1
SOURCE: Error removing task 1. It is now also in $HOME/done.txt.
EOF
chmod u+w readonly readonly/source.txt

touch garden.txt
mkdir household
cat > household/chores.txt <<EOF
water the flowers
mow the lawn
EOF
test_todo_session 'move path variations' <<'EOF'
>>> todo.sh -f move 2 garden.txt household/chores.txt
2 mow the lawn
CHORES: 2 moved to 1 in GARDEN.

>>> todo.sh -f move 1 household/chores "$HOME/garden.txt"
1 mow the lawn
GARDEN: 1 moved to 3 in CHORES.

>>> todo.sh -f move 3 garden ./household/chores
3 mow the lawn
CHORES: 3 moved to 2 in GARDEN.
EOF

test_done
