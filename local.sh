#!/bin/bash
# Killercoda 없이 이 서버에서 연습하기: kind로 Killercoda와 같은 모양의 2노드 클러스터를 띄운다 (docker, kind 필요)
#   ./local.sh up      클러스터 생성 (1~2분, 처음에는 이미지 내려받느라 더 걸림)
#   ./local.sh sh      컨트롤 플레인에 root로 접속 - 여기서 ./lab.sh, ./mock.sh 를 실행
#   ./local.sh down    클러스터 삭제 (새 세션이 필요하면 down 뒤 up)
# 호스트의 ~/.kube/config 는 건드리지 않는다 (kubeconfig는 .kind/ 아래에만 쓴다).
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
C=cka; CP=$C-control-plane; W=$C-worker; K="$ROOT/.kind/kubeconfig"; REPO=/root/cka-killercoda
exists(){ kind get clusters 2>/dev/null | grep -qx "$C"; }

case "${1:-}" in
  up)
    exists && { echo "이미 떠 있습니다. 접속: ./local.sh sh"; exit 0; }
    [ -n "$(kind get clusters 2>/dev/null)" ] && echo "주의: 다른 kind 클러스터가 있습니다. inotify 한도(fs.inotify.max_user_instances) 때문에 kubelet이 안 뜰 수 있습니다."
    mkdir -p "$ROOT/.kind"
    printf 'kind: Cluster\napiVersion: kind.x-k8s.io/v1alpha4\nnodes:\n- role: control-plane\n- role: worker\n' \
      | kind create cluster --name "$C" --config - --kubeconfig "$K" --wait 180s || exit 1
    echo "노드 준비 중 (ssh, 도구 설치) ..."
    docker exec "$W" bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq >/dev/null && apt-get install -y -qq openssh-server curl wget openssl >/dev/null 2>&1
      mkdir -p /root/.ssh; systemctl enable --now ssh >/dev/null 2>&1' || { echo "워커 준비 실패"; exit 1; }
    docker exec "$CP" bash -c 'export DEBIAN_FRONTEND=noninteractive
      apt-get update -qq >/dev/null && apt-get install -y -qq openssh-client curl wget openssl jq git dnsutils iptables gnupg vim bash-completion >/dev/null 2>&1 || exit 1
      mkdir -p /root/.ssh /root/.kube; cp /etc/kubernetes/admin.conf /root/.kube/config
      [ -f /root/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N "" -f /root/.ssh/id_ed25519
      printf "Host *\n  StrictHostKeyChecking no\n  LogLevel ERROR\nHost node01\n  HostName '"$W"'\n" > /root/.ssh/config
      printf "source /usr/share/bash-completion/bash_completion\nsource <(kubectl completion bash)\nalias k=kubectl\ncomplete -o default -F __start_kubectl k\n" >> /root/.bashrc
      kubectl taint nodes --all node-role.kubernetes.io/control-plane- >/dev/null 2>&1; true' || { echo "컨트롤 플레인 준비 실패"; exit 1; }
    docker exec "$CP" cat /root/.ssh/id_ed25519.pub | docker exec -i "$W" bash -c 'cat >> /root/.ssh/authorized_keys; chmod 600 /root/.ssh/authorized_keys'
    docker exec "$CP" ssh -o ConnectTimeout=5 node01 true || { echo "워커로 ssh가 안 됩니다"; exit 1; }
    docker exec "$CP" kubectl get nodes
    echo; echo "준비 끝. 접속: ./local.sh sh" ;;
  sh)
    exists || { echo "클러스터가 없습니다. 먼저: ./local.sh up"; exit 1; }
    docker exec "$CP" mkdir -p $REPO && docker cp -q "$ROOT/." "$CP:$REPO/" || exit 1   # 호스트에서 고친 내용을 매번 반영
    echo "컨트롤 플레인 = $CP, 워커 = $W (문제의 node01, 'ssh node01' 가능). 나가기: exit"
    docker exec -it -e LANG=C.UTF-8 -w $REPO "$CP" bash ;;
  down)
    kind delete cluster --name "$C" --kubeconfig "$K" ;;
  *) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
