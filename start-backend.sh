#!/bin/bash

################################################################################
# Fake Job Detector - Backend Only Launcher (Unix/Linux/Mac)
# Starts FastAPI server on port 8000
################################################################################

# Colors for output
GREEN='\033[92m'
YELLOW='\033[93m'
RED='\033[91m'
RESET='\033[0m'

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR" || exit

echo ""
echo "=============================================================================="
echo "  FAKE JOB DETECTOR - BACKEND LAUNCHER"
echo "=============================================================================="
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}[!] Error: Python 3 is not installed${RESET}"
    echo "Please install Python 3.8 or higher"
    exit 1
fi

# Check Python version
PYTHON_VERSION=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
echo -e "${YELLOW}[*] Python version: $PYTHON_VERSION${RESET}"

# Check if virtual environment exists
if [ ! -d "backend/.venv" ]; then
    echo -e "${YELLOW}[*] Virtual environment not found. Creating...${RESET}"
    cd backend || exit
    python3 -m venv .venv
    if [ $? -ne 0 ]; then
        echo -e "${RED}[!] Error: Failed to create virtual environment${RESET}"
        exit 1
    fi
    cd ..
fi

# Activate virtual environment
echo -e "${YELLOW}[*] Activating Python virtual environment...${RESET}"
source backend/.venv/bin/activate
if [ $? -ne 0 ]; then
    echo -e "${RED}[!] Error: Failed to activate virtual environment${RESET}"
    exit 1
fi

# Check if dependencies are installed
echo -e "${YELLOW}[*] Checking dependencies...${RESET}"
python -m pip list | grep fastapi > /dev/null
if [ $? -ne 0 ]; then
    echo -e "${YELLOW}[*] Installing dependencies...${RESET}"
    cd backend || exit
    pip install --upgrade pip
    pip install -r requirements.txt
    if [ $? -ne 0 ]; then
        echo -e "${RED}[!] Error: Failed to install dependencies${RESET}"
        exit 1
    fi
    cd ..
fi

echo -e "${GREEN}[✓] All dependencies installed${RESET}"
echo ""
echo "=============================================================================="
echo "  STARTING BACKEND SERVER"
echo "=============================================================================="
echo ""
echo -e "${GREEN}[+] Backend starting on http://localhost:8000${RESET}"
echo -e "${GREEN}[+] API Docs available at http://localhost:8000/docs${RESET}"
echo -e "${GREEN}[+] Health check: curl http://localhost:8000/health${RESET}"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Start FastAPI backend
cd backend || exit
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

# If we get here, it was interrupted
echo ""
echo -e "${YELLOW}[*] Backend server stopped${RESET}"
