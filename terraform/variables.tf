variable "project_id" {
  description = "Nirvana Labs project ID"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "region" {
  description = "Region to deploy resources"
  type        = string
  default     = "us-sva-2"
}

variable "vpc_name" {
  description = "Name for the VPC"
  type        = string
  default     = "clickhouse-vpc"
}

variable "instance_type" {
  description = "VM instance type"
  type        = string
  default     = "n1-standard-4"
}

variable "boot_volume_size" {
  description = "Boot volume size in GB (includes ClickHouse data)"
  type        = number
  default     = 256
}

variable "os_image" {
  description = "Operating system image"
  type        = string
  default     = "ubuntu-noble-2025-10-01"
}

variable "vm_name_prefix" {
  description = "Prefix for VM names"
  type        = string
  default     = "clickhouse"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = list(string)
  default     = ["clickhouse", "analytics", "example"]
}
