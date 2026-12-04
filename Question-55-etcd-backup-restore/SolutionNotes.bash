# 1. Snapshot (the flags are the ones in /etc/kubernetes/manifests/etcd.yaml)
grep -E 'listen-client-urls|trusted-ca-file|cert-file|key-file|data-dir' /etc/kubernetes/manifests/etcd.yaml
etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/etcd-backup.db
etcdutl snapshot status /opt/etcd-backup.db -w table

# 2. The unwanted change
kubectl -n exercise-55 create configmap after-backup --from-literal=state=unwanted

# 3. Restore into a NEW directory, then point the etcd static Pod (hostPath of volume etcd-data) at it
etcdutl snapshot restore /opt/etcd-backup.db --data-dir /var/lib/etcd-restore
sed -i 's#path: /var/lib/etcd$#path: /var/lib/etcd-restore#' /etc/kubernetes/manifests/etcd.yaml
grep -n 'path: /var/lib/etcd' /etc/kubernetes/manifests/etcd.yaml
until crictl ps --name etcd --state running -q | grep -q .; do sleep 3; done      # kubelet starts a new etcd container
# The other control plane components still cache the old data - recreate them
crictl rm -f $(crictl ps -q --name 'kube-(apiserver|controller-manager|scheduler)')
systemctl restart kubelet
until kubectl get --raw=/readyz >/dev/null 2>&1; do sleep 3; done
ssh node01 systemctl restart kubelet                       # the worker's kubelet remembers the old revisions too

# 4. Verify
kubectl get nodes
kubectl -n exercise-55 get configmap                       # before-backup is there, after-backup is gone
# Note: old etcd (3.5 and earlier) restored with "etcdctl snapshot restore"; that subcommand was removed - use etcdutl.
# Note: old guides prefix the command with ETCDCTL_API=3. It has been the default for years and is not needed.
# Note: only the hostPath changes. --data-dir=/var/lib/etcd inside the container stays the same.
