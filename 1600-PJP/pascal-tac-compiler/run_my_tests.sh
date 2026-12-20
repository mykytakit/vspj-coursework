#!/bin/bash
# Runs the compiler on every file in tests/ and checks the result:
#   RPx_OK.pjp   must be accepted and produce exactly tests/expected/RPx_OK.tac
#   RPx_ERR.pjp  must be rejected with exactly the message in tests/expected/RPx_ERR.txt
#
# Usage: ./run_my_tests.sh   (or: make test)

cd "$(dirname "$0")" || exit 1
BIN="./pjp.exe"
make >/dev/null || { echo "Build failed" >&2; exit 1; }

passed=0
failed=0

report() {  # name, 0 = passed
    if [ "$2" -eq 0 ]; then
        echo "PASS  $1"; passed=$((passed + 1))
    else
        echo "FAIL  $1"; failed=$((failed + 1))
    fi
}

for file in tests/*_OK.pjp; do
    name=$(basename "$file" .pjp)
    actual=$(timeout 5 "$BIN" "$file" 2>/dev/null); code=$?
    [ "$code" -eq 0 ] && [ "$actual" = "$(cat "tests/expected/$name.tac")" ]
    report "$name" $?
done

for file in tests/*_ERR.pjp; do
    name=$(basename "$file" .pjp)
    actual=$(timeout 5 "$BIN" "$file" 2>&1 >/dev/null); code=$?
    [ "$code" -eq 1 ] && [ "$actual" = "$(cat "tests/expected/$name.txt")" ]
    report "$name" $?
done

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
