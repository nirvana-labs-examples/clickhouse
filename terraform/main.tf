terraform {
  required_providers {
    nirvana = {
      source = "nirvana-labs/nirvana"
    }
  }
}

provider "nirvana" {}

# VPC for ClickHouse
resource "nirvana_networking_vpc" "clickhouse" {
  name        = var.vpc_name
  region      = var.region
  project_id  = var.project_id
  subnet_name = "${var.vpc_name}-subnet"
  tags        = var.tags
}

# Firewall rule - SSH access
resource "nirvana_networking_firewall_rule" "clickhouse_ssh" {
  vpc_id              = nirvana_networking_vpc.clickhouse.id
  name                = "clickhouse-ssh"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.clickhouse.subnet.cidr
  destination_ports   = ["22"]
  tags                = var.tags
}

# Firewall rule - ClickHouse HTTP interface
resource "nirvana_networking_firewall_rule" "clickhouse_http" {
  vpc_id              = nirvana_networking_vpc.clickhouse.id
  name                = "clickhouse-http"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.clickhouse.subnet.cidr
  destination_ports   = ["8123"]
  tags                = var.tags
}

# Firewall rule - ClickHouse native protocol
resource "nirvana_networking_firewall_rule" "clickhouse_native" {
  vpc_id              = nirvana_networking_vpc.clickhouse.id
  name                = "clickhouse-native"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.clickhouse.subnet.cidr
  destination_ports   = ["9000"]
  tags                = var.tags
}

# ClickHouse Server
resource "nirvana_compute_vm" "clickhouse" {
  name              = "${var.vm_name_prefix}-1"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.clickhouse.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}
