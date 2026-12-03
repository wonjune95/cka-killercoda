# Question 59 - kubectl output: sort-by, custom-columns, jsonpath  (Cluster Architecture | Easy | 10 min)
# 한글: kubectl 출력을 정렬·가공하는 명령을 스크립트 파일에 적는다. (명령 자체가 답인 유형)
#
# Namespace exercise-59 contains the Pods web-a, web-b and db and the Service redis-svc.
# Write each answer as a bash script that contains one kubectl command. Use the full command
# name kubectl, not an alias.
#
# 1. /root/lab59/pods-by-age.sh  lists the Pods of ALL namespaces sorted by creation time
#    (oldest first)
# 2. /root/lab59/pod-ips.sh      lists the Pods of namespace exercise-59 with exactly two columns,
#    with the headers NAME and IP (Pod name and Pod IP)
# 3. /root/lab59/target-port.sh  prints only the targetPort of Service redis-svc, using jsonpath
# 4. /root/lab59/label.sh        prints only the value of the label tier of Pod web-a, using jsonpath
