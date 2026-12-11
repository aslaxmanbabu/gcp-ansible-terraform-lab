output "vm_name" {
  description = "Name of the current VM"
  value       = google_compute_instance.lab_vm.name
}

output "vm_external_ip" {
  description = "External IP address of the VM"
  value       = google_compute_instance.lab_vm.network_interface[0].access_config[0].nat_ip
}

output "vm_internal_ip" {
  description = "Internal IP address of the VM"
  value       = google_compute_instance.lab_vm.network_interface[0].network_ip
}