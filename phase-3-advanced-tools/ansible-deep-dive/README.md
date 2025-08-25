# Ansible Deep Dive - Automation Without the Pain

*Making servers do what you want, when you want, every time*

## What Ansible Actually Is

### The Problem Ansible Solves

**Before Ansible:**
```bash
# SSH into server1
ssh server1
sudo apt update && sudo apt install nginx
sudo systemctl enable nginx
# Configure nginx...
# Repeat for server2, server3, server4...
```

**With Ansible:**
```yaml
# playbook.yml
- hosts: all
  tasks:
    - name: Install nginx
      apt:
        name: nginx
        state: present
    - name: Start nginx
      systemctl:
        name: nginx
        enabled: yes
        state: started
```

**Result:** `ansible-playbook -i inventory playbook.yml` and all servers are configured identically.

## Core Concepts (No BS Edition)

### 1. Inventory - What Servers Am I Managing?
```ini
# inventory.ini
[web_servers]
web1.example.com
web2.example.com

[db_servers]  
db1.example.com
db2.example.com

[homelab]
192.168.1.100
192.168.1.101
```

### 2. Playbooks - What Do I Want to Happen?
```yaml
# A playbook is a list of plays
# A play is a list of tasks
# A task does one thing
---
- name: Configure web servers        # <- This is a play
  hosts: web_servers
  become: yes                       # Use sudo
  tasks:                           # <- These are tasks
    - name: Install packages
      apt:
        name: 
          - nginx
          - certbot
        state: present
        
    - name: Copy config file
      template:
        src: nginx.conf.j2
        dest: /etc/nginx/nginx.conf
      notify: restart nginx          # <- Trigger handler
        
  handlers:                         # <- Handlers run when notified
    - name: restart nginx
      systemctl:
        name: nginx
        state: restarted
```

### 3. Modules - The Tools That Do the Work
Ansible has modules for everything:

```yaml
tasks:
  # Package management
  - apt:
      name: docker.io
      state: present
      
  # File operations  
  - copy:
      src: /local/file
      dest: /remote/file
      
  # Services
  - systemd:
      name: docker
      enabled: yes
      state: started
      
  # Commands (when modules don't exist)
  - shell: docker-compose up -d
    args:
      chdir: /opt/myapp
```

## Real Homelab Examples

### Example 1: Initial Server Setup

```yaml
---
- name: Initial server hardening
  hosts: all
  become: yes
  vars:
    admin_user: kellen
    ssh_port: 2222
    
  tasks:
    - name: Update package cache
      apt:
        update_cache: yes
        
    - name: Install essential packages
      apt:
        name:
          - ufw
          - fail2ban
          - htop
          - curl
          - git
        state: present
        
    - name: Create admin user
      user:
        name: "{{ admin_user }}"
        groups: sudo
        shell: /bin/bash
        create_home: yes
        
    - name: Add SSH key for admin user
      authorized_key:
        user: "{{ admin_user }}"
        key: "{{ lookup('file', '~/.ssh/id_rsa.pub') }}"
        
    - name: Configure SSH
      lineinfile:
        path: /etc/ssh/sshd_config
        regexp: "{{ item.regexp }}"
        line: "{{ item.line }}"
      loop:
        - { regexp: '^Port', line: 'Port {{ ssh_port }}' }
        - { regexp: '^PermitRootLogin', line: 'PermitRootLogin no' }
        - { regexp: '^PasswordAuthentication', line: 'PasswordAuthentication no' }
      notify: restart ssh
      
    - name: Configure firewall
      ufw:
        rule: allow
        port: "{{ ssh_port }}"
        proto: tcp
        
    - name: Enable firewall
      ufw:
        state: enabled
        
  handlers:
    - name: restart ssh
      systemd:
        name: ssh
        state: restarted
```

### Example 2: Docker Swarm Deployment

```yaml
---
- name: Deploy application stack
  hosts: docker_swarm
  become: yes
  vars:
    app_name: myapp
    image_tag: latest
    
  tasks:
    - name: Create app directory
      file:
        path: "/opt/{{ app_name }}"
        state: directory
        
    - name: Copy docker-compose file
      template:
        src: docker-compose.yml.j2
        dest: "/opt/{{ app_name }}/docker-compose.yml"
        
    - name: Deploy stack
      shell: |
        cd /opt/{{ app_name }}
        docker stack deploy -c docker-compose.yml {{ app_name }}
      register: deploy_result
      
    - name: Wait for services to be ready
      uri:
        url: "http://localhost:8080/health"
        method: GET
      retries: 30
      delay: 10
      until: result.status == 200
      
    - name: Show deployment result
      debug:
        msg: "{{ deploy_result.stdout_lines }}"
```

## Variables and Templates

### Variables Everywhere
```yaml
# In playbook
vars:
  nginx_port: 80
  app_name: myapp

# In inventory  
[web_servers]
web1 nginx_port=8080 app_name=webapp1
web2 nginx_port=8081 app_name=webapp2

# In group_vars/web_servers.yml
nginx_port: 80
ssl_enabled: true

# In host_vars/web1.yml  
nginx_port: 8080
```

### Templates (Jinja2)
```nginx
# templates/nginx.conf.j2
server {
    listen {{ nginx_port }};
    server_name {{ ansible_fqdn }};
    
    {% if ssl_enabled %}
    ssl on;
    ssl_certificate {{ ssl_cert_path }};
    {% endif %}
    
    location / {
        proxy_pass http://{{ backend_host }}:{{ backend_port }};
    }
}
```

## Ansible Vault - Secrets Management

### Encrypt Sensitive Data
```bash
# Create encrypted file
ansible-vault create secrets.yml

# Encrypt existing file  
ansible-vault encrypt secrets.yml

# Edit encrypted file
ansible-vault edit secrets.yml

# View encrypted file
ansible-vault view secrets.yml
```

### Use Encrypted Variables
```yaml
# In encrypted secrets.yml
db_password: super_secret_password
api_key: secret_api_key_here

# In playbook
- name: Configure database
  mysql_user:
    name: app
    password: "{{ db_password }}"
```

## Roles - Reusable Automation

### Directory Structure
```
roles/
├── nginx/
│   ├── tasks/main.yml       # What to do
│   ├── handlers/main.yml    # Event handlers
│   ├── templates/           # Config file templates
│   ├── files/               # Static files  
│   ├── vars/main.yml        # Variables
│   └── defaults/main.yml    # Default variables
├── docker/
└── monitoring/
```

### Using Roles
```yaml
---
- hosts: web_servers
  roles:
    - nginx
    - docker
    - monitoring
```

## Essential Commands

```bash
# Test connectivity
ansible all -m ping -i inventory

# Run ad-hoc commands
ansible web_servers -m shell -a "uptime" -i inventory

# Run playbook
ansible-playbook -i inventory site.yml

# Check what would change (dry run)
ansible-playbook -i inventory site.yml --check

# Run with vault password
ansible-playbook -i inventory site.yml --ask-vault-pass

# Limit to specific hosts
ansible-playbook -i inventory site.yml --limit web1

# Start at specific task
ansible-playbook -i inventory site.yml --start-at-task "Install nginx"
```

## Hands-On Exercises

### Exercise 1: Basic Server Setup
Create a playbook that:
- Updates packages
- Installs Docker
- Starts Docker service
- Adds your user to docker group

### Exercise 2: Deploy Your Homelab Stack
Use Ansible to deploy the audiobookshelf setup:
- Copy docker-compose.yml
- Create directories
- Run docker-compose up

### Exercise 3: Multi-Server Monitoring
Set up Prometheus monitoring across multiple servers using Ansible roles.

## Advanced Patterns

### Conditionals
```yaml
- name: Install package (Ubuntu)
  apt:
    name: nginx
    state: present
  when: ansible_distribution == "Ubuntu"

- name: Install package (CentOS)
  yum:
    name: nginx
    state: present
  when: ansible_distribution == "CentOS"
```

### Loops
```yaml
- name: Create multiple users
  user:
    name: "{{ item.name }}"
    groups: "{{ item.groups }}"
  loop:
    - { name: alice, groups: "sudo,docker" }
    - { name: bob, groups: "docker" }
    
# Or with variables
- name: Install packages
  apt:
    name: "{{ item }}"
    state: present
  loop: "{{ packages_to_install }}"
```

### Error Handling
```yaml
- name: Try to start service
  systemd:
    name: myservice
    state: started
  ignore_errors: yes
  register: service_result
  
- name: Show error if service failed
  debug:
    msg: "Service failed to start: {{ service_result.msg }}"
  when: service_result.failed
```

## Integration with Your Homelab

### Dynamic Inventory
Instead of static inventory files, query your infrastructure:

```python
# inventory_script.py
#!/usr/bin/env python3
import json
import subprocess

# Get running Docker containers
containers = subprocess.check_output(['docker', 'ps', '--format', 'table {{.Names}}\t{{.Image}}']).decode()

# Convert to Ansible inventory format
inventory = {
    'docker_containers': {
        'hosts': container_list
    }
}

print(json.dumps(inventory))
```

### Integration with Terraform
1. Terraform creates infrastructure
2. Terraform outputs inventory for Ansible
3. Ansible configures the infrastructure

## Common Gotchas and Solutions

### 1. SSH Key Issues
```yaml
# Add to ansible.cfg
[defaults]
host_key_checking = False
private_key_file = ~/.ssh/homelab_key
```

### 2. Sudo Password Prompts
```bash
# Use --ask-become-pass
ansible-playbook -i inventory site.yml --ask-become-pass

# Or configure passwordless sudo
%sudo ALL=(ALL) NOPASSWD:ALL
```

### 3. Idempotency Problems
```yaml
# Bad - runs every time
- shell: echo "test" >> /tmp/file

# Good - only runs when needed  
- lineinfile:
    path: /tmp/file
    line: "test"
    create: yes
```

## Questions to Explore

- [ ] How do you handle rolling updates with Ansible?
- [ ] What's the difference between `shell` and `command` modules?
- [ ] How do you test Ansible playbooks?
- [ ] When should you use roles vs playbooks vs modules?
- [ ] How do you handle different OS distributions in the same playbook?

## Next Steps

1. **Ansible Galaxy** - Reuse community roles
2. **AWX/Tower** - Web UI for Ansible
3. **Molecule** - Testing Ansible roles
4. **Integration with CI/CD** - Automated deployments

---
*Progress: Turning manual server management into repeatable, documented automation*