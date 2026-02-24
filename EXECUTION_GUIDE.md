# 🚀 EXECUTION GUIDE

## Quick Access

Need to run the application? Choose your execution method:

### 📌 For Presentation (Recommended)
```powershell
.\run.bat           # Windows
./run.sh            # Mac/Linux
```
Starts everything automatically. Press Ctrl+C to stop all services.

---

## Execution Options

### ✅ Option 1: Run Everything Together (Full Stack)

**Windows:**
```powershell
cd d:\Code\Team1.0\Team1.0
.\run.bat
```

**Mac/Linux:**
```bash
cd ~/Team1.0
chmod +x run.sh
./run.sh
```

**What This Does:**
- ✓ Creates Python virtual environment (first run only)
- ✓ Installs Python dependencies (first run only)
- ✓ Builds Maven project (first run only)
- ✓ Starts Backend on port 8000
- ✓ Starts Frontend on port 8080
- ✓ Both services run concurrently

**Access:**
- UI: http://localhost:8080
- API Docs: http://localhost:8000/docs
- Health: http://localhost:8000/health

**Stop:**
- Press Ctrl+C to stop all services

**Duration:** ~30 seconds startup (faster on subsequent runs)

---

### 🔧 Option 2: Run Backend Only (Development/Testing)

**Windows:**
```powershell
cd d:\Code\Team1.0\Team1.0
.\start-backend.bat
```

**Mac/Linux:**
```bash
cd ~/Team1.0
chmod +x start-backend.sh
./start-backend.sh
```

**What This Does:**
- ✓ Activates Python virtual environment
- ✓ Installs dependencies if needed
- ✓ Starts FastAPI on http://localhost:8000
- ✓ Enables hot-reload (changes detected immediately)

**Available Endpoints:**
- Health check: `http://localhost:8000/health`
- API Docs: `http://localhost:8000/docs` (Swagger UI)
- Analysis: `POST http://localhost:8000/analyze_url`

**Test with cURL:**
```bash
# Health check
curl http://localhost:8000/health

# Analyze a job posting
curl -X POST http://localhost:8000/analyze_url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://example.com/job-posting"}'
```

**Stop:** Press Ctrl+C

**Duration:** ~5 seconds

---

### 🎨 Option 3: Run Frontend Only (UI Development)

**Windows:**
```powershell
cd d:\Code\Team1.0\Team1.0
.\start-frontend.bat
```

**Mac/Linux:**
```bash
cd ~/Team1.0
chmod +x start-frontend.sh
./start-frontend.sh
```

**What This Does:**
- ✓ Verifies Java 21 installation
- ✓ Verifies Maven installation
- ✓ Builds Spring Boot project
- ✓ Starts web server on http://localhost:8080
- ✓ Serves the UI

**Access:**
- UI: http://localhost:8080
- Will show error if backend not available

**Stop:** Press Ctrl+C

**Duration:** 
- First run: ~30 seconds (compilation)
- Subsequent: ~15 seconds

**Note:** For analysis functionality, you need backend running separately

---

### 🔀 Option 4: Run Both Separately (Advanced)

This gives you maximum control for development.

#### Terminal 1: Start Backend
```powershell
# Windows
.\start-backend.bat

# Mac/Linux
chmod +x start-backend.sh
./start-backend.sh
```

Wait for message: `Uvicorn running on http://0.0.0.0:8000`

#### Terminal 2: Start Frontend
```powershell
# Windows
.\start-frontend.bat

# Mac/Linux
chmod +x start-frontend.sh
./start-frontend.sh
```

Wait for message: `Tomcat started on port(s): 8080`

#### Terminal 3: Test (Optional)
```bash
# Verify backend
curl http://localhost:8000/health

# Verify frontend
curl http://localhost:8080

# Test analysis
curl -X POST http://localhost:8000/analyze_url \
  -H "Content-Type: application/json" \
  -d '{"url": "https://example.com/job"}'
```

**Benefits:**
- Monitor backend and frontend separately
- Restart individual services without affecting others
- Easier debugging
- Develop one component while other runs

**Stop:** Ctrl+C in each terminal

---

## Comparison Table

| Feature | Full Stack | Backend Only | Frontend Only | Both Separate |
|---------|-----------|--------------|---------------|--------------|
| Startup Time | 30s | 5s | 30s | ~40s total |
| Complexity | Lowest | Low | Medium | Higher |
| Best For | Presentation | API testing | UI development | Full dev |
| Services | Both | Just Python | Just Java | Both (separate) |
| Learning | Automatic | Manual setup | Manual build | Full control |

---

## Prerequisites Checklist

### For Full Stack (All Options)

#### Windows PowerShell
```powershell
# Check Python
python --version              # Should be 3.8+

# Check Java
java -version                 # Should be 21+

# Check Maven
mvn --version                 # Should be 3.6+
```

#### Mac/Linux Bash
```bash
# Check Python
python3 --version             # Should be 3.8+

# Check Java
java -version                 # Should be 21+

# Check Maven
mvn --version                 # Should be 3.6+
```

### Missing Maven?

**Download:** https://maven.apache.org/download.cgi

**Windows Installation:**
1. Download apache-maven-3.9.6-bin.zip
2. Extract to: `C:\maven\`
3. Add environment variable:
   - Name: `MAVEN_HOME`
   - Value: `C:\maven\apache-maven-3.9.6`
4. Add to PATH:
   - `%MAVEN_HOME%\bin`
5. Restart PowerShell

**Mac Installation:**
```bash
brew install maven
```

**Linux Installation:**
```bash
sudo apt-get install maven
```

---

## First-Time Setup

### Automatic Setup (Easiest)
```powershell
# Windows
.\run.bat

# Mac/Linux
./run.sh
```

The script will:
1. Detect Python installation
2. Create virtual environment
3. Install Python dependencies
4. Detect Java installation
5. Compile Frontend (Maven)
6. Start both services

### Manual Setup (More Control)
```bash
# 1. Backend setup
cd backend
python -m venv .venv
source .venv/bin/activate          # Mac/Linux
# or .venv\Scripts\Activate.ps1     # Windows
pip install -r requirements.txt

# 2. Frontend setup
cd frontend
mvn clean package

# 3. Run separately or together
```

---

## Port Configuration

Default ports (no changes needed):
- **Backend API:** http://localhost:8000
- **Frontend UI:** http://localhost:8080

### Change Ports (Advanced)

**Backend (FastAPI):**
Edit `backend/app/main.py` or run:
```bash
uvicorn app.main:app --port 9000
```

**Frontend (Spring Boot):**
Edit `frontend/src/main/resources/application.properties`:
```properties
server.port=9080
```

Then update frontend proxy URL in `HomeController.java`:
```java
String backendUrl = "http://localhost:9000/analyze_url";
```

---

## Verification

### Backend Running?
```bash
curl http://localhost:8000/health
# Response: {"status":"ok","message":"Fake Job Detector is running"}
```

### Frontend Running?
```bash
curl http://localhost:8080
# Response: HTML content of the UI
```

### Both Working?
1. Open http://localhost:8080 in browser
2. Enter a job URL
3. Click "Analyze"
4. Should see results in <2 seconds

---

## Troubleshooting Execution Issues

### "Port already in use"

**Find what's using the port:**
```powershell
# Windows
netstat -ano | findstr :8000     # For backend
netstat -ano | findstr :8080     # For frontend

# Mac/Linux
lsof -i :8000                    # For backend
lsof -i :8080                    # For frontend
```

**Kill the process:**
```powershell
# Windows (replace PID with actual number)
taskkill /PID 12345 /F

# Mac/Linux
kill -9 12345
```

### "Python not found"

**Windows:**
- Install from: https://python.org/downloads/
- Make sure "Add Python to PATH" is checked

**Mac:**
```bash
brew install python@3.11
```

**Linux:**
```bash
sudo apt-get install python3
```

### "Java not found"

- Install from: https://oracle.com/java/technologies/downloads/
- Ensure Java 21+ is installed
- Add JAVA_HOME to environment variables

### "Maven not found"

See "Missing Maven?" section above

### Frontend build fails

```powershell
cd frontend
mvn clean                    # Clean build cache
mvn package -DskipTests      # Full rebuild
```

### Backend fails to start

```bash
cd backend
rm -r .venv                  # Delete old environment
python -m venv .venv         # Create fresh one
source .venv/bin/activate    # Activate
pip install -r requirements.txt  # Reinstall
```

---

## Performance Tips

### Faster Startup (Subsequent Runs)
- Use `run.bat` or `run.sh` (they cache)
- Avoid `clean` builds if nothing changed

### Faster Development
- Run backend and frontend separately
- Edit frontend HTML without rebuilds
- Edit backend Python with hot-reload enabled

### Faster Builds
```powershell
# Skip tests in Maven build
mvn package -DskipTests

# Use offline mode if dependencies cached
mvn -o package
```

---

## The All-In-One Script (run.bat / run.sh)

### What It Does (First Run)
```
1. Detects OS
2. Checks Python installation
3. Creates virtual environment
4. Installs Python dependencies
5. Checks Java installation
6. Checks Maven installation
7. Builds Maven project
8. Starts backend on port 8000
9. Starts frontend on port 8080
10. Waits for Ctrl+C to stop
```

### What It Does (Subsequent Runs)
```
1. Detects OS
2. Activates existing virtual environment
3. Starts backend on port 8000
4. Starts frontend on port 8080
5. Waits for Ctrl+C to stop
```

### Why Use It for Presentation?
- ✓ One command starts everything
- ✓ Automatic dependency checking
- ✓ Both services start together
- ✓ Easy to stop (Ctrl+C)
- ✓ Professional and reliable

---

## Summary

| Need | Command |
|------|---------|
| Full presentation | `.\run.bat` or `./run.sh` |
| Backend API development | `.\start-backend.bat` or `./start-backend.sh` |
| Frontend UI development | `.\start-frontend.bat` or `./start-frontend.sh` |
| Maximum control | Run both separately in different terminals |
| First-time setup | `.\run.bat` or `./run.sh` (automatic) |

---

**Now you're ready to execute! Choose your option and launch the application.** 🎯

Need help? Check PROJECT_DOCUMENTATION.md for detailed information.
