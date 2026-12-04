#!/bin/bash
# Killercoda 대신 내 VM 두 대(Ubuntu 22.04/24.04, 컨트롤 플레인 + 워커)에 kubeadm 클러스터를 만들어 연습하기
#   ./vm.sh up      두 VM에 containerd + kubeadm 클러스터 설치 (약 5분). 다시 실행하면 지우고 새로 만든다 = 새 세션
#   ./vm.sh sh      컨트롤 플레인에 root로 접속 - 여기서 ./lab.sh, ./mock.sh 를 실행
# 접속 정보는 .vm.env 에 적는다 (git에 올라가지 않음):
#   CP=<컨트롤 플레인 IP>  W=<워커 IP>  PORT=22  KEY=~/.ssh/id_ed25519  SSHUSER=ubuntu   (SSHUSER는 비밀번호 없이 sudo 가능해야 함)
# 두 VM 사이에 TCP·UDP가 모두 열려 있어야 한다 (Pod 네트워크가 VXLAN = UDP 4789).
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -f "$ROOT/.vm.env" ] || { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; echo; echo ".vm.env 가 없습니다."; exit 1; }
. "$ROOT/.vm.env"; PORT=${PORT:-22}; SSHUSER=${SSHUSER:-ubuntu}
V=1.37.0                 # 설치할 Kubernetes 버전 (CKA 시험 버전). 9번 랩은 여기서 같은 마이너의 최신 패치로 올린다
CALICO=v3.31.2; LPP=v0.0.32; PODCIDR=192.168.0.0/16; REPO=/root/cka-killercoda
SOCK=unix:///run/containerd/containerd.sock
S="ssh -i $KEY -p $PORT -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new"
on(){ local h=$1; shift; $S "$SSHUSER@$h" "sudo bash -c $(printf '%q' "$*")"; }   # on <ip> "<root로 실행할 명령>"

# 두 노드 공통: 이전 클러스터·랩 흔적 제거 -> containerd, kubeadm/kubelet/kubectl $V 설치
node(){ cat <<EOF
set -e; export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1
if command -v kubeadm >/dev/null; then kubeadm reset -f --cri-socket $SOCK >/dev/null 2>&1 || true; fi
# cri-dockerd 랩(18, 26)이 설치한 docker/cri-dockerd 제거. 소켓 파일과 failed 유닛이 남으면 다음 docker 설치가 실패한다
for u in docker.socket cri-docker.socket docker.service cri-docker.service; do systemctl disable --now \$u >/dev/null 2>&1 || true; systemctl stop \$u >/dev/null 2>&1 || true; done
for p in docker.io cri-dockerd; do dpkg -s \$p >/dev/null 2>&1 && apt-get purge -y -qq \$p >/dev/null 2>&1; done   # 한 번에 주면 없는 패키지 하나 때문에 전부 실패한다
rm -rf /run/docker.sock /run/cri-dockerd.sock /root/cri-dockerd* /usr/local/bin/cri-dockerd /etc/systemd/system/cri-docker.service /etc/systemd/system/cri-docker.socket
systemctl daemon-reload; systemctl reset-failed
rm -rf /etc/cni/net.d /var/lib/cni /var/lib/calico /root/.kube /root/.cka-lab /var/lib/etcd-restore /etc/default/kubelet /opt/local-path-provisioner
rm -f /etc/apt/sources.list.d/kubernetes-cka-lab.list /etc/apt/sources.list.d/kubernetes-mock3-prev.list /etc/sysctl.d/99-kubernetes-cri.conf /etc/sysctl.d/kube.conf
ip link delete vxlan.calico 2>/dev/null || true
iptables -F; iptables -t nat -F; iptables -t mangle -F; iptables -X 2>/dev/null || true
swapoff -a; sed -i '/\sswap\s/ s/^[^#]/#&/' /etc/fstab
printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/k8s.conf; modprobe overlay; modprobe br_netfilter
printf 'net.bridge.bridge-nf-call-iptables=1\nnet.bridge.bridge-nf-call-ip6tables=1\nnet.ipv4.ip_forward=1\n' > /etc/sysctl.d/k8s.conf; sysctl -q --system
grep -q ' $CPN\$' /etc/hosts || echo '$CP $CPN' >> /etc/hosts
grep -q ' $WN\$' /etc/hosts || echo '$W $WN node01' >> /etc/hosts
apt-get update -qq
apt-get install -y -qq containerd curl wget gpg apt-transport-https ca-certificates openssl jq git vim bash-completion dnsutils >/dev/null
mkdir -p /etc/containerd /etc/apt/keyrings
containerd config default | sed 's/SystemdCgroup = false/SystemdCgroup = true/' > /etc/containerd/config.toml
grep -q 'SystemdCgroup = true' /etc/containerd/config.toml
systemctl restart containerd; systemctl enable -q containerd
echo 'runtime-endpoint: $SOCK' > /etc/crictl.yaml
curl -fsSL https://pkgs.k8s.io/core:/stable:/v${V%.*}/deb/Release.key | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${V%.*}/deb/ /' > /etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
apt-mark unhold kubelet kubeadm kubectl >/dev/null 2>&1 || true
apt-get install -y -qq --allow-downgrades --allow-change-held-packages kubelet=$V-1.1 kubeadm=$V-1.1 kubectl=$V-1.1 cri-tools >/dev/null
apt-mark hold kubelet kubeadm kubectl >/dev/null
EOF
}

case "${1:-}" in
  up)
    CPN=$(on "$CP" hostname) && WN=$(on "$W" hostname) || { echo "VM에 접속할 수 없습니다 (.vm.env 확인)"; exit 1; }
    for h in "$CP" "$W"; do echo "==> $h: 패키지 설치 (containerd, kubeadm $V)"; on "$h" "$(node)" || { echo "$h 설치 실패"; exit 1; }; done
    echo "==> $CPN: kubeadm init"
    on "$CP" "set -e
      kubeadm init --kubernetes-version v$V --pod-network-cidr $PODCIDR --apiserver-advertise-address $CP --cri-socket $SOCK >/root/kubeadm-init.log 2>&1 || { tail -20 /root/kubeadm-init.log; exit 1; }
      mkdir -p /root/.kube /root/.ssh; cp /etc/kubernetes/admin.conf /root/.kube/config
      kubectl taint nodes --all node-role.kubernetes.io/control-plane- >/dev/null
      curl -fsSL https://raw.githubusercontent.com/projectcalico/calico/$CALICO/manifests/calico-vxlan.yaml | sed '/CALICO_IPV4POOL_VXLAN/{n;s/CrossSubnet/Always/}' | kubectl apply -f - >/dev/null
      # Killercoda·kind처럼 기본 StorageClass를 둔다 (없으면 storageClassName 없는 PVC가 Pending)
      kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/$LPP/deploy/local-path-storage.yaml >/dev/null
      kubectl annotate sc local-path storageclass.kubernetes.io/is-default-class=true >/dev/null
      [ -f /root/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/id_ed25519
      printf 'Host node01 $WN $W\n  HostName $W\n  Port $PORT\n  User $SSHUSER\n  StrictHostKeyChecking no\n  UserKnownHostsFile /dev/null\n  LogLevel ERROR\n' > /root/.ssh/config
      grep -q __start_kubectl /root/.bashrc || printf 'source /usr/share/bash-completion/bash_completion\nsource <(kubectl completion bash)\nalias k=kubectl\ncomplete -o default -F __start_kubectl k\n' >> /root/.bashrc" || exit 1
    echo "==> $WN: kubeadm join, ssh ($CPN -> $WN)"
    PUB=$(on "$CP" "cat /root/.ssh/id_ed25519.pub"); JOIN=$(on "$CP" "kubeadm token create --print-join-command")
    # 워커는 root 로그인을 막아 두는 경우가 많아서(PermitRootLogin no) $SSHUSER 로 들어가 sudo 로 root 가 되게 한다:
    # 컨트롤 플레인의 'ssh node01' = 워커의 root 셸, 'ssh node01 <명령>' = root 로 실행
    AK=$(printf '%s\n' 'command="exec sudo -H bash -c \"cd /root; ${SSH_ORIGINAL_COMMAND:-exec bash -l}\"" '"$PUB" | base64 -w0)
    on "$W" "set -e; F=~$SSHUSER/.ssh/authorized_keys; grep -qF '$(echo "$PUB" | cut -d' ' -f2)' \$F || echo $AK | base64 -d >> \$F
      $JOIN --cri-socket $SOCK >/root/kubeadm-join.log 2>&1 || { tail -20 /root/kubeadm-join.log; exit 1; }" || exit 1
    [ "$(on "$CP" "ssh node01 id -u")" = 0 ] || { echo "$CPN 에서 $WN 으로 ssh(root)가 안 됩니다"; exit 1; }
    echo "==> 노드와 Pod 네트워크가 준비될 때까지 대기"
    on "$CP" "kubectl wait --for=condition=Ready node --all --timeout=300s >/dev/null; kubectl -n kube-system rollout status ds/calico-node --timeout=300s >/dev/null; kubectl -n local-path-storage rollout status deploy/local-path-provisioner --timeout=300s >/dev/null; kubectl get nodes -o wide"
    echo; echo "준비 끝. 접속: ./vm.sh sh" ;;
  sh)
    tar -C "$ROOT" --exclude=.kind --exclude=.vm.env -cf - . | $S "$SSHUSER@$CP" "sudo mkdir -p $REPO && sudo tar -C $REPO --no-same-owner -xf -" || exit 1   # 호스트에서 고친 내용을 매번 반영
    $S -t "$SSHUSER@$CP" "sudo -H bash -c 'cd $REPO && exec bash'" ;;
  *) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
