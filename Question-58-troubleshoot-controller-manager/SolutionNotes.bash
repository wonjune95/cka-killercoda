kubectl -n exercise-58 get deployment,replicaset,pod       # no ReplicaSet, no Pod -> nobody acts on the Deployment
kubectl get pods -n kube-system                            # kube-controller-manager is not Running
kubectl -n kube-system describe pod -l component=kube-controller-manager | tail -8
#   ... exec: "kube-controller-manger": executable file not found in $PATH
crictl ps -a --name kube-controller-manager                # no running container
journalctl -u kubelet --no-pager | grep -i controller-manager | tail -3
grep -n 'kube-controller-man' /etc/kubernetes/manifests/kube-controller-manager.yaml
sed -i 's/- kube-controller-manger$/- kube-controller-manager/' /etc/kubernetes/manifests/kube-controller-manager.yaml
sleep 30; crictl ps --name kube-controller-manager         # Running
kubectl -n exercise-58 rollout status deployment video-app
kubectl -n exercise-58 get pods
# Note: scheduler down -> Pods exist but stay Pending.  controller-manager down -> no ReplicaSet / Pods are created at all.
