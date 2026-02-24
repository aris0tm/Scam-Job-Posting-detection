@echo off
REM ============================================================================
REM Fake Job Detector - Backend Only Launcher (Windows)
REM Starts FastAPI server on port 8000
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
echo   FAKE JOB DETECTOR - BACKEND LAUNCHER
echo ============================================================================
echo.

REM Check if virtual environment exists
if not exist "backend\.venv" (
    echo %YELLOW%[*] Virtual environment not found. Creating...%RESET%
    cd backend
    python -m venv .venv
    if errorlevel 1 (
        echo %RED%[!] Error: Failed to create virtual environment%RESET%
        echo Please ensure Python 3.8+ is installed and in PATH
        pause
        exit /b 1
    )
    cd ..
)

REM Activate virtual environment
echo %YELLOW%[*] Activating Python virtual environment...%RESET%
call backend\.venv\Scripts\activate.bat
if errorlevel 1 (
    echo %RED%[!] Error: Failed to activate virtual environment%RESET%
    pause
    exit /b 1
)

REM Check if dependencies are installed
echo %YELLOW%[*] Checking dependencies...%RESET%
pip list | findstr fastapi > nul
if errorlevel 1 (
    echo %YELLOW%[*] Installing dependencies...%RESET%
    cd backend
    pip install --upgrade pip
    pip install -r requirements.txt
    if errorlevel 1 (
        echo %RED%[!] Error: Failed to install dependencies%RESET%
        pause
        exit /b 1
    )
    cd ..
)

echo %GREEN%[✓] All dependencies installed%RESET%
echo.
echo ============================================================================
echo   STARTING BACKEND SERVER
echo ============================================================================
echo.
echo %GREEN%[+] Backend starting on http://localhost:8000%RESET%
echo %GREEN%[+] API Docs available at http://localhost:8000/docs%RESET%
echo %GREEN%[+] Health check: curl http://localhost:8000/health%RESET%
echo.
echo Press Ctrl+C to stop the server
echo.

REM Start FastAPI backend
cd backend
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

REM If we get here, it was interrupted
echo.
echo %YELLOW%[*] Backend server stopped%RESET%
cd ..
pause
