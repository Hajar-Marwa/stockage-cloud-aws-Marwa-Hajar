#!/bin/bash
# VM2 : formatage ext4 du volume EBS et montage sur /srv/storage
# Usage : sudo ./setup_vm2_ebs.sh   (vérifier le nom du disque avec lsblk avant !)
set -e
DISK=/dev/xvdf
mkfs.ext4 $DISK
mkdir -p /srv/storage
mount $DISK /srv/storage
UUID=$(blkid -s UUID -o value $DISK)
echo "UUID=$UUID /srv/storage ext4 defaults,nofail 0 2" >> /etc/fstab
mount -a
lsblk -f; df -h /srv/storage
