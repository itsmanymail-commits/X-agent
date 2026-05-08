#!/bin/bash
# =============================================================================
# PulseWire Twitter Agent - Setup Script
# =============================================================================
# This script sets up the entire local environment
# Run: chmod +x setup.sh && ./setup.sh
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Print banner
print_banner() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║           PulseWire Twitter Agent - Setup                      ║"
    echo "║           Local-First Browser Automation System                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    local missing=()
    
    if ! command_exists docker; then
        missing+=("docker")
    fi
    
    if ! command_exists docker-compose; then
        missing+=("docker-compose")
    fi
    
    if ! command_exists node; then
        log_warning "Node.js not found. You'll need it for local development."
    fi
    
    if ! command_exists npm; then
        log_warning "npm not found. You'll need it for local development."
    fi
    
    if [ ${#missing[@]} -ne 0 ]; then
        log_error "Missing required tools: ${missing[*]}"
        log_info "Please install Docker and Docker Compose first:"
        log_info "  - Docker: https://docs.docker.com/get-docker/"
        log_info "  - Docker Compose: https://docs.docker.com/compose/install/"
        exit 1
    fi
    
    log_success "All prerequisites met!"
}

# Setup environment file
setup_env() {
    log_info "Setting up environment configuration..."
    
    if [ -f .env ]; then
        log_warning ".env file already exists. Skipping creation."
        read -p "Do you want to recreate it? (y/N): " recreate
        if [[ ! $recreate =~ ^[Yy]$ ]]; then
            return
        fi
    fi
    
    cp .env.example .env
    
    log_info "Please configure your Twitter credentials in .env file"
    log_info "Opening .env for editing..."
    
    if command_exists nano; then
        nano .env
    elif command_exists vim; then
        vim .env
    elif command_exists code; then
        code .env
    else
        log_warning "No editor found. Please manually edit .env file"
    fi
}

# Create directories
create_directories() {
    log_info "Creating directory structure..."
    
    mkdir -p logs
    mkdir -p twitter-agent/logs
    mkdir -p twitter-agent/twitter-profile
    mkdir -p n8n-workflows/backup
    
    log_success "Directories created"
}

# Start infrastructure
start_infrastructure() {
    log_info "Starting infrastructure services..."
    
    docker-compose up -d db rest redis
    
    log_info "Waiting for database to be ready..."
    sleep 10
    
    # Wait for PostgreSQL
    until docker-compose exec -T db pg_isready -U postgres > /dev/null 2>&1; do
        log_info "Waiting for PostgreSQL..."
        sleep 2
    done
    
    log_success "Database is ready!"
}

# Run database migrations
run_migrations() {
    log_info "Running database migrations..."
    
    docker-compose exec -T db psql -U postgres -d postgres < supabase/migrations/001_initial_schema.sql
    
    log_success "Migrations completed!"
}

# Build and start agent
build_agent() {
    log_info "Building Twitter agent..."
    
    cd twitter-agent
    npm install
    cd ..
    
    docker-compose build agent
    
    log_success "Agent built successfully!"
}

# Start n8n
start_n8n() {
    log_info "Starting n8n..."
    
    docker-compose up -d n8n
    
    log_info "Waiting for n8n to be ready..."
    sleep 15
    
    log_success "n8n is running at http://localhost:5678"
}

# Print status
print_status() {
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                    Setup Complete!                             ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    log_info "Services Status:"
    echo ""
    echo "  Database (PostgreSQL):  postgres://localhost:5432"
    echo "  REST API (PostgREST):   http://localhost:54321"
    echo "  n8n Workflows:          http://localhost:5678"
    echo "  pgAdmin (optional):     http://localhost:5050"
    echo ""
    log_info "Default Credentials:"
    echo ""
    echo "  n8n:        admin / changeme (from .env)"
    echo "  pgAdmin:    admin@pulsewire.local / admin"
    echo ""
    log_info "Next Steps:"
    echo ""
    echo "  1. Configure .env with your Twitter credentials"
    echo "  2. Start the agent: docker-compose up -d agent"
    echo "  3. Open n8n and import workflows from n8n-workflows/"
    echo "  4. Add your API credentials in n8n (OpenAI, Slack, etc.)"
    echo "  5. Activate workflows"
    echo ""
    log_info "Useful Commands:"
    echo ""
    echo "  View logs:        docker-compose logs -f agent"
    echo "  Stop all:         docker-compose down"
    echo "  Restart agent:    docker-compose restart agent"
    echo "  Database shell:   docker-compose exec db psql -U postgres"
    echo ""
}

# Main setup flow
main() {
    print_banner
    
    check_prerequisites
    create_directories
    setup_env
    start_infrastructure
    run_migrations
    build_agent
    start_n8n
    
    print_status
}

# Run main function
main "$@"
