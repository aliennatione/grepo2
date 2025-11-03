[k3s_server]
master ansible_host=${master_ip} ansible_user=${ssh_user}

[k3s_agents]
%{ for i, ip in worker_ips ~}
worker${i + 1} ansible_host=${ip} ansible_user=${ssh_user}
%{ endfor ~}

[k3s:children]
k3s_server
k3s_agents