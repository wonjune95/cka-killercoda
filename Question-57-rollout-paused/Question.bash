# Question 57 - A rollout that does not start  (Troubleshooting | Easy | 5 min)
# 한글: 이미지를 바꿨는데 새 Pod가 뜨지 않는 Deployment의 원인을 찾아 롤아웃을 끝낸다.
#
# The team changed the image of Deployment stream in namespace exercise-57 to nginx:1.27, but
# the Pods still run the old image (kubectl get deployment shows UP-TO-DATE 0).
#
# 1. Find out why the new version is not rolled out
# 2. Fix it without deleting or recreating the Deployment
# 3. All 3 replicas must run nginx:1.27 and be Ready
