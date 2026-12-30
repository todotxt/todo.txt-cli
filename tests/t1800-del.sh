#!/usr/bin/env bash

test_description='basic del functionality
'
. ./test-lib.sh

test_todo_session 'del usage' <<EOF
>>> todo.sh del B
usage: todo.sh del NR [TERM...]
=== 1
EOF

test_todo_session 'del nonexistant item' <<EOF
>>> todo.sh -f del 42
TODO: No task 42.
=== 1

>>> todo.sh -f del 42 Roses
TODO: No task 42.
=== 1
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
stop
EOF
test_todo_session 'basic del' <<EOF
>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
3 stop
--
TODO: 3 of 3 tasks shown

>>> todo.sh -f del 1
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 deleted.

>>> todo.sh -p list
2 (A) notice the sunflowers
3 stop
--
TODO: 2 of 2 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
stop
EOF
test_todo_session 'del with confirmation' <<EOF
>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
3 stop
--
TODO: 3 of 3 tasks shown

>>> printf n | todo.sh del 1
\\
TODO: No tasks were deleted.
=== 1

>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
3 stop
--
TODO: 3 of 3 tasks shown

>>> printf x | todo.sh del 1
\\
TODO: No tasks were deleted.
=== 1

>>> echo | todo.sh del 1
\\
TODO: No tasks were deleted.
=== 1

>>> printf y | todo.sh del 1
\\
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 deleted.

>>> todo.sh -p list
2 (A) notice the sunflowers
3 stop
--
TODO: 2 of 2 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
stop
EOF
test_todo_session 'del preserving line numbers' <<EOF
>>> todo.sh -f del 1
1 (B) smell the uppercase Roses +flowers @outside
TODO: 1 deleted.

>>> todo.sh -f del 1
TODO: No task 1.
=== 1

>>> todo.sh add A new task
4 A new task
TODO: 4 added.

>>> todo.sh -p list
2 (A) notice the sunflowers
4 A new task
3 stop
--
TODO: 3 of 3 tasks shown

>>> todo.sh -f -n del 2
2 (A) notice the sunflowers
TODO: 2 deleted.

>>> todo.sh add Another new task
3 Another new task
TODO: 3 added.

>>> todo.sh -p list
2 A new task
3 Another new task
1 stop
--
TODO: 3 of 3 tasks shown
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
(C) stop
EOF
test_todo_session 'basic del TERM' <<EOF
>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
3 (C) stop
--
TODO: 3 of 3 tasks shown

>>> todo.sh del 1 uppercase
1 (B) smell the uppercase Roses +flowers @outside
TODO: Removed 'uppercase' from task.
1 (B) smell the Roses +flowers @outside

>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the Roses +flowers @outside
3 (C) stop
--
TODO: 3 of 3 tasks shown

>>> todo.sh del 1 "the Roses"
1 (B) smell the Roses +flowers @outside
TODO: Removed 'the Roses' from task.
1 (B) smell +flowers @outside

>>> todo.sh del 1 m
1 (B) smell +flowers @outside
TODO: Removed 'm' from task.
1 (B) sell +flowers @outside

>>> todo.sh del 1 @outside
1 (B) sell +flowers @outside
TODO: Removed '@outside' from task.
1 (B) sell +flowers

>>> todo.sh del 1 sell
1 (B) sell +flowers
TODO: Removed 'sell' from task.
1 (B) +flowers
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
(C) stop at the red yellow green lights
EOF
test_todo_session 'del multiple TERMs' <<'EOF'
>>> todo.sh del 1 Roses @outside
1 (B) smell the uppercase Roses +flowers @outside
TODO: Removed 'Roses' and '@outside' from task.
1 (B) smell the uppercase +flowers

>>> todo.sh del 2 sunflowers '(A)' the
2 (A) notice the sunflowers
TODO: Removed 'sunflowers' and '(A)' and 'the' from task.
2 notice

>>> todo.sh del 3 green blue red
3 (C) stop at the red yellow green lights
TODO: 'green' and 'blue' and 'red' not found; no removal done.
=== 1

>>> todo.sh del 3 the '' yellow
usage: todo.sh del NR [TERM...]
=== 1
EOF

[ "$(echo A | sed 's/A\|B/X/')" = "X" ] \
    && test_todo_session 'del TERM with alternatives' <<'EOF'
>>> todo.sh del 3 'green\|blue\|red'
3 (C) stop at the red yellow green lights
TODO: Removed 'green\|blue\|red' from task.
3 (C) stop at the yellow lights
EOF


cat > todo.txt <<'EOF'
(B) read http://example.com/a.html and/or +flowers @outside
water 1/2 of the roses due:2026-05-01 [x] a/b
tabs should look like \\ /foo\/bar\/baz\ in the UI
EOF
test_todo_session 'del TERM with slashes and backslashes' <<'EOF'
>>> todo.sh del 1 http://example.com/a.html
1 (B) read http://example.com/a.html and/or +flowers @outside
TODO: Removed 'http://example.com/a.html' from task.
1 (B) read and/or +flowers @outside

>>> todo.sh del 1 and/or
1 (B) read and/or +flowers @outside
TODO: Removed 'and/or' from task.
1 (B) read +flowers @outside

>>> todo.sh del 1 nor/and
1 (B) read +flowers @outside
TODO: 'nor/and' not found; no removal done.
=== 1

>>> todo.sh del 2 '1\/2 of'
2 water 1/2 of the roses due:2026-05-01 [x] a/b
TODO: Removed '1\/2 of' from task.
2 water the roses due:2026-05-01 [x] a/b

>>> todo.sh del 3 '\\/bar'
3 tabs should look like \\ /foo\/bar\/baz\ in the UI
TODO: Removed '\\/bar' from task.
3 tabs should look like \\ /foo\/baz\ in the UI

>>> todo.sh del 3 '\\\\\\'
3 tabs should look like \\ /foo\/baz\ in the UI
TODO: '\\\\\\' not found; no removal done.
=== 1

>>> todo.sh del 3 '\\\\'
3 tabs should look like \\ /foo\/baz\ in the UI
TODO: Removed '\\\\' from task.
3 tabs should look like /foo\/baz\ in the UI
EOF

test_todo_session 'del TERM as a regular expression' <<'EOF'
>>> todo.sh del 2 'due:[0-9-]*'
2 water the roses due:2026-05-01 [x] a/b
TODO: Removed 'due:[0-9-]*' from task.
2 water the roses [x] a/b

>>> todo.sh del 2 '\[x\]'
2 water the roses [x] a/b
TODO: Removed '\[x\]' from task.
2 water the roses a/b

>>> todo.sh del 2 './.'
2 water the roses a/b
TODO: Removed './.' from task.
2 water the roses
EOF

cat > todo.txt <<'EOF'
copy C:\temp/a
EOF
test_todo_session 'del TERM with a slash in a bracket expression' <<'EOF'
>>> todo.sh del 1 'C:[^/]*'
1 copy C:\temp/a
TODO: Removed 'C:[^/]*' from task.
1 copy /a
EOF

cat > todo.txt <<EOF
(B) smell the uppercase Roses +flowers @outside
(A) notice the sunflowers
(C) stop at the red yellow green lights
EOF
test_todo_session 'del nonexistant TERM' <<EOF
>>> todo.sh del 1 dung
1 (B) smell the uppercase Roses +flowers @outside
TODO: 'dung' not found; no removal done.
=== 1

>>> todo.sh del 3 blue white black
3 (C) stop at the red yellow green lights
TODO: 'blue' and 'white' and 'black' not found; no removal done.
=== 1

>>> todo.sh -p list
2 (A) notice the sunflowers
1 (B) smell the uppercase Roses +flowers @outside
3 (C) stop at the red yellow green lights
--
TODO: 3 of 3 tasks shown
EOF

test_done
