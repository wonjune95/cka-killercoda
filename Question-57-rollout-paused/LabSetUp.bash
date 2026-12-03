#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
bash "$HERE/cleanup.sh"
NS=exercise-57; kubectl create ns $NS >/dev/null; mkdir -p /root/.cka-lab
kubectl -n $NS create deployment stream --image=nginx:1.26 --replicas=3 >/dev/null
kubectl -n $NS rollout status deployment stream --timeout=180s >/dev/null
kubectl -n $NS rollout pause deployment stream >/dev/null
kubectl -n $NS set image deployment stream nginx=nginx:1.27 >/dev/null
jp '{.metadata.uid}' deployment stream -n $NS > /root/.cka-lab/q57-uid
sleep 3; kubectl -n $NS get deployment stream
echo "Lab ready. Deployment stream is in namespace exercise-57."
