#!/bin/bash
bin=./tablang
pass=0
fail=0

for f in tests/syntax/ok/*.tl; do
    [ -e "$f" ] || continue
    if $bin "$f" >/dev/null 2>&1; then
        pass=$((pass + 1))
    else
        echo "FAIL $f: expected exit 0"
        fail=$((fail + 1))
    fi
done

for f in tests/syntax/err/*.tl; do
    [ -e "$f" ] || continue
    want=$(cat "${f%.tl}.expect")
    err=$($bin "$f" 2>&1 >/dev/null)
    code=$?
    if [ $code -eq 1 ] && grep -qE "$want([^0-9]|$)" <<< "$err"; then
        pass=$((pass + 1))
    else
        echo "FAIL $f: expected exit 1 and \"$want\", got exit $code: $err"
        fail=$((fail + 1))
    fi
done

echo "$pass passed, $fail failed"
[ $fail -eq 0 ]
