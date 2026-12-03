#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
NS=exercise-59; D=/root/lab59; banner "채점: 랩 59"
uses(){ grep -Eq "(^|[;&|[:space:]])kubectl[[:space:]]" "$1" 2>/dev/null; }
# 1. sorted by creation time
F=$D/pods-by-age.sh
if uses $F && grep -q -- '--sort-by' $F; then pass "pods-by-age.sh uses kubectl --sort-by"; else fail "pods-by-age.sh does not use kubectl with --sort-by"; fi
WANT=$(kubectl get pods -A --sort-by=.metadata.creationTimestamp -o jsonpath='{range .items[*]}{.metadata.namespace}/{.metadata.name}{"\n"}{end}' 2>/dev/null)
GOT=$(bash $F 2>/dev/null | awk 'NR>1{print $1"/"$2}')
if [ -n "$GOT" ] && [ "$GOT" = "$WANT" ]; then pass "pods-by-age.sh lists the Pods of all namespaces, oldest first"; else fail "pods-by-age.sh output is not all Pods (NAMESPACE NAME ...) sorted by creation time"; fi
# 2. custom columns
F=$D/pod-ips.sh; OUT=$(bash $F 2>/dev/null)
if echo "$OUT" | head -1 | grep -Eq '^NAME +IP *$'; then pass "pod-ips.sh prints the headers NAME and IP"; else fail "pod-ips.sh header is not 'NAME IP'"; fi
WANT=$(kubectl get pods -n $NS -o jsonpath='{range .items[*]}{.metadata.name} {.status.podIP}{"\n"}{end}' 2>/dev/null | sort)
GOT=$(echo "$OUT" | awk 'NR>1{print $1" "$2}' | sort)
if [ -n "$GOT" ] && [ "$GOT" = "$WANT" ]; then pass "pod-ips.sh lists the name and IP of the 3 Pods"; else fail "pod-ips.sh rows are not the Pod names and IPs of $NS"; fi
# 3 + 4. jsonpath
F=$D/target-port.sh
if uses $F && grep -q jsonpath $F; then pass "target-port.sh uses kubectl with jsonpath"; else fail "target-port.sh does not use kubectl with jsonpath"; fi
eq "target-port.sh prints 6380" "$(bash $F 2>/dev/null | tr -d '[:space:]')" 6380
F=$D/label.sh
if uses $F && grep -q jsonpath $F; then pass "label.sh uses kubectl with jsonpath"; else fail "label.sh does not use kubectl with jsonpath"; fi
eq "label.sh prints frontend" "$(bash $F 2>/dev/null | tr -d '[:space:]')" frontend
summary
