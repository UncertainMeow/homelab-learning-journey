# Docker Basics - Starting from Page 1

*Finally learning what Docker actually is*

## What Docker Actually Is (No BS Edition)

### The Problem Docker Solves

You know that feeling when:
- "It works on my machine" ™️
- Setting up a new environment takes 3 days and 47 Stack Overflow tabs
- Dependencies conflict and everything breaks
- Your carefully crafted setup dies when you update one thing

Docker solves this by **packaging everything together** - your app, its dependencies, and the environment it needs to run.

## Key Concepts

### 1. Images vs Containers
- **Image**: The blueprint (like a recipe)
- **Container**: The running instance (like the actual meal)

```bash
# Think of it like this:
docker images    # Show me all the recipes I have
docker ps        # Show me what's currently cooking
```

### 2. The Docker Lifecycle

```bash
# 1. Get a recipe (image)
docker pull nginx

# 2. Start cooking (run container)
docker run nginx

# 3. Check what's cooking
docker ps

# 4. Stop cooking
docker stop <container-id>
```

## Hands-On Exercises

### Exercise 1: Hello World (But Understand It)

```bash
docker run hello-world
```

**What actually happened?**
1. Docker looked for `hello-world` image locally
2. Didn't find it, so downloaded from Docker Hub
3. Created a new container from that image
4. Ran the default command
5. Container did its job and exited

### Exercise 2: Interactive Container

```bash
# Run Ubuntu and get a shell
docker run -it ubuntu bash

# Now you're inside Ubuntu! Try:
cat /etc/os-release
ls /
exit
```

### Exercise 3: Web Server

```bash
# Run nginx web server
docker run -p 8080:80 nginx

# Visit http://localhost:8080
# Press Ctrl+C to stop
```

**What `-p 8080:80` means:**
- Map port 8080 on your computer to port 80 inside the container
- Like a mail forwarding service for network traffic

## Common Docker Commands (The Essentials)

```bash
# Images
docker images                # List all images
docker pull <image>         # Download an image
docker rmi <image>          # Remove an image

# Containers
docker ps                   # Show running containers
docker ps -a               # Show all containers (including stopped)
docker run <image>         # Create and start a container
docker start <container>   # Start a stopped container
docker stop <container>    # Stop a running container
docker rm <container>      # Remove a stopped container

# Getting help
docker --help              # Main help
docker run --help          # Help for specific command
```

## Questions to Answer

- [ ] Why use containers instead of just installing software normally?
- [ ] What's the difference between `docker run` and `docker start`?
- [ ] When would you use `-it` flags?
- [ ] How do containers share the host OS kernel?

## Next Steps

1. **Docker Compose** - Making containers work together
2. **Volumes** - Where does data go?
3. **Networks** - How containers talk to each other
4. **Dockerfiles** - Creating your own images

---
*Progress: Understanding what those containers in my environment launcher actually do*