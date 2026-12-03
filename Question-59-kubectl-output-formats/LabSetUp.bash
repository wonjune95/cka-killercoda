#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
bash "$HERE/cleanup.sh"
NS=exercise-59; kubectl create ns $NS >/dev/null; mkdir -p /root/lab59
kubectl -n $NS run web-a --image=nginx:1.27 --labels=app=web,tier=frontend >/dev/null
kubectl -n $NS run web-b --image=nginx:1.27 --labels=app=web,tier=edge >/dev/null
kubectl -n $NS run db --image=nginx:1.27 --labels=app=db,tier=backend >/dev/null
kubectl -n $NS create service clusterip redis-svc --tcp=6379:6380 >/dev/null
kubectl -n $NS wait --for=condition=Ready pod --all --timeout=180s >/dev/null
echo "Lab ready. Write the scripts into /root/lab59/."
