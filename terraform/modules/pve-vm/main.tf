resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  vm_id     = var.vm_id
  tags      = var.tags
  memory {
    dedicated = var.memory.dedicated
    floating  = var.memory.floating
  }
  agent { enabled = var.agent }

  cpu {
    cores = var.cores
    type  = "host"   # indispensable pour la virtualisation imbriquée
  }

  disk {
    datastore_id = var.datastore
    file_id      = var.image_file_id
    interface    = "virtio0"
    size         = var.disk_size
  }


  dynamic "network_device" {
    for_each = var.networks
    content {
      bridge  = network_device.value.bridge
      vlan_id = network_device.value.vlan_id
    }
  }

  operating_system { type = "l26" }

  initialization {
    datastore_id = var.datastore
    ip_config {
      ipv4 {
        address = var.ip_cidr
        gateway = var.gateway
      }
    }
    user_account {
      username = var.username
      password = var.password
      keys     = [var.ssh_pubkey]
    }
  }
}
