#!/bin/bash

# Generate Ansible inventory from Terraform outputs

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR/terraform"

# Get outputs from Terraform
PUBLIC_IP=$(terraform output -raw clickhouse_public_ip)
PRIVATE_IP=$(terraform output -raw clickhouse_private_ip)

# Generate inventory file
cat > "$PROJECT_DIR/ansible/inventory/hosts.yml" << EOF
all:
  children:
    clickhouse:
      hosts:
        clickhouse-1:
          ansible_host: ${PUBLIC_IP}
          private_ip: ${PRIVATE_IP}
EOF

echo "Generated inventory file at ansible/inventory/hosts.yml"
echo ""
echo "ClickHouse Server:"
echo "  Public IP:  ${PUBLIC_IP}"
echo "  Private IP: ${PRIVATE_IP}"
echo ""
echo "Next steps:"
echo "  cd ansible"
echo "  ansible-playbook playbook.yml"
