#!/bin/bash
# VM1 et VM2 : empreintes SHA-256 à comparer entre les deux serveurs
# Usage : sudo ./check_integrity.sh
find /srv/storage -maxdepth 1 -type f -exec sha256sum {} \; | sort -k2
