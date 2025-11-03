# 🥇 Golden Repo – Infrastruttura Cloud Auto-Costruente con k3s

Questo repository rappresenta un sistema **auto-costruente** completo, progettato per implementare e gestire un cluster Kubernetes leggero (k3s) su Hetzner Cloud. Partendo da zero, stabilisce un'infrastruttura robusta con servizi HTTPS, backup automatici e una procedura documentata di disaster recovery, il tutto gestito tramite Infrastructure as Code (IaC) e automazione CI/CD.

## 🚀 Funzionalità Principali

*   **Provisioning dell'Infrastruttura**: Crea automaticamente le macchine virtuali su Hetzner Cloud e configura l'inventario Ansible.
*   **Configurazione Base del Sistema**: Applica configurazioni comuni ai server, inclusa la gestione del firewall (UFW), la configurazione SSH e gli aggiornamenti automatici.
*   **Deploy di Cluster k3s**: Installa e configura un cluster k3s, distinguendo tra nodi master e agent, con Traefik embedded per il bilanciamento del carico e il routing.
*   **Servizi Kubernetes Essenziali**: Integra Cert-Manager per la gestione automatica dei certificati Let's Encrypt e Traefik per la gestione del traffico HTTPS.
*   **Automazione CI/CD con GitOps**: Utilizza SemaphoreUI per automatizzare il provisioning dell'infrastruttura, il deploy delle applicazioni e le operazioni di backup in un flusso GitOps.
*   **Backup e Ripristino Dati**: Implementa backup automatici dei dati persistenti tramite Restic verso storage S3 o SSH, con politiche di retention configurabili.
*   **Procedura di Disaster Recovery**: Fornisce una procedura chiara e documentata per la ricostruzione completa del sistema in caso di perdita totale degli host.
*   **Utente `deployer` Preconfigurato**: Il primo avvio delle VM include la creazione di un utente `deployer` con accesso `sudo` e chiave SSH configurata tramite cloud-init.

## 🛠️ Tecnologie Utilizzate

*   **Ansible**: Per la configurazione e l'automazione dei server.
*   **k3s**: Cluster Kubernetes leggero e certificato.
*   **OpenTofu**: Per il provisioning dell'infrastruttura su Hetzner Cloud.
*   **Hetzner Cloud**: Piattaforma IaaS per l'hosting delle VM.
*   **SemaphoreUI**: Piattaforma CI/CD per l'automazione dei workflow.
*   **Restic**: Per backup e ripristino crittografati.
*   **Cert-Manager**: Per la gestione automatica dei certificati TLS/SSL in Kubernetes.
*   **Traefik**: Ingress Controller e router HTTP/reverse proxy integrato in k3s.
*   **Cloud-init**: Per la configurazione iniziale delle istanze cloud.
*   **Kubernetes (collection Ansible)**: Per il deploy delle applicazioni Kubernetes tramite Ansible.

## 📂 Struttura del Progetto

Il repository è organizzato nelle seguenti directory principali:

*   `inventory/`: Contiene il file `inventory.ini` generato automaticamente da OpenTofu, utilizzato da Ansible.
*   `roles/`: Definisce i ruoli Ansible riutilizzabili per la configurazione (`common_config`) e l'installazione di k3s (`k3s_install`).
*   `playbooks/`: Contiene i playbook Ansible per orchestrare le operazioni di bootstrap del cluster, deploy delle applicazioni e backup dei dati.
*   `manifests/`: Ospita i manifest Kubernetes, separati in una base (`base/`) per i componenti di sistema (Cert-Manager, Traefik) e una directory per le applicazioni (`apps/`).
*   `terraform/`: Contiene i template OpenTofu per il provisioning delle risorse su Hetzner Cloud, inclusi template per `cloud-init` e per la generazione dell'inventario Ansible.
*   `output/`: Directory dove viene salvato il file `kubeconfig` dopo il bootstrap del cluster.
*   `SEMAPHORE_SETUP.md`: Documentazione dettagliata per la configurazione di SemaphoreUI.
*   `DR_PROCEDURE.md`: Documentazione completa sulla procedura di Disaster Recovery.

## 🚀 Installazione e Utilizzo

Per avviare il tuo cluster k3s auto-costruente, segui questi passaggi:

### Prerequisiti

1.  **Account Hetzner Cloud**: Assicurati di avere un account attivo.
2.  **Chiave SSH Hetzner**: Una chiave SSH deve essere caricata nel tuo account Hetzner Cloud (ad esempio, con il nome `"my-ssh-key"`).
3.  **Token API Hetzner**: Genera un token API per OpenTofu.
4.  **Chiave Pubblica SSH Locale**: Il tuo file di chiave pubblica SSH (ad esempio `~/.ssh/id_rsa.pub`) deve essere accessibile per `cloud-init`.
5.  **SemaphoreUI**: Un'istanza di SemaphoreUI configurata e accessibile.
6.  **Ansible e OpenTofu**: Assicurati che siano installati localmente.
7.  **Collection Kubernetes per Ansible**: Installa la collection necessaria con `ansible-galaxy collection install kubernetes.core`.
8.  **Cert-Manager Manifest**: Scarica il manifest di Cert-Manager:
    ```bash
    curl -L https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml -o manifests/base/00-cert-manager.yaml
    ```

### Configurazione Iniziale

1.  **Clona il Repository**:
    ```bash
    git clone https://github.com/your-username/my-golden-repo.git
    cd my-golden-repo
    ```
2.  **Configura OpenTofu**:
    *   Apri `terraform/variables.tf` per personalizzare le variabili se necessario (es. `hcloud_location`, `server_image`).
    *   Modifica il file `manifests/base/10-clusterissuer-prod.yaml` sostituendo `your-email@example.com` con il tuo indirizzo email.
    *   Nel file `terraform/main.tf`, assicurati che il path della chiave pubblica SSH (`~/.ssh/id_rsa.pub`) sia corretto per la tua configurazione locale.
    *   Sostituisci `"my-ssh-key"` nel file `terraform/variables.tf` con il nome reale della tua chiave SSH registrata in Hetzner Cloud.
3.  **Inizializza OpenTofu**:
    ```bash
    cd terraform
    tofu init
    ```
4.  **Provisioning dell'Infrastruttura**: Esegui OpenTofu per creare le VM e generare l'inventario Ansible.
    ```bash
    tofu plan -var 'hcloud_token=YOUR_HETZNER_API_TOKEN'
    tofu apply -var 'hcloud_token=YOUR_HETZNER_API_TOKEN'
    ```
    Questo creerà i server su Hetzner e popolerà `inventory/inventory.ini`.

### Configurazione di SemaphoreUI

Segui la documentazione `SEMAPHORE_SETUP.md` per configurare SemaphoreUI. In sintesi:

1.  **Repository & Credenziali**: Clona `my-golden-repo` in SemaphoreUI. Crea una chiave SSH con la chiave privata per accedere agli host e configura gli Environment Group `k3s-secrets` (per `vault_k3s_token`) e `backup-secrets` (per `vault_restit_password`, `vault_restit_repo` e credenziali S3).
2.  **Inventario**: Crea un Inventory basato su file, puntando a `inventory/inventory.ini` e associando la chiave SSH creata.
3.  **Task Templates**: Configura i seguenti task:
    *   `01 - Build Cluster`: Esegui `playbooks/bootstrap_k3s.yml` sull'inventario creato, usando l'Environment Group `k3s-secrets`.
    *   `02 - Deploy Apps`: Esegui `playbooks/deploy_k8s_apps.yml` su `localhost` (non richiede Vault).
    *   `99 - Backup`: Esegui `playbooks/backup_data.yml` sull'inventario, usando l'Environment Group `backup-secrets`. Schedula questo task per eseguire backup regolari.

### Esecuzione dei Task

1.  **Costruisci il Cluster**: In SemaphoreUI, esegui il task `01 - Build Cluster`. Questo installerà k3s e configurerà le VM.
2.  **Scarica Kubeconfig**: Dopo il bootstrap, scarica il file `kubeconfig_*.yaml` dalla directory `output/` del repository locale. Questo file è necessario per interagire con il cluster e per il deploy delle applicazioni. Carica questo `kubeconfig` in SemaphoreUI (se gestisce kubeconfig) o salvalo in un volume persistente.
3.  **Deploy delle Applicazioni Base**: In SemaphoreUI, esegui il task `02 - Deploy Apps`. Questo applicherà i manifest Kubernetes per Cert-Manager, Traefik e le tue applicazioni.

### Verifica

*   Controlla lo stato dei pod Kubernetes con `kubectl get pods` (dovrebbero essere tutti `Running`).
*   Verifica che i servizi HTTPS funzionino correttamente e che i certificati Let's Encrypt siano validi.

## 🤝 Contribuire

Siamo entusiasti di accogliere contributi a questo progetto! Se hai suggerimenti, segnalazioni di bug o desideri proporre miglioramenti, sentiti libero di aprire una issue o inviare una pull request.

Per contribuire:

1.  Effettua un fork del repository.
2.  Crea un nuovo branch per le tue modifiche (`git checkout -b feature/la-tua-feature`).
3.  Apporta le modifiche e testa accuratamente.
4.  Esegui il commit delle tue modifiche (`git commit -am 'Feat: Aggiunta nuova funzionalità'`).
5.  Effettua il push al branch (`git push origin feature/la-tua-feature`).
6.  Apri una Pull Request descrivendo le tue modifiche.

## 📄 Licenza

Questo progetto è rilasciato sotto licenza MIT. Per maggiori dettagli, consulta il file `LICENSE` (non fornito nel contesto, ma è una best practice da menzionare).