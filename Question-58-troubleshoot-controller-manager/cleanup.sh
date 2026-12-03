#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
B=/root/.cka-lab/q58-kube-controller-manager.yaml
if [ -f $B ]; then
  cp $B /etc/kubernetes/manifests/kube-controller-manager.yaml
  rm -f $B
  for i in $(seq 1 30); do crictl ps --name kube-controller-manager --state running -q 2>/dev/null | grep -q . && break; sleep 3; done
fi
del_ns exercise-58
true
