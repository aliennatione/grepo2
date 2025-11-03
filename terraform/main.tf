provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_network" "k3s_network" {
  name     = "k3s-private-net"
  ip_range = "10.0.0.0/16"
}

resource "hcloud_network_subnet" "k3s_subnet" {
  network_id   = hcloud_network.k3s_network.id
  type         = "cloud"
  network_zone = var.hcloud_location
  ip_range     = "10.0.1.0/24"
}

resource "hcloud_server" "k3s_master" {
  name        = "k3s-master"
  image       = var.server_image
  server_type = var.master_server_type
  location    = var.hcloud_location
  ssh_keys    = var.ssh_key_names
  user_data   = templatefile("${path.module}/templates/cloud-init.yaml.tpl", {
    ssh_public_key = file("~/.ssh/id_rsa.pub")  # Modifica se usi un altro path
  })

  network {
    network_id = hcloud_network.k3s_network.id
    ip         = "10.0.1.10"
  }
}

resource "hcloud_server" "k3s_workers" {
  count       = var.worker_count
  name        = "k3s-worker-${count.index + 1}"
  image       = var.server_image
  server_type = var.worker_server_type
  location    = var.hcloud_location
  ssh_keys    = var.ssh_key_names
  user_data   = templatefile("${path.module}/templates/cloud-init.yaml.tpl", {
    ssh_public_key = file("~/.ssh/id_rsa.pub")
  })

  network {
    network_id = hcloud_network.k3s_network.id
    ip         = "10.0.1.${20 + count.index}"
  }
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.ini.tpl", {
    master_ip   = hcloud_server.k3s_master.ipv4_address
    worker_ips  = hcloud_server.k3s_workers[*].ipv4_address
    ssh_user    = "deployer"
  })
  filename = "${path.module}/../inventory/inventory.ini"
}