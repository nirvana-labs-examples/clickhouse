<div align="center">
  <a href="https://nirvanalabs.io">
    <img src="https://nirvanalabs.io/brand-kit/logo/nirvana-logo-color-black-text.svg" alt="Nirvana Labs" width="320" />
  </a>

  [Sign Up](https://nirvanalabs.io/sign-up) · [Docs](https://docs.nirvanalabs.io) · [API](https://docs.nirvanalabs.io/api) · [Examples](https://github.com/nirvana-labs-examples) · [Terraform](https://registry.terraform.io/providers/nirvana-labs/nirvana/latest) · [TypeScript SDK](https://www.npmjs.com/package/@nirvana-labs/nirvana) · [Go SDK](https://github.com/Nirvana-Labs/nirvana-go) · [CLI](https://github.com/nirvana-labs/nirvana-cli) · [MCP](https://www.npmjs.com/package/@nirvana-labs/nirvana-mcp)
</div>

---

# ClickHouse on Nirvana Labs

Terraform & Ansible example for deploying a single-node ClickHouse instance for analytics workloads on ABS storage.

## Architecture

```
+---------------------------------------------------------------------+
|                      Nirvana VPC (10.x.x.x/24)                      |
|                                                                     |
|  +---------------------------------------------------------------+  |
|  |                     ClickHouse Server                         |  |
|  |                       (Public IP)                             |  |
|  |                                                               |  |
|  |   +------------------+     +-----------------------------+    |  |
|  |   |   HTTP Interface |     |     Native Protocol         |    |  |
|  |   |      :8123       |     |         :9000               |    |  |
|  |   |                  |     |                             |    |  |
|  |   |   REST API       |     |   High-performance queries  |    |  |
|  |   |   Web UI         |     |   Bulk inserts              |    |  |
|  |   +------------------+     +-----------------------------+    |  |
|  |                                                               |  |
|  |   +-------------------------------------------------------+   |  |
|  |   |                   ABS Storage (256GB)                 |   |  |
|  |   |                   /data/clickhouse                    |   |  |
|  |   +-------------------------------------------------------+   |  |
|  +---------------------------------------------------------------+  |
|                                                                     |
+---------------------------------------------------------------------+
                                 |
                                 | Internet
                                 v
                      +--------------------+
                      |   Analytics Apps   |
                      |                    |
                      |  - Data pipelines  |
                      |  - BI tools        |
                      |  - Dashboards      |
                      +--------------------+
```

## How It Works

1. **Terraform** provisions a VPC with firewall rules and a VM with ABS storage
2. **Ansible** installs and configures ClickHouse server
3. **HTTP Interface** (8123) for REST API and web-based queries
4. **Native Protocol** (9000) for high-performance client connections

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- [Nirvana Labs API Key](https://console.nirvanalabs.io)
- SSH key pair

## Quick Start

### 1. Configure Terraform

```bash
cd terraform

cat > terraform.tfvars << EOF
project_id     = "your-project-id"
ssh_public_key = "ssh-ed25519 AAAA... user@host"
EOF

export NIRVANA_LABS_API_KEY="your-api-key"
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform apply
```

### 3. Generate Ansible Inventory

```bash
cd ..
chmod +x scripts/generate-inventory.sh
./scripts/generate-inventory.sh
```

### 4. Run Ansible Playbook

```bash
cd ansible

# Optional: Set custom credentials (defaults: admin/admin123)
export CLICKHOUSE_ADMIN_USER="admin"
export CLICKHOUSE_ADMIN_PASS="your-secure-password"

ansible-playbook playbook.yml
```

### 5. Connect to ClickHouse

```bash
# HTTP Interface - simple query
curl "http://<PUBLIC_IP>:8123/?query=SELECT%201"

# HTTP Interface - with authentication
curl "http://<PUBLIC_IP>:8123/?user=admin&password=admin123&query=SELECT%20version()"

# Native client
clickhouse-client --host <PUBLIC_IP> --user admin --password admin123
```

## Configuration

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `instance_type` | `n1-standard-4` | VM instance type |
| `boot_volume_size` | `256` | Boot volume size in GB |
| `vm_name_prefix` | `clickhouse` | Prefix for VM names |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CLICKHOUSE_ADMIN_USER` | `admin` | Admin username |
| `CLICKHOUSE_ADMIN_PASS` | `admin123` | Admin password |

## What Gets Deployed

| Resource | Description |
|----------|-------------|
| VPC | Private network for ClickHouse |
| VM | Ubuntu 24.04 with ClickHouse server (256GB ABS) |
| Firewall Rules | SSH, HTTP interface, Native protocol |

## Ports

| Port | Protocol | Service |
|------|----------|---------|
| 22 | TCP | SSH |
| 8123 | TCP | HTTP Interface (REST API, Web UI) |
| 9000 | TCP | Native Protocol (clickhouse-client) |

## Usage Examples

### Create a Table

```sql
CREATE TABLE events (
    timestamp DateTime,
    user_id UInt64,
    event_type String,
    properties String
) ENGINE = MergeTree()
ORDER BY (timestamp, user_id);
```

### Insert Data

```sql
INSERT INTO events VALUES
    (now(), 1, 'page_view', '{"page": "/home"}'),
    (now(), 2, 'click', '{"button": "signup"}'),
    (now(), 1, 'page_view', '{"page": "/pricing"}');
```

### Query Data

```sql
-- Count events by type
SELECT event_type, count() as cnt
FROM events
GROUP BY event_type
ORDER BY cnt DESC;

-- Events per minute
SELECT
    toStartOfMinute(timestamp) as minute,
    count() as events
FROM events
GROUP BY minute
ORDER BY minute;
```

### HTTP API Examples

```bash
# Simple query
curl "http://<IP>:8123/?query=SELECT+1"

# Create table via HTTP
curl "http://<IP>:8123/" --data "CREATE TABLE test (x UInt8) ENGINE = Memory"

# Insert data
curl "http://<IP>:8123/?query=INSERT+INTO+test+VALUES" --data "(1),(2),(3)"

# Query with format
curl "http://<IP>:8123/?query=SELECT+*+FROM+test+FORMAT+JSON"
```

## Performance Tuning

For analytics workloads, consider these settings in `/etc/clickhouse-server/config.d/custom.xml`:

```xml
<clickhouse>
    <!-- Increase for large aggregations -->
    <max_memory_usage>10000000000</max_memory_usage>

    <!-- Parallel query execution -->
    <max_threads>8</max_threads>

    <!-- Background merge threads -->
    <background_pool_size>16</background_pool_size>
</clickhouse>
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## Security Notes

- Change the default admin password in production
- Consider restricting firewall rules to specific IP ranges
- Use TLS for production deployments
- Enable query logging for audit purposes

## Resources

- [ClickHouse Documentation](https://clickhouse.com/docs)
- [ClickHouse SQL Reference](https://clickhouse.com/docs/en/sql-reference)
- [ClickHouse HTTP Interface](https://clickhouse.com/docs/en/interfaces/http)
- [Nirvana Labs Documentation](https://docs.nirvanalabs.io)

## License

Apache 2.0 — see [LICENSE](LICENSE.md).
