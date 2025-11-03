# 		🛡️ Disaster Recovery – Procedura Completa

> **Obiettivo**: Ricostruire l’intero sistema da zero dopo la perdita totale degli host.

## 		⚠️ Prerequisiti
- Nuovi host con OS base (es. Ubuntu 22.04)
- Accesso SSH per utente `deployer`
- Vault con: `vault_k3s_token`, `vault_restit_password`, chiavi S3/SSH
- Repository `my-golden-repo` aggiornato

## 		🔁 Passo 1: Ricostruisci l’infrastruttura
1. Aggiorna `inventory/inventory.ini` con i nuovi IP (se necessario).
2. In SemaphoreUI, esegui **01 - Build Cluster**.
3. Verifica che k3s sia attivo (`systemctl status k3s` sul server).
4. Scarica il nuovo `kubeconfig` da `output/` e salvalo.

## 		🗃️ Passo 2: Ripristina i dati
1. Sui nodi con volumi persistenti, installa Restic manualmente o con un task.
2. Esegui il ripristino:
   ```sh
   restic restore latest \
     --repo="$vault_restit_repo" \
     --password-stdin \
     --target /mnt/data
   ```
   (inserisci la password da `vault_restit_password`)
3. Verifica che i dati siano presenti.

> **Nota**: Se usi PVC Kubernetes, assicurati che i dati siano ripristinati **prima** del deploy.

## 		🚀 Passo 3: Deploy delle applicazioni
1. In SemaphoreUI, esegui **02 - Deploy Applications**.
2. Verifica:
   - `kubectl get pods` → tutti `Running`
   - `https://tuo-dominio.it` → certificato valido (Let’s Encrypt)
   - Applicazioni → accedono ai dati ripristinati

## 		✅ Test finale
- Simula un riavvio del nodo
- Verifica che i servizi tornino automaticamente
- Conferma che il backup notturno funzioni

> Il sistema è ora **completamente ricostruito** tramite IaC.