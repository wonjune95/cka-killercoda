#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../../lib/common.sh"
banner "채점: 모의고사 3회 Q4"
EXP=$(kubectl -n project-c13 get pod -o jsonpath='{range .items[?(@.status.qosClass=="BestEffort")]}{.metadata.name}{"\n"}{end}' 2>/dev/null | sort | tr '\n' ' ')
nonempty "BestEffort Pods exist in project-c13" "$EXP"
GOT=$(filecontent /root/mock3/4/pods-terminated-first.txt | sort | tr '\n' ' ')
# Pods of a Deployment get new names when they are recreated (Q03 and Q08 drain a node): compare without the last name part
own(){ tr ' ' '\n' | sed -E 's/-[a-z0-9]{5}$//' | sort | tr '\n' ' '; }
if [ "$GOT" != "$EXP" ] && [ "$(echo "$GOT" | own)" = "$(echo "$EXP" | own)" ]; then GOT=$EXP; fi
eq "pods-terminated-first.txt lists exactly the BestEffort Pods" "$GOT" "$EXP"
summary
