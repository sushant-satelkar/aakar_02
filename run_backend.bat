@echo off
:: ============================================================
::  AAKAR — FastAPI DeepFace Backend Launcher
::  Runs on http://localhost:8000
::  Android emulator → http://10.0.2.2:8000
::  Flutter app_config.dart already points to 10.0.2.2:8000
:: ============================================================

echo.
echo  ============================================
echo   AAKAR Emotion Detection Backend
echo   FastAPI + DeepFace ^| localhost:8000
echo  ============================================
echo.

:: --- Navigate to backend folder ---
cd /d "%~dp0backend"

:: --- Check if venv exists ---
if exist "venv\Scripts\activate.bat" (
    echo [INFO] Using existing virtual environment...
    call venv\Scripts\activate.bat
) else (
    echo [INFO] No venv found. Creating one...
    python -m venv venv
    call venv\Scripts\activate.bat
    echo [INFO] Installing dependencies...
    pip install --upgrade pip
    pip install -r requirements.txt
)

:: --- Warm-up note ---
echo.
echo [INFO] Starting FastAPI server...
echo [INFO] API docs: http://localhost:8000/docs
echo [INFO] First request may take 1-3 min (DeepFace model download)
echo [INFO] Press Ctrl+C to stop.
echo.

:: --- Launch server ---
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

pause
