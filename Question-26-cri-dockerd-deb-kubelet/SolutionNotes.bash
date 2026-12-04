ssh node01
dpkg -i /root/cri-dockerd.deb             # needs docker: apt-get install -y docker.io if it complains
modprobe overlay && modprobe br_netfilter && modprobe nf_conntrack
printf "overlay\nbr_netfilter\nnf_conntrack\n" > /etc/modules-load.d/k8s.conf
cat <<'EOF' > /etc/sysctl.d/kube.conf
net.bridge.bridge-nf-call-iptables = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.ip_forward = 1
net.netfilter.nf_conntrack_max = 131072
EOF
sysctl --system
sysctl net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.ipv4.ip_forward net.netfilter.nf_conntrack_max
systemctl enable --now cri-docker.socket cri-docker.service
systemctl status cri-docker --no-pager
ls -la /run/cri-dockerd.sock

# switch the kubelet. Find where the runtime endpoint is set: kubeadm v1.37 keeps it in the kubelet config
# (containerRuntimeEndpoint), older kubeadm as a flag in kubeadm-flags.env
grep -s -i 'runtime-\?endpoint' /var/lib/kubelet/config.yaml /var/lib/kubelet/instance-config.yaml /var/lib/kubelet/kubeadm-flags.env
systemctl stop kubelet
crictl --runtime-endpoint unix:///run/containerd/containerd.sock rmp -fa   # stop old containerd pods (avoid port clashes)
sed -i 's#^containerRuntimeEndpoint:.*#containerRuntimeEndpoint: unix:///run/cri-dockerd.sock#' /var/lib/kubelet/config.yaml /var/lib/kubelet/instance-config.yaml   # kubeadm v1.37
sed -i 's#--container-runtime-endpoint=[^ "]*#--container-runtime-endpoint=unix:///run/cri-dockerd.sock#' /var/lib/kubelet/kubeadm-flags.env   # older kubeadm
grep -s -i 'runtime-\?endpoint' /var/lib/kubelet/config.yaml /var/lib/kubelet/instance-config.yaml /var/lib/kubelet/kubeadm-flags.env
systemctl daemon-reload && systemctl restart kubelet
exit
kubectl get nodes -o wide                  # node01 Ready, CONTAINER-RUNTIME docker://...
# If pods on node01 get no IP: add --network-plugin=cni to ExecStart in
# /lib/systemd/system/cri-docker.service, then daemon-reload + restart cri-docker.
