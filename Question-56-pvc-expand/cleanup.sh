#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
del_ns exercise-56
kubectl delete pv data-pv-56 --ignore-not-found >/dev/null 2>&1
kubectl delete storageclass manual-expand --ignore-not-found >/dev/null 2>&1
rm -f /root/.cka-lab/q56-uids
true
