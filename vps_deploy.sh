#!/bin/bash

# VPS Deployment Script for Form Filler
# Run this on your VPS server

set -e

echo "🚀 Form Filler - VPS Deployment"
echo "================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="/opt/form-filler"
CONTAINER_NAME="form-filler-app"

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Step 1: Check if running as root
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run as root or with sudo"
    exit 1
fi

# Step 2: Check Docker installation
if ! command -v docker &> /dev/null; then
    print_status "Docker not found. Installing..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    systemctl start docker
    systemctl enable docker
else
    print_status "Docker is installed"
fi

# Step 3: Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    print_status "Docker Compose not found. Installing..."
    curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
else
    print_status "Docker Compose is installed"
fi

# Step 4: Create project directory
echo ""
print_status "Setting up project directory: $PROJECT_DIR"
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

# Step 5: Check if all required files exist
echo ""
print_status "Checking required files..."

REQUIRED_FILES=("Dockerfile" "docker-compose.yml" "requirements.txt" "auto_contact_form.py" "form-automation-484413-489b8d00026a.json")
MISSING_FILES=()

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        MISSING_FILES+=("$file")
    fi
done

if [ ${#MISSING_FILES[@]} -ne 0 ]; then
    print_error "Missing files: ${MISSING_FILES[*]}"
    echo "Please upload all required files to $PROJECT_DIR"
    exit 1
fi

print_status "All required files present"

# Step 6: Fix permissions
echo ""
print_status "Setting permissions..."
chmod 644 "$PROJECT_DIR/form-automation-484413-489b8d00026a.json"

# Step 7: Cleanup old containers
echo ""
print_status "Cleaning up old containers..."
docker rm -f "$CONTAINER_NAME" 2>/dev/null || true
docker container prune -f 2>/dev/null || true

# Step 8: Build Docker image
echo ""
print_status "Building Docker image..."
docker-compose build --no-cache

# Step 9: Run the container
echo ""
print_status "Starting container..."
docker-compose up --abort-on-container-exit --remove-orphans

# Step 10: Cleanup
echo ""
print_status "Cleaning up..."
docker-compose down --remove-orphans 2>/dev/null || true
docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

# Step 11: Show final status
echo ""
echo "================================"
print_status "Deployment Complete!"
echo "================================"
echo ""
docker ps -a --filter "name=form-filler" --format "table {{.Names}}\t{{.Status}}\t{{.CreatedAt}}"
