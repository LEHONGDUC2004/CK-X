#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/top-pod.txt
[[ -s $f ]] || fail "$f does not exist"
want=$(live_pods burner load | head -1)
[[ $(tr -d ' \n\r' < $f) == "$want" ]] || fail "$f holds '$(head -c 80 $f)' (expected the name of the Pod that uses the most CPU)"
