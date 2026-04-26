output "clickhouse_public_ip" {
  description = "Public IP of the ClickHouse server"
  value       = nirvana_compute_vm.clickhouse.public_ip
}

output "clickhouse_private_ip" {
  description = "Private IP of the ClickHouse server"
  value       = nirvana_compute_vm.clickhouse.private_ip
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = nirvana_networking_vpc.clickhouse.subnet.cidr
}

output "http_endpoint" {
  description = "ClickHouse HTTP endpoint"
  value       = "http://${nirvana_compute_vm.clickhouse.public_ip}:8123"
}

output "native_endpoint" {
  description = "ClickHouse native protocol endpoint"
  value       = "${nirvana_compute_vm.clickhouse.public_ip}:9000"
}
