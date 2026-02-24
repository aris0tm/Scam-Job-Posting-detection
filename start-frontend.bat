@echo off
REM ============================================================================
REM Fake Job Detector - Frontend Only Launcher (Windows)
REM Starts Spring Boot server on port 8080
REM ============================================================================

setlocal enabledelayedexpansion

REM Colors for output (Windows ANSI support in newer versions)
set GREEN=[92m
set YELLOW=[93m
set RED=[91m
set RESET=[0m

REM Get the script directory
set SCRIPT_DIR=%~dp0

REM Change to script directory
cd /d "%SCRIPT_DIR%"

echo.
echo ============================================================================
echo   FAKE JOB DETECTOR - FRONTEND LAUNCHER
echo ============================================================================
echo.

REM Check if Java is installed
java -version > nul 2>&1
if errorlevel 1 (
    echo %RED%[!] Error: Java is not installed or not in PATH%RESET%
    echo Please install Java 21 or higher from https://oracle.com/java/
    pause
    exit /b 1
)

REM Check if Maven is installed
mvn --version > nul 2>&1
if errorlevel 1 (
    echo %RED%[!] Error: Maven is not installed or not in PATH%RESET%
    echo Please install Maven from https://maven.apache.org/download.cgi
    echo and add it to your system PATH
    pause
    exit /b 1
)

REM Get versions
for /f "tokens=*" %%i in ('java -version 2^>^&1 ^| findstr /R "version"') do set JAVA_VERSION=%%i
for /f "tokens=*" %%i in ('mvn --version 2^>^&1 ^| findstr /R "Maven"') do set MAVEN_VERSION=%%i

echo %YELLOW%[*] %JAVA_VERSION%%RESET%
echo %YELLOW%[*] %MAVEN_VERSION%%RESET%
echo.

echo %YELLOW%[*] Building Frontend...%RESET%
cd frontend
mvn clean package -DskipTests -q
if errorlevel 1 (
    echo %RED%[!] Error: Maven build failed%RESET%
    echo Please check the error messages above
    echo Common causes:
    echo   - Java not installed or wrong version
    echo   - Maven not properly configured
    echo   - Missing dependencies
    pause
    exit /b 1
)

echo %GREEN%[✓] Build successful%RESET%
echo.
echo ============================================================================
echo   STARTING FRONTEND SERVER
echo ============================================================================
echo.
echo %GREEN%[+] Frontend starting on http://localhost:8080%RESET%
echo %GREEN%[+] For full functionality, ensure backend is running on port 8000%RESET%
echo %GREEN%[+] Backend detection: http://localhost:8000/health%RESET%
echo.
echo Press Ctrl+C to stop the server
echo.

REM Start Spring Boot frontend
mvn spring-boot:run -q

REM If we get here, it was interrupted
echo.
echo %YELLOW%[*] Frontend server stopped%RESET%
cd ..
pause
