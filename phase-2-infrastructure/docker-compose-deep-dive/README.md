# Docker Compose Deep Dive - Making Containers Play Nice

*Moving from "docker run" chaos to organized multi-container setups*

## Why Docker Compose Exists

### The Problem
```bash
# Running a WordPress setup manually:
docker run -d --name mysql -e MYSQL_ROOT_PASSWORD=secret mysql
docker run -d --name wordpress -p 8080:80 --link mysql:mysql wordpress
```

**Issues:**
- Hard to remember all the flags
- No easy way to recreate the setup  
- Container dependencies are unclear
- Environment variables scattered everywhere

### The Solution: docker-compose.yml

```yaml
version: '3.8'
services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: secret
      MYSQL_DATABASE: wordpress
    volumes:
      - mysql_data:/var/lib/mysql
      
  wordpress:
    image: wordpress
    ports:
      - "8080:80"
    environment:
      WORDPRESS_DB_HOST: mysql
      WORDPRESS_DB_PASSWORD: secret
    depends_on:
      - mysql
      
volumes:
  mysql_data:
```

**Now it's:** `docker-compose up -d` and everything just works!

## Core Concepts

### 1. Services
Each service = one container in your application stack

```yaml
services:
  web:        # Service name (becomes hostname)
    image: nginx
  database:   # Another service
    image: postgres
  redis:      # Cache service  
    image: redis
```

### 2. Networks
Docker Compose automatically creates a network for your services:

```yaml
# Services can talk to each other by service name:
# web container can reach: http://database:5432
# database container can reach: http://redis:6379
```

### 3. Volumes
Persistent storage that survives container restarts:

```yaml
volumes:
  postgres_data:      # Named volume
  
services:
  db:
    image: postgres
    volumes:
      - postgres_data:/var/lib/postgresql/data  # Named volume
      - ./backups:/backups                      # Host directory
      - /etc/passwd:/etc/passwd:ro             # Read-only mount
```

### 4. Environment Variables
Configuration that changes between environments:

```yaml
services:
  app:
    image: myapp
    environment:
      - DATABASE_URL=postgresql://user:pass@db:5432/mydb
      - DEBUG=false
    env_file:
      - .env          # Load from file
```

## Real Homelab Examples

### Example 1: Media Server Stack

```yaml
# docker-compose.yml for media server
version: '3.8'

services:
  plex:
    image: plexinc/pms-docker
    ports:
      - "32400:32400"
    environment:
      - PLEX_CLAIM=claim-your-token-here
    volumes:
      - ./plex/config:/config
      - ./media:/data
      - /tmp:/tmp
    restart: unless-stopped

  sonarr:
    image: linuxserver/sonarr
    ports:
      - "8989:8989"
    environment:
      - PUID=1000
      - PGID=1000
    volumes:
      - ./sonarr:/config
      - ./downloads:/downloads
      - ./tv:/tv
    restart: unless-stopped

  radarr:
    image: linuxserver/radarr
    ports:
      - "7878:7878"
    environment:
      - PUID=1000
      - PGID=1000
    volumes:
      - ./radarr:/config
      - ./downloads:/downloads
      - ./movies:/movies
    restart: unless-stopped

  jackett:
    image: linuxserver/jackett
    ports:
      - "9117:9117"
    environment:
      - PUID=1000
      - PGID=1000
    volumes:
      - ./jackett:/config
    restart: unless-stopped

networks:
  default:
    external: true
    name: media-network
```

### Example 2: Development Stack

```yaml
# Full development environment
version: '3.8'

services:
  # Web application
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=development
      - DATABASE_URL=postgresql://dev:secret@postgres:5432/myapp
      - REDIS_URL=redis://redis:6379
    volumes:
      - .:/app
      - /app/node_modules  # Anonymous volume for node_modules
    depends_on:
      - postgres
      - redis

  # Database
  postgres:
    image: postgres:14
    environment:
      - POSTGRES_DB=myapp
      - POSTGRES_USER=dev
      - POSTGRES_PASSWORD=secret
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql
    ports:
      - "5432:5432"

  # Cache
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

  # Reverse proxy
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - app

volumes:
  postgres_data:
  redis_data:
```

## Advanced Features

### Health Checks
Make sure services are actually ready:

```yaml
services:
  web:
    image: myapp
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
```

### Scaling Services
Run multiple instances:

```bash
# Scale web service to 3 instances
docker-compose up -d --scale web=3
```

### Override Files
Different configs for different environments:

```yaml
# docker-compose.override.yml (automatically loaded)
services:
  app:
    environment:
      - DEBUG=true
    volumes:
      - .:/app  # Mount source code for development
```

### Secrets Management
Keep sensitive data secure:

```yaml
# docker-compose.yml
version: '3.8'
services:
  app:
    image: myapp
    secrets:
      - db_password
      - api_key

secrets:
  db_password:
    file: ./secrets/db_password.txt
  api_key:
    external: true
```

## Essential Commands

```bash
# Start everything
docker-compose up -d

# View logs
docker-compose logs -f        # All services
docker-compose logs web       # Specific service

# Execute commands in running containers
docker-compose exec web bash
docker-compose exec db psql -U postgres

# Scale services
docker-compose up -d --scale worker=3

# Rebuild images
docker-compose build
docker-compose up -d --build

# Stop everything
docker-compose down

# Stop and remove volumes
docker-compose down -v

# View configuration
docker-compose config
```

## Networking Deep Dive

### Default Network Behavior
```yaml
# All services can reach each other by service name
services:
  web:
    # Can reach: http://api:3000, http://db:5432
  api:
    # Can reach: http://web:80, http://db:5432  
  db:
    # Can reach: http://web:80, http://api:3000
```

### Custom Networks
```yaml
networks:
  frontend:
  backend:
    
services:
  web:
    networks:
      - frontend
      - backend
  api:
    networks:
      - backend
  db:
    networks:
      - backend
```

## Hands-On Exercises

### Exercise 1: WordPress + MySQL
Set up the classic WordPress example and understand how the services communicate.

### Exercise 2: Monitoring Stack
Create a monitoring setup with:
- Prometheus (metrics)
- Grafana (dashboards)  
- Node Exporter (system metrics)
- Alert Manager (notifications)

### Exercise 3: Your Own API + Database
Build a simple API that connects to a database, with a reverse proxy in front.

## Common Patterns and Best Practices

### 1. Use .env Files
```bash
# .env file
POSTGRES_PASSWORD=super-secret
API_VERSION=1.2.3
```

### 2. Named Volumes for Data
```yaml
volumes:
  postgres_data:    # Docker manages this
  # Instead of:
  # - ./data:/var/lib/postgresql/data  # Host directory
```

### 3. Health Checks for Dependencies
```yaml
depends_on:
  db:
    condition: service_healthy
```

### 4. Restart Policies
```yaml
services:
  app:
    restart: unless-stopped  # Restart unless manually stopped
```

## Troubleshooting Guide

### Container Won't Start
```bash
# Check logs
docker-compose logs service-name

# Check if image exists
docker images

# Rebuild if needed
docker-compose build service-name
```

### Services Can't Talk to Each Other
```bash
# Check networks
docker network ls
docker network inspect project_default

# Test connectivity
docker-compose exec web ping db
```

### Port Already in Use
```bash
# Find what's using the port
lsof -i :8080
netstat -tulpn | grep :8080

# Use different port in compose file
ports:
  - "8081:80"  # Host port 8081, container port 80
```

## Questions to Explore

- [ ] How do you handle secrets in production?
- [ ] What's the difference between `depends_on` and `depends_on` with conditions?
- [ ] How do you update running services without downtime?
- [ ] When should you use multiple compose files vs one large file?
- [ ] How do you backup and restore Docker volumes?

## Next Steps

1. **Container Orchestration** - When you outgrow single-machine setups
2. **CI/CD Integration** - Automated deployments with compose
3. **Production Considerations** - Security, monitoring, backups
4. **Kubernetes** - The next level (when Docker Compose isn't enough)

---
*Progress: Moving from manual docker commands to reproducible, documented infrastructure*