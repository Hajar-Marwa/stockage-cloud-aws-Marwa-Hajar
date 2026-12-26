#!/bin/bash
# VM1 et VM2 : serveur NFS limité à la machine cliente
# Usage : sudo ./setup_nfs_server.sh 172.31.53.110      (IP privée de VM3)
set -e
CLIENT_IP=${1:?Usage: $0 <IP_privee_client>}
apt install -y nfs-kernel-server
getent group storage_users >/dev/null || groupadd -g 2000 storage_users
usermod -aG storage_users ubuntu
chown root:storage_users /srv/storage
chmod 2770 /srv/storage
echo "/srv/storage ${CLIENT_IP}(rw,sync,root_squash,no_subtree_check)" >> /etc/exports
exportfs -ra
exportfs -v
systemctl status nfs-kernel-server --no-pager
