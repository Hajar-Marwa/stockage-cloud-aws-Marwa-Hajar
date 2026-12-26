# Infrastructure de stockage Cloud sécurisée et hautement disponible

**Licence 3LIA – Université Mundiapolis – Projet 1 : Gestion de stockage de données et Data Centers**
Binôme : Hajar et Marwa – Plateforme : AWS Academy Learner Lab – Système : Ubuntu Server LTS

## Objectif

Déployer sur AWS trois machines virtuelles EC2 qui offrent un stockage partagé (NFS), extensible (LVM sur EBS), copié sur un serveur secondaire (rsync + Cron) et récupérable après la panne du serveur principal, avec des accès sécurisés.

![Architecture](docs/architecture.png)

| Machine | Nom EC2 | IP privée | Rôle |
|---|---|---|---|
| VM1 | storage-primary | 172.31.57.134 | Serveur principal : NFS, LVM, EBS 10 Gio |
| VM2 | storage-secondary | 172.31.50.18 | Serveur secondaire : copie rsync, NFS de secours, EBS 8 Gio |
| VM3 | storage-client | 172.31.53.110 | Client NFS : tests de lecture, d'écriture et de reprise |

Les adresses sont celles de notre laboratoire ; elles changent d'un Learner Lab à l'autre.

## Contenu du dépôt

| Fichier | Rôle |
|---|---|
| `scripts/setup_vm2_ebs.sh` | VM2 : formatage ext4 du volume EBS, montage, fstab |
| `scripts/setup_vm1_lvm.sh` | VM1 : LVM (vg_storage / lv_data), montage, fstab |
| `scripts/extend_lvm_vm1.sh` | VM1 : extension à chaud après agrandissement de l'EBS |
| `scripts/setup_nfs_server.sh` | VM1 et VM2 : serveur NFS limité à VM3 |
| `scripts/setup_nfs_client.sh` | VM3 : client NFS |
| `scripts/setup_vm2_sync_target.sh` | VM2 : préparation de la réception rsync |
| `scripts/sync_vm2.sh` | VM1 : synchronisation vers VM2 avec journal |
| `scripts/failover_vm3.sh` | VM3 : constat de la panne et bascule vers VM2 |
| `scripts/check_integrity.sh` | Empreintes SHA-256 à comparer entre VM1 et VM2 |
| `config/` | Exemples de `exports`, `fstab` et `crontab` |
| `docs/INSTALLATION.md` | Procédure complète, dans l'ordre |

## Ordre d'installation (résumé)

1. Créer les 3 instances EC2 et les Security Groups (voir `docs/INSTALLATION.md`).
2. VM2 : `sudo scripts/setup_vm2_ebs.sh`
3. VM1 : `sudo scripts/setup_vm1_lvm.sh`
4. VM1 : `sudo scripts/setup_nfs_server.sh 172.31.53.110` ; VM3 : `sudo scripts/setup_nfs_client.sh 172.31.57.134`
5. VM2 : `sudo scripts/setup_vm2_sync_target.sh`, puis clé SSH de synchronisation (voir l'installation).
6. VM1 : installer `scripts/sync_vm2.sh` dans `~/scripts/` et ajouter la ligne Cron de `config/crontab.example`.
7. VM2 : `sudo scripts/setup_nfs_server.sh 172.31.53.110` (serveur de secours).

## Résultats mesurés (panne simulée de VM1)

| Mesure | Objectif | Résultat |
|---|---|---|
| RPO (âge de la dernière copie) | 2 min | 1 min 01 s |
| RTO (panne jusqu'au retour des données) | 10 min | 5 min 39 s |
| Détection (constat manuel) | – | 3 min 02 s |
| Fichiers absents après la bascule | 0 | 0 |

Les 8 scénarios de validation (T1 à T8) ont été réalisés avec succès.

## Sécurité

- NFS n'est jamais exposé à Internet : le Security Group `SG-STORAGE-INTERNAL` n'autorise SSH, ICMP et NFS (2049) que depuis ses propres membres.
- SSH d'administration limité à une adresse unique (`SG-SSH-ADMIN`).
- Export NFS limité à VM3, avec `root_squash`.
- Dossier partagé en `2770`, groupe `storage_users` (GID 2000).
- Clé SSH de synchronisation dédiée, sans mot de passe.

**Aucune clé privée ni identifiant n'est publié dans ce dépôt** (voir `.gitignore`).

## Limites connues

- La synchronisation est à sens unique et n'utilise pas `--delete` : un fichier supprimé sur VM1 reste sur VM2.
- La bascule est manuelle ; une bascule automatique serait une amélioration (supervision, IP flottante).
- Le groupe `launch-wizard-3` autorise SSH depuis `0.0.0.0/0` pour la connexion par navigateur ; il faut le restreindre à la plage EC2 Instance Connect de la région.
- Le service rpcbind (port 111) écoute mais n'est pas ouvert dans les Security Groups ; il pourrait être désactivé.
