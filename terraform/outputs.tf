output "master_public_ip" {
  value = hcloud_server.k3s_master.ipv4_address
}

output "worker_public_ips" {
  value = hcloud_server.k3s_workers[*].ipv4_address
}

output "private_network" {
  value = hcloud_network.k3s_network.ip_range
}