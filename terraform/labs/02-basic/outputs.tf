
output "vm_name" {
  value = proxmox_virtual_environment_vm.vm_simple.name
}

output "vm_id" {
  value = proxmox_virtual_environment_vm.vm_simple.vm_id
}

output "vm_ip_addresses" {
  value = proxmox_virtual_environment_vm.vm_simple.ipv4_addresses
}
