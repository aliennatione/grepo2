variable "hcloud_token" {
  description = "Token API di Hetzner Cloud"
  type        = string
  sensitive   = true
}

variable "hcloud_location" {
  description = "Località del datacenter (es. hel1, nbg1, fsn1)"
  type        = string
  default     = "hel1"
}

variable "server_image" {
  description = "Immagine del sistema operativo"
  type        = string
  default     = "ubuntu-24.04"
}

variable "master_server_type" {
  description = "Tipo di server per il master k3s"
  type        = string
  default     = "cx21"
}

variable "worker_server_type" {
  description = "Tipo di server per i worker k3s"
  type        = string
  default     = "cx21"
}

variable "worker_count" {
  description = "Numero di nodi worker"
  type        = number
  default     = 1
}

variable "ssh_key_names" {
  description = "Nomi delle chiavi SSH registrate in Hetzner Cloud"
  type        = list(string)
  default     = ["my-ssh-key"]
}