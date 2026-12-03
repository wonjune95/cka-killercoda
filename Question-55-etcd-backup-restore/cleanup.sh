#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
M=/etc/kubernetes/manifests/etcd.yaml; B=/root/.cka-lab/q55-etcd.yaml
if [ -f $B ]; then
  if ! cmp -s $B $M; then
    cp $B $M
    echo "Restored the original etcd manifest - waiting for the control plane ..."
    sleep 20; restart_control_plane
  fi
  rm -f $B
fi
del_ns exercise-55
rm -rf /var/lib/etcd-restore
rm -f /opt/etcd-backup.db
true
