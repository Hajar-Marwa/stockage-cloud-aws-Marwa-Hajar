#!/bin/bash
# VM1 : extension à chaud après agrandissement du volume EBS dans la console AWS
# (EC2 > Volumes > Actions > Modify volume)
set -e
lsblk
pvresize /dev/xvdf
lvextend -l +100%FREE /dev/vg_storage/lv_data
resize2fs /dev/vg_storage/lv_data
df -h /srv/storage
lvs
