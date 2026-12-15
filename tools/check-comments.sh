#!/bin/bash
status=0
for f in src/*.y src/*.l src/*.cpp src/*.h; do
    [ -e "$f" ] || continue
    hits=$(sed -e 's|"//"||g' -e 's|"/\*"||g' "$f" | grep -nE '//|/\*')
    if [ -n "$hits" ]; then
        echo "$f:"
        echo "$hits"
        status=1
    fi
done
[ $status -eq 0 ] && echo "comments: none"
exit $status
