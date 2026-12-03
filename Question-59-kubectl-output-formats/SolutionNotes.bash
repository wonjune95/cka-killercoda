mkdir -p /root/lab59
echo 'kubectl get pods -A --sort-by=.metadata.creationTimestamp' > /root/lab59/pods-by-age.sh
echo 'kubectl get pods -n exercise-59 -o custom-columns=NAME:.metadata.name,IP:.status.podIP' > /root/lab59/pod-ips.sh
echo "kubectl get service redis-svc -n exercise-59 -o jsonpath='{.spec.ports[0].targetPort}'" > /root/lab59/target-port.sh
echo "kubectl get pod web-a -n exercise-59 -o jsonpath='{.metadata.labels.tier}'" > /root/lab59/label.sh
for f in /root/lab59/*.sh; do echo "== $f"; bash $f; echo; done
# Note: find the field path with  kubectl get pod web-a -n exercise-59 -o yaml  (or -o json), then write it as {.a.b.c}.
#       Lists: {.items[*].metadata.name}   one per line: {range .items[*]}{.metadata.name}{"\n"}{end}
#       --sort-by takes the same kind of path:  --sort-by=.status.podIP   --sort-by=.metadata.name
