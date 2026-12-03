#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/../lib/common.sh"
bash "$HERE/cleanup.sh"
NS=exercise-56; kubectl create ns $NS >/dev/null; mkdir -p /root/.cka-lab
cat <<YAML | kubectl apply -f - >/dev/null
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: manual-expand
provisioner: kubernetes.io/no-provisioner
volumeBindingMode: Immediate
---
apiVersion: v1
kind: PersistentVolume
metadata:
  name: data-pv-56
spec:
  capacity:
    storage: 200Mi
  accessModes: ["ReadWriteOnce"]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual-expand
  hostPath:
    path: /opt/lab56-data
    type: DirectoryOrCreate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pvc
  namespace: $NS
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: manual-expand
  volumeName: data-pv-56
  resources:
    requests:
      storage: 50Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: $NS
spec:
  containers:
  - name: app
    image: nginx:1.27
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: data-pvc
YAML
kubectl -n $NS wait --for=condition=Ready pod/app --timeout=180s >/dev/null
echo "$(jp '{.metadata.uid}' pvc data-pvc -n $NS) $(jp '{.metadata.uid}' pod app -n $NS)" > /root/.cka-lab/q56-uids
kubectl -n $NS get pvc,pod
echo "Lab ready. Pod app uses PVC data-pvc in namespace exercise-56."
