#!/bin/bash
# Deployment helper script with common operations
# Usage: ./scripts/deploy.sh [environment] [playbook] [options]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

# Default values
ENV="${1:-staging}"
PLAYBOOK="${2:-site}"
EXTRA_ARGS="${@:3}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

usage() {
    echo "Usage: $0 [environment] [playbook] [extra-args]"
    echo ""
    echo "Environments:"
    echo "  staging     - Deploy to staging servers (default)"
    echo "  production  - Deploy to production servers"
    echo ""
    echo "Playbooks:"
    echo "  site        - Full infrastructure deployment (default)"
    echo "  webservers  - Web servers only"
    echo "  dbservers   - Database servers only"
    echo ""
    echo "Examples:"
    echo "  $0                              # Deploy site to staging"
    echo "  $0 production site              # Deploy site to production"
    echo "  $0 staging webservers           # Deploy web servers to staging"
    echo "  $0 staging site --tags nginx    # Run only nginx tasks"
    echo "  $0 staging site --check         # Dry run"
    echo "  $0 staging site -v              # Verbose output"
    echo ""
    exit 1
}

# Handle help flag
if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
fi

# Validate environment
if [[ ! -f "inventory/${ENV}" ]]; then
    echo -e "${RED}Error: Environment '${ENV}' not found${NC}"
    echo "Available environments:"
    ls -1 inventory/
    exit 1
fi

# Validate playbook
PLAYBOOK_FILE="playbooks/${PLAYBOOK}.yml"
if [[ ! -f "$PLAYBOOK_FILE" ]]; then
    echo -e "${RED}Error: Playbook '${PLAYBOOK}' not found${NC}"
    echo "Available playbooks:"
    ls -1 playbooks/*.yml | xargs -n1 basename | sed 's/.yml//'
    exit 1
fi

echo -e "${BLUE}==================================="
echo "Ansible Deployment"
echo "===================================${NC}"
echo -e "Environment: ${GREEN}${ENV}${NC}"
echo -e "Playbook:    ${GREEN}${PLAYBOOK}${NC}"
echo -e "Extra args:  ${YELLOW}${EXTRA_ARGS}${NC}"
echo ""

# Pre-flight checks
echo -e "${BLUE}Running pre-flight checks...${NC}"

# Check ansible is installed
if ! command -v ansible-playbook &> /dev/null; then
    echo -e "${RED}Error: ansible-playbook not found. Run scripts/setup-ansible.sh first.${NC}"
    exit 1
fi

# Check inventory connectivity (quick ping)
echo -e "${YELLOW}Testing connectivity...${NC}"
if ! ansible -i "inventory/${ENV}" all -m ping -o 2>/dev/null; then
    echo -e "${YELLOW}Warning: Not all hosts are reachable. Continuing anyway...${NC}"
fi

# Confirmation for production
if [[ "$ENV" == "production" ]]; then
    echo ""
    echo -e "${RED}WARNING: You are about to deploy to PRODUCTION!${NC}"
    read -p "Are you sure? Type 'yes' to continue: " confirm
    if [[ "$confirm" != "yes" ]]; then
        echo "Deployment cancelled."
        exit 0
    fi
fi

echo ""
echo -e "${BLUE}Starting deployment...${NC}"
echo ""

# Run ansible-playbook
ansible-playbook \
    -i "inventory/${ENV}" \
    "$PLAYBOOK_FILE" \
    $EXTRA_ARGS

echo ""
echo -e "${GREEN}==================================="
echo "Deployment Complete!"
echo "===================================${NC}"
