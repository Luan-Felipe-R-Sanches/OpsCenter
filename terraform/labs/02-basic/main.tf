
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.123.1"
    }
  }
}

provider "proxmox" {
  insecure = false
}


resource "proxmox_virtual_environment_vm" "vm_simple" {
  name      = var.vm_name
  node_name = "pve-exemplo"
  vm_id     = var.vm_id
  started   = true

  cpu {
    cores   = var.cpu_cores
    sockets = 1
    type    = "x86-64-v2-AES"
  }

  memory {
    dedicated = var.memory_mb
  }

  clone {
    vm_id        = 9000
    full         = true
    datastore_id = "local-lvm"
  }
}
