kubectl -n exercise-57 get deployment stream               # UP-TO-DATE 0
kubectl -n exercise-57 describe deployment stream | grep -iE 'paused|Progressing'
#   Progressing   Unknown   DeploymentPaused
kubectl -n exercise-57 get deployment stream -o jsonpath='{.spec.paused}{"\n"}'     # true
kubectl -n exercise-57 rollout resume deployment stream
kubectl -n exercise-57 rollout status deployment stream
kubectl -n exercise-57 get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image
# Note: while a Deployment is paused, changes to the Pod template are stored but no new ReplicaSet is created.
#       kubectl rollout pause / resume is meant for making several changes and rolling them out once.
