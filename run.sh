#!/bin/bash

###############################################################################
# Fake Job Detector - Unified Setup & Run Script
# 
# First run: Sets up all environments and dependencies
# Subsequent runs: Starts the application
#
# Usage:
#   ./run.sh          # Start the app (setup on first run)
#   ./run.sh setup    # Force setup (reinstall dependencies)
#   ./run.sh help     # Show this help message
###############################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$PROJECT_DIR/backend"
FRONTEND_DIR="$PROJECT_DIR/frontend"
SETUP_MARKER="$PROJECT_DIR/.setup_done"

# Function to print colored output
print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if running on Windows (Git Bash, WSL, etc.)
detect_os() {
    if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
        echo "windows"
    elif grep -q "Microsoft" /proc/version 2>/dev/null; then
        echo "wsl"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        echo "linux"
    fi
}

OS_TYPE=$(detect_os)
print_info "Detected OS: $OS_TYPE"

# Activate Python venv based on OS
activate_venv() {
    if [[ "$OS_TYPE" == "windows" || "$OS_TYPE" == "wsl" ]]; then
        source "$BACKEND_DIR/.venv/Scripts/activate"
    else
        source "$BACKEND_DIR/.venv/bin/activate"
    fi
}

# Function to show help
show_help() {
    cat << 'EOF'
╔════════════════════════════════════════════════════════════╗
║   Fake Job Detector - Setup & Run Script                  ║
╚════════════════════════════════════════════════════════════╝

USAGE:
  ./run.sh              Start the app (setup on first run)
  ./run.sh setup        Force re-setup (reinstall dependencies)
  ./run.sh backend      Start only backend (port 8000)
  ./run.sh frontend     Start only frontend (port 8080)
  ./run.sh help         Show this help message

FEATURES:
  • Automatic environment detection (Windows/Mac/Linux)
  • First-run automatic setup
  • Virtual environment management
  • Dependency installation
  • Maven build for frontend
  • Concurrent backend/frontend execution

REQUIREMENTS:
  • Python 3.8+
  • Java 21
  • Maven 3.6+
  • Git Bash (Windows) or native bash (Mac/Linux)

PORTS:
  • Backend: http://localhost:8000 (FastAPI)
  • Frontend: http://localhost:8080 (Spring Boot)

ENDPOINTS:
  • Frontend: http://localhost:8080
  • Backend API: http://localhost:8000/docs
  • Health: http://localhost:8000/health

For more information, see README.md
EOF
}

# Function to setup backend
setup_backend() {
    print_header "Setting up Backend (Python/FastAPI)"
    
    if [ ! -d "$BACKEND_DIR" ]; then
        print_error "Backend directory not found: $BACKEND_DIR"
        exit 1
    fi

    cd "$BACKEND_DIR"
    
    # Check Python version
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is not installed. Please install Python 3.8 or later."
        exit 1
    fi
    
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    print_info "Found Python $PYTHON_VERSION"
    
    # Create virtual environment
    print_info "Creating Python virtual environment..."
    python3 -m venv .venv
    print_success "Virtual environment created"
    
    # Activate and upgrade pip
    activate_venv
    print_info "Upgrading pip..."
    pip install --upgrade pip setuptools wheel > /dev/null 2>&1
    
    # Install dependencies
    print_info "Installing Python dependencies from requirements.txt..."
    pip install -r requirements.txt
    print_success "Python dependencies installed"
    
    cd "$PROJECT_DIR"
}

# Function to setup frontend
setup_frontend() {
    print_header "Setting up Frontend (Java/Spring Boot)"
    
    if [ ! -d "$FRONTEND_DIR" ]; then
        print_error "Frontend directory not found: $FRONTEND_DIR"
        exit 1
    fi

    cd "$FRONTEND_DIR"
    
    # Check Java version
    if ! command -v java &> /dev/null; then
        print_error "Java is not installed. Please install Java 21 or later."
        exit 1
    fi
    
    JAVA_VERSION=$(java -version 2>&1 | grep -oP 'version "\K[^"]*' | head -1)
    print_info "Found Java $JAVA_VERSION"
    
    # Check Maven
    if ! command -v mvn &> /dev/null; then
        print_error "Maven is not installed. Please install Maven 3.6 or later."
        exit 1
    fi
    
    MVN_VERSION=$(mvn -version 2>&1 | grep "Apache Maven" | awk '{print $3}')
    print_info "Found Maven $MVN_VERSION"
    
    # Build frontend
    print_info "Building frontend with Maven..."
    mvn clean package -DskipTests -q
    print_success "Frontend built successfully"
    
    cd "$PROJECT_DIR"
}

# Function to perform initial setup
initial_setup() {
    print_header "🚀 Initial Setup - First Time Configuration"
    
    print_warning "This is your first run. Setting up everything..."
    echo ""
    
    # Setup backend
    setup_backend
    
    # Setup frontend
    setup_frontend
    
    # Create marker file
    touch "$SETUP_MARKER"
    
    print_header "✅ Setup Complete!"
    echo "Everything is configured and ready to run."
    echo ""
}

# Function to start backend
start_backend() {
    print_header "Starting Backend (FastAPI on port 8000)"
    
    if [ ! -d "$BACKEND_DIR/.venv" ]; then
        print_error "Backend virtual environment not found. Run setup first."
        exit 1
    fi
    
    cd "$BACKEND_DIR"
    activate_venv
    
    print_info "Starting FastAPI server..."
    print_info "Backend available at: http://localhost:8000"
    print_info "API docs available at: http://localhost:8000/docs"
    echo ""
    
    uvicorn app.main:app --reload --port 8000 --host 0.0.0.0
}

# Function to start frontend
start_frontend() {
    print_header "Starting Frontend (Spring Boot on port 8080)"
    
    if [ ! -f "$FRONTEND_DIR/target/classes" ]; then
        print_error "Frontend not built. Run setup first."
        exit 1
    fi
    
    cd "$FRONTEND_DIR"
    
    print_info "Starting Spring Boot application..."
    print_info "Frontend available at: http://localhost:8080"
    echo ""
    
    mvn spring-boot:run
}

# Function to start both services
start_all() {
    print_header "🎯 Fake Job Detector - All Systems"
    
    print_info "Starting both Backend and Frontend..."
    echo ""
    
    # Start backend in background
    {
        start_backend
    } &
    BACKEND_PID=$!
    
    # Give backend time to start
    sleep 3
    
    # Start frontend in foreground
    {
        start_frontend
    }
    FRONTEND_PID=$!
    
    # Wait for both processes
    wait $BACKEND_PID $FRONTEND_PID
}

# Function to check if setup is needed
needs_setup() {
    if [ ! -f "$SETUP_MARKER" ]; then
        return 0 # needs setup
    fi
    
    if [ ! -d "$BACKEND_DIR/.venv" ]; then
        return 0 # needs setup
    fi
    
    if [ ! -f "$FRONTEND_DIR/target/classes" ]; then
        return 0 # needs setup
    fi
    
    return 1 # no setup needed
}

# Main script logic
main() {
    case "${1:-}" in
        "help"|"-h"|"--help")
            show_help
            exit 0
            ;;
        "setup")
            # Force setup
            rm -f "$SETUP_MARKER"
            if needs_setup; then
                initial_setup
            fi
            start_all
            ;;
        "backend")
            if needs_setup; then
                initial_setup
            fi
            start_backend
            ;;
        "frontend")
            if needs_setup; then
                initial_setup
            fi
            start_frontend
            ;;
        *)
            # Default: check if setup needed, then start all
            if needs_setup; then
                initial_setup
            fi
            
            print_header "🎯 Fake Job Detector - All Systems"
            print_info "Starting both Backend (port 8000) and Frontend (port 8080)..."
            echo ""
            print_info "Press Ctrl+C to stop all services"
            echo ""
            
            # Start backend in background
            start_backend &
            BACKEND_PID=$!
            
            # Give backend time to start
            sleep 3
            
            # Start frontend in foreground
            start_frontend
            FRONTEND_PID=$!
            
            # Cleanup on exit
            trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; echo -e '\n${GREEN}✓ Shutdown complete${NC}'" EXIT
            
            wait
            ;;
    esac
}

# Run main function
main "$@"
