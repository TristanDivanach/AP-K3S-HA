resource "proxmox_virtual_environment_download_file" "debian13" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = var.pve_node
  url          = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2"
  file_name    = "debian-13-generic-amd64.iso"
}


locals {
  ssh_pubkey = trimspace(file("~/.ssh/id_ed25519.pub"))

  vms = {
    k3s-1 = { vm_id = 211, ip = "172.1.20.11/24" }
    k3s-2 = { vm_id = 212, ip = "172.1.20.12/24" }
    k3s-3 = { vm_id = 213, ip = "172.1.20.13/24" }
  }
}

module "vm" {
  source   = "../modules/pve-vm"
  for_each = local.vms

  name          = each.key
  vm_id         = each.value.vm_id
  node_name     = var.pve_node
  datastore     = var.vm_storage
  image_file_id = proxmox_virtual_environment_download_file.debian13.id
  ip_cidr       = each.value.ip
  gateway       = "172.1.20.254"
  networks      = [{ bridge = "vmbr0", vlan_id = 20 }]
  ssh_pubkey    = local.ssh_pubkey
  cores         = 2
  memory        = { dedicated = 3584, floating = 2048 }
  disk_size     = 30
  tags          = ["ap-sys", "k3s"]
  password      = var.vm_password
}

output "vm_ips" {
  value = { for k, m in module.vm : k => m.ip }
}


