#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
NS=exercise-57; D="deployment stream -n $NS"; banner "채점: 랩 57"
eq "Deployment stream was not recreated" "$(jp '{.metadata.uid}' $D)" "$(cat /root/.cka-lab/q57-uid 2>/dev/null)"
if [ "$(jp '{.spec.paused}' $D)" = true ]; then fail "Deployment stream is still paused"; else pass "Deployment stream is not paused"; fi
eq "Deployment image is nginx:1.27" "$(jp '{.spec.template.spec.containers[0].image}' $D)" nginx:1.27
kubectl rollout status $D --timeout=90s >/dev/null 2>&1
eq "3 replicas updated and Ready" "$(jp '{.status.updatedReplicas}/{.status.readyReplicas}/{.status.replicas}' $D)" 3/3/3
IM=$(kubectl get pods -n $NS -l app=stream -o jsonpath='{range .items[*]}{.metadata.deletionTimestamp}|{.spec.containers[0].image}{"\n"}{end}' 2>/dev/null | grep '^|' | cut -d'|' -f2 | sort -u | tr '\n' ' ')
eq "every running Pod uses nginx:1.27" "$IM" "nginx:1.27 "
summary
