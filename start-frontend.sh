#!/bin/bash

################################################################################
# Fake Job Detector - Frontend Only Launcher (Unix/Linux/Mac)
# Starts Spring Boot server on port 8080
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
echo "  FAKE JOB DETECTOR - FRONTEND LAUNCHER"
echo "=============================================================================="
echo ""

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo -e "${RED}[!] Error: Java is not installed or not in PATH${RESET}"
    echo "Please install Java 21 or higher from https://oracle.com/java/"
    exit 1
fi

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo -e "${RED}[!] Error: Maven is not installed or not in PATH${RESET}"
    echo "Please install Maven from https://maven.apache.org/download.cgi"
    exit 1
fi

# Get versions
JAVA_VERSION=$(java -version 2>&1 | grep -i "version")
MAVEN_VERSION=$(mvn --version | grep -i "Maven")

echo -e "${YELLOW}[*] $JAVA_VERSION${RESET}"
echo -e "${YELLOW}[*] $MAVEN_VERSION${RESET}"
echo ""

echo -e "${YELLOW}[*] Building Frontend...${RESET}"
cd frontend || exit

mvn clean package -DskipTests -q
if [ $? -ne 0 ]; then
    echo -e "${RED}[!] Error: Maven build failed${RESET}"
    echo "Please check the error messages above"
    echo "Common causes:"
    echo "  - Java not installed or wrong version"
    echo "  - Maven not properly configured"
    echo "  - Missing dependencies"
    exit 1
fi

echo -e "${GREEN}[✓] Build successful${RESET}"
echo ""
echo "=============================================================================="
echo "  STARTING FRONTEND SERVER"
echo "=============================================================================="
echo ""
echo -e "${GREEN}[+] Frontend starting on http://localhost:8080${RESET}"
echo -e "${GREEN}[+] For full functionality, ensure backend is running on port 8000${RESET}"
echo -e "${GREEN}[+] Backend detection: curl http://localhost:8000/health${RESET}"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Start Spring Boot frontend
mvn spring-boot:run -q

# If we get here, it was interrupted
echo ""
echo -e "${YELLOW}[*] Frontend server stopped${RESET}"
