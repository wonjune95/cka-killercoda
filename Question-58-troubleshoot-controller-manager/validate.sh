#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
NS=exercise-58; banner "채점: 랩 58"
OK=0; for i in $(seq 1 20); do crictl ps --name kube-controller-manager --state running -q 2>/dev/null | grep -q . && { OK=1; break; }; sleep 3; done
if [ $OK = 1 ]; then pass "kube-controller-manager container Running"; else fail "kube-controller-manager container is not running"; fi
eq "kube-controller-manager pod Ready" "$(jp '{.status.conditions[?(@.type=="Ready")].status}' pod kube-controller-manager-$(cp_node) -n kube-system)" True
extra_manifests
[ $OK = 1 ] && kubectl -n $NS rollout status deployment video-app --timeout=120s >/dev/null 2>&1
eq "video-app has 2 Ready replicas" "$(jp '{.status.readyReplicas}' deployment video-app -n $NS)" 2
summary
