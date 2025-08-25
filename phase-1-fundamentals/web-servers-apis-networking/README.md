# Web Servers, APIs, and Network Layers - What They Actually Are

*Finally understanding how the internet actually works*

## The Big Picture First

### What Actually Happens When You Type a URL?

Let's trace `http://example.com/api/users` from your browser to the server and back:

```
1. DNS Resolution: "What's the IP of example.com?"
   Browser → DNS Server → "It's 93.184.216.34"

2. TCP Connection: "Let me connect to that server"
   Your Computer → Router → Internet → Server
   
3. HTTP Request: "GET /api/users please"
   Browser → Web Server
   
4. Application Processing: "Let me get those users"
   Web Server → Application → Database → Application
   
5. HTTP Response: "Here's your JSON data"
   Application → Web Server → Your Browser
   
6. Rendering: "Show me the pretty page"
   Browser processes HTML/CSS/JS
```

## The Stack (Bottom to Top)

### 1. Physical Layer
**What it is:** Actual wires, WiFi signals, fiber optic cables
**Your homelab:** Ethernet cables, WiFi, switch, router

### 2. Network Layer (IP)
**What it is:** Routing packets between different networks  
**Key concept:** Every device gets an IP address (like a postal address)

```bash
# See your IP address
ip addr show  # or ifconfig

# See your routing table
ip route show

# Ping something to test connectivity
ping 8.8.8.8
```

### 3. Transport Layer (TCP/UDP)
**What it is:** Making sure data gets delivered reliably
- **TCP:** Guaranteed delivery (web pages, email)
- **UDP:** Fast but no guarantees (video calls, gaming)

### 4. Application Layer (HTTP/HTTPS)
**What it is:** The actual web stuff we care about

## Web Servers Explained

### What is a Web Server?
A program that listens for HTTP requests and sends back responses.

**Popular web servers:**
- **NGINX:** Fast, good at serving static files and reverse proxy
- **Apache:** Very configurable, lots of modules
- **Caddy:** Auto HTTPS certificates, simple config
- **Node.js/Express:** JavaScript-based, good for APIs

### Basic Web Server in Different Languages

**Python (simplest possible):**
```python
# save as server.py
from http.server import HTTPServer, SimpleHTTPRequestHandler
server = HTTPServer(('localhost', 8000), SimpleHTTPRequestHandler)
server.serve_forever()
```

**Run it:** `python server.py` then visit `http://localhost:8000`

**Node.js:**
```javascript
// save as server.js
const http = require('http');
http.createServer((req, res) => {
    res.writeHead(200, {'Content-Type': 'text/html'});
    res.end('<h1>Hello World!</h1>');
}).listen(8000);
```

## APIs Demystified

### What's an API?
**Application Programming Interface** - a way for programs to talk to each other.

**REST API Example:**
```
GET    /api/users          # Get all users
GET    /api/users/123      # Get user with ID 123
POST   /api/users          # Create a new user
PUT    /api/users/123      # Update user 123
DELETE /api/users/123      # Delete user 123
```

### Testing APIs with curl

```bash
# GET request
curl http://jsonplaceholder.typicode.com/users

# POST request (create something)
curl -X POST http://httpbin.org/post \
     -H "Content-Type: application/json" \
     -d '{"name": "test"}'

# With authentication
curl -H "Authorization: Bearer your-token" \
     http://api.example.com/users
```

## Networking Concepts for Homelabbers

### Ports - What Are They Really?

Think of IP addresses as apartment buildings, and ports as apartment numbers:
- `192.168.1.100:22` = Building 100, apartment 22 (SSH)
- `192.168.1.100:80` = Building 100, apartment 80 (HTTP)
- `192.168.1.100:443` = Building 100, apartment 443 (HTTPS)

**Common ports to remember:**
- 22: SSH
- 80: HTTP
- 443: HTTPS
- 3306: MySQL
- 5432: PostgreSQL
- 6379: Redis
- 8080: Alternative HTTP (development)

### NAT and Port Forwarding

**The Problem:** Your homelab is behind a router with one public IP
**The Solution:** Port forwarding tells your router where to send traffic

```
Internet → Your Router (public IP) → Your Homelab Server (private IP)
         Port 443 forwards to   → 192.168.1.100:443
```

### Reverse Proxy (The Magic Tool)

**What it does:** One server that forwards requests to different internal servers

```
Client requests domain1.com → Reverse Proxy → Internal Server A
Client requests domain2.com → Reverse Proxy → Internal Server B
Client requests domain3.com → Reverse Proxy → Internal Server C
```

**Why it's amazing:**
- Multiple services on one public IP
- SSL termination in one place
- Load balancing
- Security (hide internal structure)

## Hands-On Exercises

### Exercise 1: Simple Static Web Server
```bash
# Create a simple HTML file
echo "<h1>My Homelab Page</h1>" > index.html

# Serve it with Python
python3 -m http.server 8000

# Visit http://localhost:8000
```

### Exercise 2: NGINX Reverse Proxy
```yaml
# docker-compose.yml
version: '3'
services:
  nginx:
    image: nginx
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      
  app1:
    image: httpd
    ports:
      - "8001:80"
      
  app2:  
    image: nginx
    ports:
      - "8002:80"
```

### Exercise 3: API Testing
```bash
# Test a real API
curl https://api.github.com/users/octocat

# Pretty format the JSON
curl https://api.github.com/users/octocat | jq .

# Check what headers are being sent
curl -I https://github.com
```

## Network Troubleshooting Toolkit

```bash
# Check if a port is open
nmap -p 80,443 example.com

# Trace the route packets take
traceroute google.com

# Check what's listening on what ports
netstat -tulpn | grep :80

# Test DNS resolution
nslookup example.com
dig example.com

# Check network connectivity
ping 8.8.8.8
```

## Questions to Research

- [ ] What's the difference between a web server and an application server?
- [ ] Why do we need reverse proxies in homelab setups?
- [ ] How does HTTPS/TLS actually work?
- [ ] What's the difference between Layer 4 and Layer 7 load balancing?
- [ ] How does DNS work in detail?

## Next Steps

1. **Docker Networking** - How containers talk to each other
2. **Reverse Proxy Setup** - Traefik or NGINX for your homelab
3. **SSL Certificates** - Let's Encrypt and certificate management
4. **Monitoring** - How to see what's actually happening

---
*Progress: Understanding why containers need port mapping and what reverse proxies actually do*