#!/bin/bash
# VM1 : LVM sur le volume EBS supplémentaire (xvdf), montage sur /srv/storage
# Usage : sudo ./setup_vm1_lvm.sh   (vérifier le nom du disque avec lsblk avant !)
set -e
DISK=/dev/xvdf
apt update && apt install -y lvm2
pvcreate $DISK
vgcreate vg_storage $DISK
lvcreate -n lv_data -l 100%FREE vg_storage
mkfs.ext4 /dev/vg_storage/lv_data
mkdir -p /srv/storage
mount /dev/vg_storage/lv_data /srv/storage
# Montage permanent par UUID
UUID=$(blkid -s UUID -o value /dev/vg_storage/lv_data)
echo "UUID=$UUID /srv/storage ext4 defaults,nofail 0 2" >> /etc/fstab
mount -a
pvs; vgs; lvs; df -h /srv/storage
