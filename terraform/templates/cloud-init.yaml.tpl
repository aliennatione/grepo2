#cloud-config
users:
  - name: deployer
    groups: sudo
    shell: /bin/bash
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    ssh_authorized_keys:
      - ${ssh_public_key}

package_update: true
packages:
  - python3

runcmd:
  - echo "deployer ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/deployer
  - chmod 0440 /etc/sudoers.d/deployer
  - sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
  - systemctl restart sshd