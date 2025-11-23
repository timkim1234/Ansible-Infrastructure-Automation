#!/bin/bash
# Setup script for Ansible control node
# Run this on the machine that will execute Ansible playbooks

set -e

echo "==================================="
echo "Ansible Infrastructure Setup Script"
echo "==================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    log_warn "Running as root. Consider running as a regular user with sudo privileges."
fi

# Update package list
log_info "Updating package list..."
sudo apt-get update -qq

# Install Python and pip
log_info "Installing Python and pip..."
sudo apt-get install -y python3 python3-pip python3-venv

# Install Ansible
log_info "Installing Ansible..."
sudo apt-get install -y ansible

# Verify installation
log_info "Verifying Ansible installation..."
ansible --version

# Create SSH key if it doesn't exist
SSH_KEY="$HOME/.ssh/id_ed25519"
if [ ! -f "$SSH_KEY" ]; then
    log_info "Generating SSH key..."
    ssh-keygen -t ed25519 -f "$SSH_KEY" -N ""
    log_info "SSH public key:"
    cat "${SSH_KEY}.pub"
    echo ""
    log_warn "Copy this key to your target servers' ~/.ssh/authorized_keys"
else
    log_info "SSH key already exists at $SSH_KEY"
fi

# Create ansible directories
log_info "Creating ansible directories..."
mkdir -p ~/.ansible/tmp
mkdir -p /tmp/ansible_facts

# Copy deploy key to files directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

if [ -d "$PROJECT_DIR/roles/common/files" ]; then
    log_info "Copying SSH public key to common role..."
    cp "${SSH_KEY}.pub" "$PROJECT_DIR/roles/common/files/deploy_key.pub" || true
fi

# Test ansible configuration
log_info "Testing Ansible configuration..."
cd "$PROJECT_DIR"
ansible --version
ansible-inventory --list -y 2>/dev/null || log_warn "Could not list inventory (expected if hosts not configured)"

echo ""
echo "==================================="
echo "Setup Complete!"
echo "==================================="
echo ""
echo "Next steps:"
echo "1. Update inventory files with your server IP addresses:"
echo "   - inventory/staging"
echo "   - inventory/production"
echo ""
echo "2. Copy your SSH public key to target servers:"
echo "   ssh-copy-id -i ${SSH_KEY}.pub user@server"
echo ""
echo "3. Test connectivity:"
echo "   ansible all -m ping"
echo ""
echo "4. Run the full deployment:"
echo "   ansible-playbook playbooks/site.yml"
echo ""
echo "5. Or run specific playbooks:"
echo "   ansible-playbook playbooks/webservers.yml"
echo "   ansible-playbook playbooks/dbservers.yml"
echo ""
