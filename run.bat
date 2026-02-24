@echo off
REM Fake Job Detector - Windows Setup & Run Script
REM First run: Sets up environments and dependencies
REM Subsequent runs: Starts the application

setlocal enabledelayedexpansion

REM Colors (using ANSI codes for Windows 10+)
set "SUCCESS=[92m✓[0m"
set "ERROR=[91m✗[0m"
set "INFO=[94mℹ[0m"
set "WARNING=[93m⚠[0m"
set "HEADER=[94m═══════════════════════════════════════════════════════════[0m"

REM Directories
set "PROJECT_DIR=%~dp0"
set "BACKEND_DIR=%PROJECT_DIR%backend"
set "FRONTEND_DIR=%PROJECT_DIR%frontend"
set "SETUP_MARKER=%PROJECT_DIR%.setup_done"

echo.
echo %HEADER%
echo [94mFake Job Detector - Windows Setup & Run[0m
echo %HEADER%
echo.

REM Check if running as admin (optional, for future use)
REM net session >nul 2>&1 || (echo %ERROR% Please run as Administrator & exit /b 1)

REM Show help
if "%1"=="help" goto show_help
if "%1"=="-h" goto show_help
if "%1"=="--help" goto show_help

REM Check if setup is needed
if not exist "%SETUP_MARKER%" goto setup_required
if not exist "%BACKEND_DIR%\.venv" goto setup_required
if not exist "%FRONTEND_DIR%\target\classes" goto setup_required

REM No setup needed, just start
if "%1"=="backend" goto start_backend_only
if "%1"=="frontend" goto start_frontend_only
goto start_all

:setup_required
echo %WARNING% First run detected. Running setup...
echo.
echo %INFO% Setting up Backend ^(Python/FastAPI^)...
cd /d "%BACKEND_DIR%"

REM Check Python
python --version >nul 2>&1
if errorlevel 1 (
    echo %ERROR% Python is not installed. Please install Python 3.8 or later.
    exit /b 1
)

for /f "tokens=2" %%i in ('python --version 2^>^&1') do set "PYTHON_VERSION=%%i"
echo %SUCCESS% Found Python %PYTHON_VERSION%

REM Create virtual environment
echo %INFO% Creating Python virtual environment...
python -m venv .venv
echo %SUCCESS% Virtual environment created

REM Activate and install
call .venv\Scripts\activate.bat
echo %INFO% Upgrading pip...
python -m pip install --upgrade pip setuptools wheel >nul 2>&1

echo %INFO% Installing Python dependencies...
pip install -r requirements.txt
echo %SUCCESS% Python dependencies installed

REM Setup frontend
echo.
echo %INFO% Setting up Frontend ^(Java/Spring Boot^)...
cd /d "%FRONTEND_DIR%"

REM Check Java
java -version >nul 2>&1
if errorlevel 1 (
    echo %ERROR% Java is not installed. Please install Java 21 or later.
    exit /b 1
)

for /f "tokens=2" %%i in ('java -version 2^>^&1 ^| findstr /i "version"') do set "JAVA_VERSION=%%i"
echo %SUCCESS% Found Java %JAVA_VERSION%

REM Check Maven
mvn --version >nul 2>&1
if errorlevel 1 (
    echo %ERROR% Maven is not installed. Please install Maven 3.6 or later.
    exit /b 1
)

echo %INFO% Building frontend with Maven...
call mvn clean package -DskipTests -q
echo %SUCCESS% Frontend built successfully

REM Create marker
cd /d "%PROJECT_DIR%"
type nul > "%SETUP_MARKER%"

echo.
echo %HEADER%
echo [92m✓ Setup Complete![0m
echo %HEADER%
echo All systems are configured and ready to run.
echo.

REM Start services
:start_all
echo %INFO% Starting Backend on port 8000...
echo %INFO% Starting Frontend on port 8080...
echo.

REM Start backend in new window
cd /d "%BACKEND_DIR%"
call .venv\Scripts\activate.bat
start "Fake Job Detector - Backend (FastAPI)" cmd /k "uvicorn app.main:app --reload --port 8000"

REM Start frontend
cd /d "%FRONTEND_DIR%"
echo %INFO% Frontend will start in this window...
echo %INFO% You can access the application at: http://localhost:8080
echo.
call mvn spring-boot:run

goto end

:start_backend_only
echo %INFO% Starting Backend only on port 8000...
cd /d "%BACKEND_DIR%"
call .venv\Scripts\activate.bat
uvicorn app.main:app --reload --port 8000
goto end

:start_frontend_only
echo %INFO% Starting Frontend only on port 8080...
cd /d "%FRONTEND_DIR%"
mvn spring-boot:run
goto end

:show_help
echo.
echo Usage:
echo   run.bat              Start both backend and frontend
echo   run.bat backend      Start only backend (port 8000)
echo   run.bat frontend     Start only frontend (port 8080)
echo   run.bat setup        Force re-setup
echo   run.bat help         Show this help message
echo.
echo Ports:
echo   Backend:  http://localhost:8000
echo   Frontend: http://localhost:8080
echo.
goto end

:end
endlocal
