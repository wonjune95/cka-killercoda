#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
bash "$HERE/cleanup.sh"
NS=exercise-58; M=/etc/kubernetes/manifests/kube-controller-manager.yaml; mkdir -p /root/.cka-lab
cp $M /root/.cka-lab/q58-kube-controller-manager.yaml
sed -i 's/^\(\s*- \)kube-controller-manager$/\1kube-controller-manger/' $M
echo "Breaking a control plane component ..."
for i in $(seq 1 30); do crictl ps --name kube-controller-manager --state running -q 2>/dev/null | grep -q . || break; sleep 3; done
sleep 5
kubectl create ns $NS >/dev/null
kubectl -n $NS create deployment video-app --image=nginx:1.27 --replicas=2 >/dev/null
sleep 5; kubectl -n $NS get deployment video-app
echo "Lab ready. Deployment video-app in namespace exercise-58 has no Pods."
