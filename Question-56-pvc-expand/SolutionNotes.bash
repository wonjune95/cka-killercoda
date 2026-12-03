kubectl -n exercise-56 get pvc data-pvc                    # Bound, StorageClass manual-expand
kubectl -n exercise-56 patch pvc data-pvc -p '{"spec":{"resources":{"requests":{"storage":"150Mi"}}}}'
#   ... Forbidden: only dynamically provisioned pvc can be resized and the storageclass that provisions the pvc must support resize
kubectl get storageclass manual-expand                     # ALLOWVOLUMEEXPANSION false
kubectl patch storageclass manual-expand -p '{"allowVolumeExpansion":true}'
kubectl -n exercise-56 patch pvc data-pvc -p '{"spec":{"resources":{"requests":{"storage":"150Mi"}}}}'
kubectl -n exercise-56 get pvc data-pvc -o jsonpath='{.spec.resources.requests.storage} {.status.phase}{"\n"}'
kubectl -n exercise-56 get pod app                         # still Running
# Note: allowVolumeExpansion is one of the few StorageClass fields that can be changed afterwards.
# Note: a PVC can only grow. Shrinking is rejected.
