# Question 56 - Expand a PersistentVolumeClaim  (Storage | Medium | 10 min)
# 한글: 사용 중인 PVC의 요청 용량을 늘린다. StorageClass가 확장을 허용하지 않아 먼저 허용해야 한다.
#
# Namespace exercise-56 runs the Pod app, which uses the PersistentVolumeClaim data-pvc
# (StorageClass manual-expand, currently requesting 50Mi).
#
# 1. Change data-pvc so that it requests 150Mi of storage
# 2. Do NOT delete or recreate the PVC, the PV or the Pod - the Pod must keep running and the PVC
#    must stay Bound
#
# The API server rejects the change at first - find out why and fix that too.
