# Question 55 - etcd backup and restore  (Cluster Architecture | Hard | 20 min)
# 한글: etcd 스냅샷을 저장하고, 그 뒤에 생긴 변경을 스냅샷 복원으로 되돌린다. (현재 커리큘럼에는 없지만 오래 단골이던 유형)
#
# etcd runs as a static Pod on controlplane (endpoint https://127.0.0.1:2379, certificates in
# /etc/kubernetes/pki/etcd). Namespace exercise-55 contains the ConfigMap before-backup.
#
# 1. Save a snapshot of etcd to /opt/etcd-backup.db
# 2. After the backup, create the ConfigMap after-backup in namespace exercise-55
#    (this is the "unwanted change" the restore has to undo)
# 3. Restore the snapshot into the new data directory /var/lib/etcd-restore and make the etcd
#    static Pod use that directory
# 4. Make sure the cluster works again: both nodes Ready, ConfigMap before-backup still exists,
#    ConfigMap after-backup is gone
#
# etcdctl and etcdutl are installed on controlplane.
# Do NOT keep backup copies inside /etc/kubernetes/manifests - kubelet runs every file there.
