# Terraform Exploration - Infrastructure as Code

*Describing infrastructure in code instead of clicking through web interfaces*

## What Terraform Actually Does

### The Problem
**Traditional Infrastructure Management:**
```bash
# Log into cloud provider dashboard
# Click "Create VM"
# Fill out 47 form fields
# Click "Create Load Balancer" 
# Configure networking rules
# Set up monitoring
# Document what you did (maybe?)
# Hope you remember how to recreate it
```

**With Terraform:**
```hcl
# main.tf
resource "aws_instance" "web" {
  ami           = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"
  
  tags = {
    Name = "web-server"
  }
}

resource "aws_security_group" "web_sg" {
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

**Result:** `terraform apply` and your entire infrastructure is created, documented, and reproducible.

## Core Concepts

### 1. Resources - The Building Blocks
Everything in your infrastructure is a resource:

```hcl
# A virtual machine
resource "aws_instance" "web" {
  # configuration here
}

# A database
resource "aws_rds_instance" "db" {
  # configuration here  
}

# A DNS record
resource "cloudflare_record" "www" {
  # configuration here
}
```

### 2. Providers - The Connectors
Providers know how to talk to different services:

```hcl
# Configure cloud providers
provider "aws" {
  region = "us-west-2"
}

provider "cloudflare" {
  api_token = var.cloudflare_token
}

# Even works with local services
provider "docker" {
  host = "unix:///var/run/docker.sock"
}
```

### 3. Variables - Make It Reusable
```hcl
# variables.tf
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "environment" {
  description = "Environment name"
  type        = string
}

# Use in resources
resource "aws_instance" "web" {
  instance_type = var.instance_type
  
  tags = {
    Name        = "web-${var.environment}"
    Environment = var.environment
  }
}
```

### 4. Outputs - Get Information Back
```hcl
# outputs.tf
output "web_server_ip" {
  description = "Public IP of web server"
  value       = aws_instance.web.public_ip
}

output "database_endpoint" {
  description = "Database connection endpoint"
  value       = aws_rds_instance.db.endpoint
  sensitive   = true  # Don't show in logs
}
```

## Homelab Examples (Docker Provider)

### Example 1: Simple Container Setup
```hcl
# Configure Docker provider
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 2.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Pull nginx image
resource "docker_image" "nginx" {
  name = "nginx:latest"
}

# Create nginx container
resource "docker_container" "nginx" {
  image = docker_image.nginx.latest
  name  = "nginx-server"
  
  ports {
    internal = 80
    external = 8080
  }
  
  volumes {
    host_path      = abspath("./html")
    container_path = "/usr/share/nginx/html"
  }
}

# Output the container info
output "nginx_url" {
  value = "http://localhost:8080"
}
```

### Example 2: Complete Application Stack
```hcl
# variables.tf
variable "app_name" {
  description = "Application name"
  type        = string
  default     = "myapp"
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

# Network for containers
resource "docker_network" "app_network" {
  name = "${var.app_name}-network"
}

# Database
resource "docker_container" "postgres" {
  image = "postgres:14"
  name  = "${var.app_name}-db"
  
  env = [
    "POSTGRES_DB=${var.app_name}",
    "POSTGRES_USER=${var.app_name}",
    "POSTGRES_PASSWORD=${var.db_password}"
  ]
  
  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }
  
  networks_advanced {
    name = docker_network.app_network.name
  }
}

# Application
resource "docker_container" "app" {
  image = "myapp:latest"
  name  = "${var.app_name}-web"
  
  env = [
    "DATABASE_URL=postgresql://${var.app_name}:${var.db_password}@postgres:5432/${var.app_name}"
  ]
  
  ports {
    internal = 3000
    external = 8080
  }
  
  depends_on = [docker_container.postgres]
  
  networks_advanced {
    name = docker_network.app_network.name
  }
}

# Persistent volume for database
resource "docker_volume" "postgres_data" {
  name = "${var.app_name}-postgres-data"
}

# Outputs
output "app_url" {
  value = "http://localhost:8080"
}

output "database_volume" {
  value = docker_volume.postgres_data.name
}
```

## Cloud Provider Example (AWS)

### Basic Web Application Infrastructure
```hcl
# Configure AWS provider
provider "aws" {
  region = var.aws_region
}

# Data source to get latest Amazon Linux AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Security group for web server
resource "aws_security_group" "web_sg" {
  name_prefix = "web-sg-"
  
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "SSH"  
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = "web-security-group"
  }
}

# EC2 instance
resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type         = var.instance_type
  key_name              = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello from Terraform!</h1>" > /var/www/html/index.html
  EOF
  
  tags = {
    Name = "web-server"
  }
}

# Elastic IP for consistent public IP
resource "aws_eip" "web_eip" {
  instance = aws_instance.web.id
  vpc      = true
  
  tags = {
    Name = "web-server-eip"
  }
}
```

## Essential Commands

```bash
# Initialize Terraform (download providers)
terraform init

# Format code nicely
terraform fmt

# Validate configuration  
terraform validate

# Plan changes (dry run)
terraform plan

# Apply changes
terraform apply

# Apply without confirmation prompt
terraform apply -auto-approve

# Show current state
terraform show

# List all resources
terraform state list

# Destroy everything
terraform destroy

# Import existing resource
terraform import aws_instance.web i-1234567890abcdef0
```

## State Management

### What is State?
Terraform keeps track of what it created in a state file:

```json
{
  "version": 4,
  "terraform_version": "1.0.0",
  "resources": [
    {
      "mode": "managed",
      "type": "aws_instance",
      "name": "web",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "attributes": {
            "id": "i-1234567890abcdef0",
            "public_ip": "54.123.45.67"
          }
        }
      ]
    }
  ]
}
```

### Remote State (Production)
```hcl
# Store state in S3 (AWS)
terraform {
  backend "s3" {
    bucket = "my-terraform-state"
    key    = "prod/terraform.tfstate"
    region = "us-west-2"
    
    # Optional: state locking
    dynamodb_table = "terraform-locks"
  }
}
```

## Modules - Reusable Components

### Creating a Module
```hcl
# modules/web-server/main.tf
variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "name" {
  type = string
}

resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  
  tags = {
    Name = var.name
  }
}

output "public_ip" {
  value = aws_instance.web.public_ip
}
```

### Using a Module
```hcl
# main.tf
module "web_server_1" {
  source = "./modules/web-server"
  
  name          = "web-server-1"
  instance_type = "t2.micro"
}

module "web_server_2" {
  source = "./modules/web-server"
  
  name          = "web-server-2"
  instance_type = "t2.small"
}

output "web_server_1_ip" {
  value = module.web_server_1.public_ip
}
```

## Hands-On Exercises

### Exercise 1: Docker Infrastructure
Create a Terraform configuration that:
- Deploys the audiobookshelf stack
- Sets up networking
- Creates volumes for data persistence

### Exercise 2: Multi-Environment Setup
Create dev, staging, and prod environments using:
- Workspaces OR
- Separate directories with shared modules

### Exercise 3: Import Existing Infrastructure
Take some manually created resources and import them into Terraform management.

## Advanced Patterns

### Conditionals
```hcl
resource "aws_instance" "web" {
  count = var.create_instance ? 1 : 0
  
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.environment == "prod" ? "t3.large" : "t2.micro"
}
```

### For Loops
```hcl
# Create multiple instances
resource "aws_instance" "web" {
  for_each = var.instance_names
  
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"
  
  tags = {
    Name = each.value
  }
}

# Use in variables
variable "instance_names" {
  type = set(string)
  default = ["web-1", "web-2", "web-3"]
}
```

### Dynamic Blocks
```hcl
resource "aws_security_group" "web_sg" {
  name_prefix = "web-sg-"
  
  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      description = ingress.value.description
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}

variable "ingress_ports" {
  type = list(object({
    port        = number
    description = string
  }))
  default = [
    {
      port        = 80
      description = "HTTP"
    },
    {
      port        = 443
      description = "HTTPS"
    }
  ]
}
```

## Integration with Other Tools

### Terraform + Ansible
```hcl
# Generate Ansible inventory from Terraform
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tpl", {
    web_servers = aws_instance.web[*].public_ip
    db_servers  = aws_instance.db[*].private_ip
  })
  filename = "${path.module}/inventory.ini"
}

# Trigger Ansible after infrastructure is ready
resource "null_resource" "configure_servers" {
  triggers = {
    server_ids = join(",", aws_instance.web[*].id)
  }
  
  provisioner "local-exec" {
    command = "ansible-playbook -i inventory.ini site.yml"
  }
  
  depends_on = [local_file.ansible_inventory]
}
```

## Common Gotchas

### 1. State File Corruption
```bash
# Always backup state before major changes
cp terraform.tfstate terraform.tfstate.backup

# If state gets corrupted, restore from backup
mv terraform.tfstate.backup terraform.tfstate
```

### 2. Resource Dependencies
```hcl
# Explicit dependency
resource "aws_instance" "web" {
  depends_on = [aws_security_group.web_sg]
}

# Implicit dependency (preferred)
resource "aws_instance" "web" {
  vpc_security_group_ids = [aws_security_group.web_sg.id]
}
```

### 3. Sensitive Variables
```hcl
variable "db_password" {
  type      = string
  sensitive = true
}

# Use terraform.tfvars or environment variables
# TF_VAR_db_password=secret terraform apply
```

## Workspaces for Multiple Environments

```bash
# Create workspaces
terraform workspace new dev
terraform workspace new staging  
terraform workspace new prod

# Switch workspaces
terraform workspace select dev

# List workspaces
terraform workspace list

# Use workspace in configuration
resource "aws_instance" "web" {
  tags = {
    Name        = "web-${terraform.workspace}"
    Environment = terraform.workspace
  }
}
```

## Questions to Explore

- [ ] How do you handle secrets in Terraform?
- [ ] What's the difference between Terraform and CloudFormation?
- [ ] When should you use modules vs copying code?
- [ ] How do you test Terraform configurations?
- [ ] What's the best way to structure a large Terraform project?

## Next Steps

1. **Terragrunt** - DRY Terraform configurations
2. **Terraform Cloud** - Remote state and CI/CD
3. **Policy as Code** - Sentinel or OPA for governance
4. **Multi-cloud strategies** - Managing resources across providers

---
*Progress: Infrastructure that's documented, reproducible, and version controlled*