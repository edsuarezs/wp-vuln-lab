###############################################################
# WordPress Vulnerable Lab — Terraform
# Crea el Droplet en DigitalOcean
#
# USO:
#   terraform init
#   terraform apply
#
# Luego ejecutar Ansible:
#   cd ../ansible
#   ansible-playbook -i inventory.ini playbook.yml
###############################################################

terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
  required_version = ">= 1.3.0"
}

# ── Variables ──

variable "do_token" {
  description = "DigitalOcean API Token"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "Región del Droplet"
  type        = string
  default     = "nyc1"
}

variable "droplet_size" {
  description = "Tamaño del Droplet"
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint de tu SSH key en DigitalOcean (opcional)"
  type        = string
  default     = ""
}

# ── Provider ──

provider "digitalocean" {
  token = var.do_token
}

# ── SSH Key (si se proporciona) ──

data "digitalocean_ssh_key" "lab" {
  count = var.ssh_key_fingerprint != "" ? 1 : 0
  name  = var.ssh_key_fingerprint
}

# ── Droplet ──

resource "digitalocean_droplet" "wp_lab" {
  name   = "wordpress-vuln-lab"
  region = var.region
  size   = var.droplet_size
  image  = "ubuntu-22-04-x64"

  ssh_keys = var.ssh_key_fingerprint != "" ? [data.digitalocean_ssh_key.lab[0].id] : []

  tags = ["lab", "vulnerable", "wordpress", "devops-training"]
}

# ── Firewall ──

resource "digitalocean_firewall" "wp_lab_fw" {
  name = "wordpress-vuln-lab-fw"

  droplet_ids = [digitalocean_droplet.wp_lab.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

# ── Generar inventario de Ansible automáticamente ──

resource "local_file" "ansible_inventory" {
  content = <<-INV
    [lab]
    ${digitalocean_droplet.wp_lab.ipv4_address} ansible_user=root ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  INV

  filename = "${path.module}/../ansible/inventory.ini"
}

# ── Outputs ──

output "lab_ip" {
  description = "IP pública del lab"
  value       = digitalocean_droplet.wp_lab.ipv4_address
}

output "wordpress_url" {
  value = "http://${digitalocean_droplet.wp_lab.ipv4_address}/wordpress"
}

output "landing_url" {
  value = "http://${digitalocean_droplet.wp_lab.ipv4_address}"
}

output "ssh_command" {
  value = "ssh root@${digitalocean_droplet.wp_lab.ipv4_address}"
}

output "ansible_command" {
  value = "cd ../ansible && ansible-playbook -i inventory.ini playbook.yml"
}
