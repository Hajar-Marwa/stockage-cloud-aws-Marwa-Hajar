# Procédure d'installation

Commandes à exécuter dans l'ordre. Les adresses IP sont celles de notre laboratoire : à adapter.

## 1. AWS

1. Démarrer le Learner Lab puis ouvrir la console EC2.
2. Créer 3 instances Ubuntu Server LTS (t2.micro) dans le même VPC et la même zone : `storage-primary` (VM1), `storage-secondary` (VM2), `storage-client` (VM3).
3. Security Groups :
   - `SG-SSH-ADMIN` : SSH (22) depuis une adresse d'administration en /32.
   - `SG-STORAGE-INTERNAL` : SSH (22), ICMP et NFS (2049) avec comme source le groupe lui-même.
   - Attacher les deux groupes aux 3 VM. Ne pas exposer NFS à Internet.
4. Créer 2 volumes EBS gp3 de 8 Gio dans la même zone que les instances et les attacher à VM1 et VM2 (`/dev/sdf`, vu comme `/dev/xvdf`).
5. Tester la connectivité : `ping -c 3 <IP_privée>` entre les VM.

## 2. Groupe et droits (VM1, VM2, VM3)

```bash
sudo groupadd -g 2000 storage_users
sudo usermod -aG storage_users ubuntu
```

Le même GID doit exister sur les 3 machines (NFS identifie les utilisateurs par leurs numéros).

## 3. Stockage

- VM2 : `sudo scripts/setup_vm2_ebs.sh`
- VM1 : `sudo scripts/setup_vm1_lvm.sh`
- Vérifier avec `lsblk -f` et `df -h`.

## 4. NFS

- VM1 : `sudo scripts/setup_nfs_server.sh 172.31.53.110`
- VM3 : `sudo scripts/setup_nfs_client.sh 172.31.57.134`
- Test : se reconnecter, puis écrire un fichier dans `/mnt/shared` depuis VM3 et le retrouver dans `/srv/storage` sur VM1.

## 5. Synchronisation

Sur VM1 (clé dédiée, sans mot de passe) :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_sync -N ""
cat ~/.ssh/id_sync.pub        # clé PUBLIQUE seulement
```

Sur VM2 : `sudo scripts/setup_vm2_sync_target.sh`, puis ajouter la clé publique dans `~/.ssh/authorized_keys`.

Test depuis VM1 :

```bash
ssh -i ~/.ssh/id_sync ubuntu@172.31.50.18 hostname
mkdir -p ~/scripts && cp scripts/sync_vm2.sh ~/scripts/ && chmod +x ~/scripts/sync_vm2.sh
~/scripts/sync_vm2.sh && cat ~/sync.log
(crontab -l 2>/dev/null; echo "*/2 * * * * /home/ubuntu/scripts/sync_vm2.sh") | crontab -
```

Contrôle d'intégrité : lancer `sudo scripts/check_integrity.sh` sur VM1 et VM2 et comparer les empreintes.

## 6. Reprise après panne

1. VM2 : `sudo scripts/setup_nfs_server.sh 172.31.53.110`
2. Créer des fichiers depuis VM3, lancer la synchronisation, noter l'heure.
3. Simuler la panne sur VM1 : `sudo systemctl stop nfs-kernel-server`
4. Sur VM3 : `sudo scripts/failover_vm3.sh 172.31.50.18`
5. Vérifier les fichiers, puis calculer le RPO et le RTO.

## 7. Extension du stockage (VM1)

Agrandir le volume dans la console AWS (Modify volume), puis : `sudo scripts/extend_lvm_vm1.sh`

## 8. Tests de sécurité

- Accès autorisé : écriture depuis VM3 (membre de `storage_users`).
- Accès refusé : `sudo -u nobody ls /mnt/shared` sur VM3.
- Machine non autorisée : `sudo mount -t nfs 172.31.57.134:/srv/storage /mnt/test` depuis VM2 (refusé).
- Services réseau : `sudo ss -tuln` sur VM1.
- Persistance : `sudo reboot` sur VM1 et VM2, puis `df -h` et `crontab -l`.
