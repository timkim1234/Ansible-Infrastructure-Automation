# Ansible Infrastructure Automation

A comprehensive Ansible project for automated deployment and configuration of web servers (NGINX + PHP-FPM) and database servers (MySQL) across multiple virtual machines.

## Features

- **Idempotent Configuration**: Run playbooks multiple times safely - only changes when needed
- **Role-Based Architecture**: Modular, reusable roles for different server types
- **Multi-Environment Support**: Separate inventories for staging and production
- **Security Hardening**: SSH hardening, UFW firewall, fail2ban, automatic security updates
- **Automated Backups**: MySQL backup scripts with rotation
- **Health Checks**: Built-in verification after deployment

## Quick Start

### 1. Setup Control Node

```bash
# Clone or download this repository
cd ansible-infra

# Run setup script
chmod +x scripts/setup-ansible.sh
./scripts/setup-ansible.sh
```
![set up control mode](screenshots/setup001.png)
...........
![set up control mode](screenshots/setup002.png)
...........
![set up control mode](screenshots/setup003.png)



### 2. Configure Inventory

Edit `inventory/staging` with your server IP addresses:

```ini
[webservers]
web1 ansible_host=YOUR_WEB_SERVER_IP

[dbservers]
db1 ansible_host=YOUR_DB_SERVER_IP
```
![configure your IP](screenshots/editIp.png)

### 3. Copy SSH Keys to Servers

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub ubuntu@YOUR_SERVER_IP
```
![copy ssh ip](screenshots/copyssh.png)

### 4. Test Connectivity

```bash
ansible -i inventory/staging all -m ping
```
![configure your IP](screenshots/connectivity.png)

### 5. Deploy

```bash
# Full deployment
ansible-playbook -i inventory/staging playbooks/site.yml

# Or use the helper script
./scripts/deploy.sh staging site
```

## Project Structure

```
ansible-infra/
├── ansible.cfg              # Ansible configuration
├── Vagrantfile              # Local testing with Vagrant
├── inventory/
│   ├── staging              # Staging server inventory
│   └── production           # Production server inventory
├── group_vars/
│   ├── all.yml              # Variables for all hosts
│   ├── webservers.yml       # Web server specific vars
│   └── dbservers.yml        # Database server specific vars
├── roles/
│   ├── common/              # Base system configuration
│   ├── webserver/           # NGINX + PHP-FPM setup
│   └── database/            # MySQL setup
├── playbooks/
│   ├── site.yml             # Full infrastructure
│   ├── webservers.yml       # Web servers only
│   └── dbservers.yml        # Database servers only
└── scripts/
    ├── setup-ansible.sh     # Control node setup
    └── deploy.sh            # Deployment helper
```

## Usage Examples

### Deploy Full Infrastructure

```bash
# Staging
ansible-playbook -i inventory/staging playbooks/site.yml

# Production
ansible-playbook -i inventory/production playbooks/site.yml
```

### Deploy Specific Components

```bash
# Web servers only
ansible-playbook -i inventory/staging playbooks/webservers.yml

# Database servers only
ansible-playbook -i inventory/staging playbooks/dbservers.yml
```

### Run Specific Tags

```bash
# Only firewall configuration
ansible-playbook -i inventory/staging playbooks/site.yml --tags firewall

# Only NGINX configuration
ansible-playbook -i inventory/staging playbooks/webservers.yml --tags nginx

# Only PHP configuration
ansible-playbook -i inventory/staging playbooks/webservers.yml --tags php
```

### Dry Run (Check Mode)

```bash
ansible-playbook -i inventory/staging playbooks/site.yml --check
```

### Verbose Output

```bash
ansible-playbook -i inventory/staging playbooks/site.yml -v
ansible-playbook -i inventory/staging playbooks/site.yml -vvv  # Very verbose
```

### Limit to Specific Hosts

```bash
ansible-playbook -i inventory/staging playbooks/site.yml --limit web1
```

## Roles Overview

### Common Role
Applied to all servers:
- Package updates and common utilities
- Timezone and NTP configuration
- SSH hardening
- UFW firewall setup
- fail2ban configuration
- Automatic security updates
- Deploy user creation

### Webserver Role
For web servers:
- NGINX installation and configuration
- PHP-FPM setup with custom pools
- Composer installation
- Virtual host configuration
- SSL/TLS ready (Let's Encrypt compatible)
- Application directory structure

### Database Role
For database servers:
- MySQL installation and hardening
- Custom MySQL configuration
- Database and user creation
- Automated backups with rotation
- Firewall rules for database access

## Customization

### Variables

Edit files in `group_vars/` to customize:

**all.yml** - Global settings:
- Timezone
- SSH configuration
- Common packages
- Firewall defaults

**webservers.yml** - Web server settings:
- PHP version and packages
- NGINX configuration
- Application paths
- Database connection

**dbservers.yml** - Database settings:
- MySQL configuration
- Databases to create
- Users and permissions
- Backup settings

### Sensitive Data (Ansible Vault)

For passwords and sensitive data, use Ansible Vault:

```bash
# Create vault file
ansible-vault create group_vars/vault.yml

# Edit vault file
ansible-vault edit group_vars/vault.yml

# Run playbook with vault
ansible-playbook -i inventory/staging playbooks/site.yml --ask-vault-pass
```

Example vault content:
```yaml
vault_mysql_root_password: "YourSecureRootPassword"
vault_db_password: "YourSecureAppPassword"
vault_backup_password: "YourSecureBackupPassword"
```

## Local Testing with Vagrant

Test playbooks locally before deploying to real servers:

```bash
# Start all VMs
vagrant up

# Re-run Ansible provisioning
vagrant provision

# SSH into a VM
vagrant ssh web1

# Destroy all VMs
vagrant destroy -f
```

## Key Ansible Concepts Demonstrated

### Idempotency
All tasks are idempotent - running them multiple times produces the same result:
```yaml
- name: Install packages
  apt:
    name: nginx
    state: present  # Won't reinstall if already present
```

### Handlers
Handlers run only when notified:
```yaml
- name: Configure NGINX
  template:
    src: nginx.conf.j2
    dest: /etc/nginx/nginx.conf
  notify: Reload nginx  # Only triggers when file changes
```

### Templates (Jinja2)
Dynamic configuration files:
```jinja
# {{ ansible_managed }}
worker_processes {{ nginx_worker_processes }};
```

### Variables Precedence
Variables can be defined at multiple levels (highest to lowest priority):
1. Extra vars (`-e "var=value"`)
2. Task vars
3. Block vars
4. Role vars
5. Play vars
6. Host vars
7. Group vars
8. Defaults

### Tags
Selective execution:
```yaml
- name: Configure firewall
  ufw:
    rule: allow
    port: 80
  tags: [firewall, webserver]
```

## Troubleshooting

### Connection Issues
```bash
# Test SSH connectivity
ssh -i ~/.ssh/id_ed25519 ubuntu@YOUR_SERVER_IP

# Test Ansible connectivity
ansible -i inventory/staging all -m ping -vvv
```

### Permission Issues
```bash
# Run with become password
ansible-playbook playbooks/site.yml --ask-become-pass
```

### Syntax Check
```bash
ansible-playbook playbooks/site.yml --syntax-check
```

### Debug Mode
```bash
# Add debug task to playbook
- name: Debug variables
  debug:
    var: ansible_facts
```

## Next Steps

1. **Add SSL/TLS**: Enable Let's Encrypt certificates
2. **Add Load Balancer**: Configure NGINX/HAProxy load balancer role
3. **Monitoring**: Add Prometheus/Grafana monitoring role
4. **CI/CD Integration**: Add GitHub Actions/GitLab CI pipeline
5. **Container Support**: Add Docker/Kubernetes deployment roles

## Contributing

1. Fork the repository
2. Create a feature branch
3. Test changes with Vagrant
4. Submit a pull request

## License

MIT License - Feel free to use and modify for your projects.
