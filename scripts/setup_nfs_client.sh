#!/bin/bash
# VM3 : client NFS
# Usage : sudo ./setup_nfs_client.sh 172.31.57.134     (IP privée du serveur)
set -e
SERVER_IP=${1:?Usage: $0 <IP_privee_serveur>}
apt install -y nfs-common
getent group storage_users >/dev/null || groupadd -g 2000 storage_users
usermod -aG storage_users ubuntu
mkdir -p /mnt/shared
mount -t nfs ${SERVER_IP}:/srv/storage /mnt/shared
mount | grep shared
df -h /mnt/shared
# Se reconnecter (ou newgrp storage_users) pour activer le groupe avant d'écrire
