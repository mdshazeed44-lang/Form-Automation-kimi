# Form Filler Automation - VPS Deployment Guide

Complete production-ready deployment package for running Form Filler on a VPS server using Docker.

---

## 📁 Files Included

| File | Description |
|------|-------------|
| `Dockerfile` | Docker image configuration with all dependencies |
| `docker-compose.yml` | Docker Compose configuration |
| `auto_contact_form.py` | Main application (VPS optimized with headless mode) |
| `requirements.txt` | Python dependencies |
| `deploy.sh` | One-click deployment script |
| `.dockerignore` | Files to exclude from Docker build |

---

## 🚀 Quick Deployment (Recommended)

### Step 1: Upload Files to VPS

Upload all files to your VPS (e.g., `/opt/form-filler/`):

```bash
# From your local machine
scp Dockerfile docker-compose.yml requirements.txt auto_contact_form.py form-automation-484413-489b8d00026a.json deploy.sh .dockerignore user@your-vps-ip:/opt/form-filler/
```

### Step 2: Run Deployment Script

```bash
# SSH into your VPS
ssh user@your-vps-ip

# Navigate to project directory
cd /opt/form-filler

# Make script executable and run
chmod +x deploy.sh
sudo ./deploy.sh
```

That's it! The script will:
- Install Docker (if not present)
- Build the Docker image
- Run the container
- Clean up after completion

---

## 🔧 Manual Deployment

If you prefer manual deployment:

```bash
# 1. Navigate to project directory
cd /opt/form-filler

# 2. Build Docker image
docker-compose build --no-cache

# 3. Run container
docker-compose up

# 4. Clean up after completion
docker-compose down
```

---

## ⚙️ Configuration Changes Made

### 1. **Dockerfile** (NEW FILE)
- Based on `python:3.11-slim`
- Installs all Chrome/Chromium system dependencies
- Installs Playwright browsers
- Optimized for production

### 2. **auto_contact_form.py** (MODIFIED)
- **Line 102**: `HEADLESS = True` (was `False`)
  - Required for VPS (no display/GUI)
- Removed emoji characters for better terminal compatibility
- Clean output formatting

### 3. **docker-compose.yml** (CLEANED)
- Removed unnecessary `DISPLAY` environment variable
- Added security options
- Proper resource limits

---

## 📋 Requirements

### VPS Requirements
- **OS**: Ubuntu 20.04+ / Debian 11+ / CentOS 8+
- **RAM**: Minimum 2GB (4GB recommended)
- **CPU**: 1 core minimum
- **Disk**: 5GB free space
- **Docker**: 20.10+ (auto-installed by script)

### Required Files in Project Directory
```
/opt/form-filler/
├── Dockerfile
├── docker-compose.yml
├── requirements.txt
├── auto_contact_form.py
├── form-automation-484413-489b8d00026a.json
├── deploy.sh
└── .dockerignore
```

---

## 🐳 Docker Commands Reference

```bash
# Build image
docker-compose build

# Run container
docker-compose up

# Run in detached mode
docker-compose up -d

# View logs
docker-compose logs -f

# Stop container
docker-compose down

# View running containers
docker ps

# View all containers
docker ps -a

# Remove container
docker rm form-filler-app

# Remove image
docker rmi form-filler

# Clean up system
docker system prune -a
```

---

## 🐛 Troubleshooting

### Error: "Cannot connect to Docker daemon"
```bash
# Start Docker service
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group (optional)
sudo usermod -aG docker $USER
# Then logout and login again
```

### Error: "Executable doesn't exist at /root/.cache/ms-playwright"
```bash
# Rebuild with no cache
docker-compose build --no-cache
```

### Error: "Out of memory"
```bash
# Increase memory limit in docker-compose.yml
mem_limit: 4g  # Change from 2g to 4g
```

### Container exits immediately
```bash
# Check logs
docker-compose logs

# Run with interactive mode for debugging
docker-compose run --rm form-filler bash
```

---

## 📊 Monitoring

```bash
# View container stats
docker stats form-filler-app

# View container logs
docker logs form-filler-app

# Follow logs in real-time
docker logs -f form-filler-app
```

---

## 🔒 Security Notes

1. **Google Credentials**: Keep `form-automation-484413-489b8d00026a.json` secure
2. **Container**: Runs with `no-new-privileges` for security
3. **Network**: Container has no special network privileges
4. **Resources**: Memory and CPU limits are enforced

---

## 📝 Test Mode

To test with a single website:

```bash
# Run in test mode
docker-compose run --rm form-filler python auto_contact_form.py --test https://example.com/contact

# With custom data
docker-compose run --rm form-filler python auto_contact_form.py --test https://example.com/contact --name "Test User" --email "test@example.com"
```

---

## 🔄 Updating the Application

```bash
cd /opt/form-filler

# Pull latest code (if using git)
git pull

# Or upload new files

# Rebuild and restart
sudo ./deploy.sh
```

---

## 📞 Support

If you encounter issues:
1. Check the logs: `docker-compose logs`
2. Verify all files are present
3. Ensure Docker is running: `sudo systemctl status docker`
4. Check system resources: `free -h` and `df -h`

---

## ✅ Deployment Checklist

- [ ] All files uploaded to VPS
- [ ] `form-automation-484413-489b8d00026a.json` is present
- [ ] Docker is installed and running
- [ ] Run `sudo ./deploy.sh`
- [ ] Monitor logs for errors
- [ ] Verify successful completion
