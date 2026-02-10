#!/bin/bash
# =============================================================================
# Form Filler Automation - VPS Deployment Script
# =============================================================================
# This script builds and deploys the Form Filler application on a VPS server
# using Docker. Run this script on your VPS server.
#
# Usage:
#   chmod +x deploy.sh
#   sudo ./deploy.sh
# =============================================================================

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="/opt/form-filler"
CONTAINER_NAME="form-filler-app"
IMAGE_NAME="form-filler"

# =============================================================================
# Helper Functions
# =============================================================================

print_header() {
    echo ""
    echo -e "${BLUE}============================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# =============================================================================
# Pre-flight Checks
# =============================================================================

print_header "Form Filler - VPS Deployment"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run as root or with sudo"
    exit 1
fi

print_success "Running with root privileges"

# =============================================================================
# Docker Installation Check
# =============================================================================

print_header "Checking Docker Installation"

if ! command -v docker &> /dev/null; then
    print_warning "Docker not found. Installing..."
    
    # Update package index
    apt-get update
    
    # Install prerequisites
    apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Set up stable repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Install Docker Engine
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    # Start and enable Docker
    systemctl start docker
    systemctl enable docker
    
    print_success "Docker installed successfully"
else
    print_success "Docker is already installed"
fi

# Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    print_warning "Docker Compose not found. Installing..."
    curl -L "https://github.com/docker/compose/releases/download/v2.23.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    print_success "Docker Compose installed successfully"
else
    print_success "Docker Compose is already installed"
fi

# Verify Docker is running
if ! docker info &> /dev/null; then
    print_error "Docker daemon is not running"
    exit 1
fi

print_success "Docker daemon is running"

# =============================================================================
# Project Setup
# =============================================================================

print_header "Setting Up Project Directory"

# Create project directory
mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

print_success "Project directory: $PROJECT_DIR"

# =============================================================================
# File Validation
# =============================================================================

print_header "Validating Required Files"

REQUIRED_FILES=(
    "Dockerfile"
    "docker-compose.yml"
    "requirements.txt"
    "auto_contact_form.py"
    "form-automation-484413-489b8d00026a.json"
)

MISSING_FILES=()

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "$PROJECT_DIR/$file" ]; then
        MISSING_FILES+=("$file")
        print_error "Missing: $file"
    else
        print_success "Found: $file"
    fi
done

if [ ${#MISSING_FILES[@]} -ne 0 ]; then
    print_header "ERROR: Missing Files"
    print_error "The following files are missing:"
    printf '  - %s\n' "${MISSING_FILES[@]}"
    echo ""
    print_info "Please upload all required files to: $PROJECT_DIR"
    exit 1
fi

print_success "All required files are present"

# =============================================================================
# Cleanup Old Containers
# =============================================================================

print_header "Cleaning Up Old Containers"

# Stop and remove old container
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    print_info "Stopping old container: $CONTAINER_NAME"
    docker stop "$CONTAINER_NAME" 2>/dev/null || true
    docker rm "$CONTAINER_NAME" 2>/dev/null || true
    print_success "Old container removed"
else
    print_info "No old container found"
fi

# Remove old images
if docker images --format '{{.Repository}}' | grep -q "^${IMAGE_NAME}$"; then
    print_info "Removing old image: $IMAGE_NAME"
    docker rmi "$IMAGE_NAME" 2>/dev/null || true
    print_success "Old image removed"
fi

# Prune unused containers
print_info "Pruning unused containers..."
docker container prune -f &> /dev/null || true
print_success "Cleanup complete"

# =============================================================================
# Build Docker Image
# =============================================================================

print_header "Building Docker Image"

print_info "This may take 5-10 minutes depending on your server..."
echo ""

# Build the image
cd "$PROJECT_DIR"
if docker-compose build --no-cache; then
    print_success "Docker image built successfully"
else
    print_error "Docker build failed"
    exit 1
fi

# =============================================================================
# Run Container
# =============================================================================

print_header "Starting Container"

# Run the container
cd "$PROJECT_DIR"
docker-compose up --abort-on-container-exit --remove-orphans

EXIT_CODE=$?

# =============================================================================
# Post-Execution Cleanup
# =============================================================================

print_header "Post-Execution Cleanup"

# Stop and remove container
docker-compose down --remove-orphans 2>/dev/null || true
docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

# Show final status
print_success "Cleanup complete"

# =============================================================================
# Summary
# =============================================================================

print_header "Deployment Summary"

print_info "Container Name: $CONTAINER_NAME"
print_info "Project Directory: $PROJECT_DIR"
print_info "Exit Code: $EXIT_CODE"

if [ $EXIT_CODE -eq 0 ]; then
    print_success "Deployment completed successfully!"
else
    print_warning "Container exited with code: $EXIT_CODE"
fi

# Show container status
echo ""
print_info "Container Status:"
docker ps -a --filter "name=form-filler" --format "table {{.Names}}\t{{.Status}}\t{{.CreatedAt}}"

echo ""
print_header "Deployment Complete"
