# Question 58 - A Deployment without Pods  (Troubleshooting | Medium | 10 min)
# 한글: Deployment를 만들었는데 Pod가 하나도 생기지 않는다. 컨트롤 플레인에서 원인을 찾아 고친다.
#
# Deployment video-app in namespace exercise-58 wants 2 replicas, but no Pod is created at all
# (kubectl get deployment shows READY 0/2 and there is not even a Pending Pod).
#
# 1. Find out which control plane component is responsible and why it does not work
# 2. Fix it so that video-app gets its 2 Pods and both are Ready
#
# Do NOT keep backup copies inside /etc/kubernetes/manifests - kubelet runs every file there.
