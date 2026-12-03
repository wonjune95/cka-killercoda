#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
NS=exercise-55; banner "채점: 랩 55"
ensure_etcd_tools >/dev/null 2>&1
if etcdutl snapshot status /opt/etcd-backup.db >/dev/null 2>&1; then pass "/opt/etcd-backup.db is a valid etcd snapshot"; else fail "/opt/etcd-backup.db is missing or not a valid snapshot"; fi
if [ -d /var/lib/etcd-restore/member ]; then pass "snapshot restored into /var/lib/etcd-restore"; else fail "/var/lib/etcd-restore/member does not exist"; fi
for i in $(seq 1 20); do kubectl get --raw=/readyz >/dev/null 2>&1 && break; sleep 3; done
E="pod etcd-$(cp_node) -n kube-system"
kubectl wait --for=condition=Ready $E --timeout=120s >/dev/null 2>&1
eq "etcd static Pod uses hostPath /var/lib/etcd-restore" "$(jp '{.spec.volumes[?(@.name=="etcd-data")].hostPath.path}' $E)" /var/lib/etcd-restore
eq "etcd pod Ready" "$(jp '{.status.conditions[?(@.type=="Ready")].status}' $E)" True
extra_manifests
NR=$(kubectl get nodes --no-headers 2>/dev/null | awk '$2!="Ready"' | wc -l); NT=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
if [ "$NT" -ge 1 ] && [ "$NR" = 0 ]; then pass "all nodes Ready"; else fail "not all nodes are Ready"; fi
check "ConfigMap before-backup exists" kubectl get configmap before-backup -n $NS
if kubectl get ns $NS >/dev/null 2>&1 && ! kubectl get configmap after-backup -n $NS >/dev/null 2>&1; then pass "ConfigMap after-backup is gone"; else fail "ConfigMap after-backup still exists (or the API server does not answer)"; fi
summary
