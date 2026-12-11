resource "google_compute_network" "lab_network" {
  name                    = "ansible-terraform-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "lab_subnet" {
  name          = "ansible-terraform-subnet"
  region        = var.region
  network       = google_compute_network.lab_network.id
  ip_cidr_range = "10.10.0.0/24"
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "ansible-terraform-allow-ssh"
  network = google_compute_network.lab_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.ssh_source_ranges
  target_tags   = ["ansible-lab-vm"]
}

resource "google_compute_firewall" "allow_http" {
  name    = "ansible-terraform-allow-http"
  network = google_compute_network.lab_network.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["ansible-lab-vm"]
}

resource "google_compute_instance" "lab_vm" {
  name         = "ansible-terraform-vm"
  machine_type = var.machine_type
  zone         = var.zone

  tags = ["ansible-lab-vm"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 10
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.lab_subnet.id

    access_config {
      #Assign an ephemeral external IP
    }
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.public_key_path)))}"
  }

  labels = {
    project    = "ansible-terraform-lab"
    managed_by = "terraform"
  }
}