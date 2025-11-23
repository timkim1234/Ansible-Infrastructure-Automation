# -*- mode: ruby -*-
# vi: set ft=ruby :
# Vagrantfile for testing Ansible playbooks locally

Vagrant.configure("2") do |config|
  # Base box - Ubuntu 22.04 LTS
  config.vm.box = "ubuntu/jammy64"

  # Common VM settings
  config.vm.provider "virtualbox" do |vb|
    vb.memory = "1024"
    vb.cpus = 1
  end

  # SSH configuration
  config.ssh.insert_key = false
  
  # Web Server 1
  config.vm.define "web1" do |web1|
    web1.vm.hostname = "web1"
    web1.vm.network "private_network", ip: "192.168.56.10"
    web1.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-web1"
      vb.memory = "1024"
    end
  end

  # Web Server 2
  config.vm.define "web2" do |web2|
    web2.vm.hostname = "web2"
    web2.vm.network "private_network", ip: "192.168.56.11"
    web2.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-web2"
      vb.memory = "1024"
    end
  end

  # Database Server
  config.vm.define "db1" do |db1|
    db1.vm.hostname = "db1"
    db1.vm.network "private_network", ip: "192.168.56.20"
    db1.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-db1"
      vb.memory = "2048"
    end
  end

  # Load Balancer (optional)
  config.vm.define "lb1", autostart: false do |lb1|
    lb1.vm.hostname = "lb1"
    lb1.vm.network "private_network", ip: "192.168.56.5"
    lb1.vm.provider "virtualbox" do |vb|
      vb.name = "ansible-lb1"
      vb.memory = "512"
    end
  end

  # Provision all machines with Python for Ansible
  config.vm.provision "shell", inline: <<-SHELL
    apt-get update -qq
    apt-get install -y python3 python3-pip
  SHELL

  # Ansible provisioning (runs on last machine)
  config.vm.define "db1" do |db1|
    db1.vm.provision "ansible" do |ansible|
      ansible.playbook = "playbooks/site.yml"
      ansible.inventory_path = "inventory/staging"
      ansible.limit = "all"
      ansible.verbose = "v"
      ansible.extra_vars = {
        env: "staging"
      }
    end
  end
end

# Usage:
# vagrant up           - Start all VMs
# vagrant up web1 db1  - Start specific VMs
# vagrant provision    - Re-run Ansible
# vagrant ssh web1     - SSH into web1
# vagrant destroy      - Remove all VMs
