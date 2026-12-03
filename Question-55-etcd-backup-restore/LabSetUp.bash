#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
bash "$HERE/cleanup.sh"
NS=exercise-55; mkdir -p /root/.cka-lab
ensure_etcd_tools || { echo "etcdctl / etcdutl could not be installed on this host - this lab cannot run here."; exit 1; }
cp /etc/kubernetes/manifests/etcd.yaml /root/.cka-lab/q55-etcd.yaml
kubectl create ns $NS >/dev/null
kubectl -n $NS create configmap before-backup --from-literal=state=keep >/dev/null
echo "Lab ready. ConfigMap before-backup is in namespace exercise-55."
echo "Tip: this lab replaces the etcd data - './lab.sh 55 cleanup' puts the original etcd back."
