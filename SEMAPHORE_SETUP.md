# 		🛠️ Configurazione di SemaphoreUI

## Passo 1: Repository & Credenziali
- Clona `my-golden-repo` in SemaphoreUI.
- Crea una **SSH Key** con la chiave privata per accedere agli host.
- Crea un **Environment Group** `k3s-secrets` con:
  - `vault_k3s_token`: token segreto per k3s
- Crea un **Environment Group** `backup-secrets` con:
  - `vault_restit_password`
  - `vault_restit_repo`
  - (eventuali credenziali S3)

## Passo 2: Inventario
- Crea un **Inventory** basato su file: `inventory/inventory.ini`
- Associa la chiave SSH.

## Passo 3: Task Templates

| Nome | Playbook | Inventario | Vault | Note |
|------|----------|-----------|-------|------|
| `01 - Build Cluster` | `playbooks/bootstrap_k3s.yml` | `inventory.ini` | `k3s-secrets` | Prima esecuzione |
| `02 - Deploy Apps` | `playbooks/deploy_k8s_apps.yml` | `localhost` | — | GitOps continuo |
| `99 - Backup` | `playbooks/backup_data.yml` | `inventory.ini` | `backup-secrets` | Schedulato |

> **Kubeconfig**: dopo il bootstrap, scarica `output/kubeconfig_*.yaml` e caricalo manualmente in Semaphore o salvalo in un volume persistente.