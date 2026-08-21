@echo off
echo.
echo ====================================================
echo   MessMate - Run Locally
echo ====================================================
echo.

REM Check if Flutter is installed
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ❌ ERROR: Flutter not found in PATH
    echo.
    echo Install Flutter: https://flutter.dev/docs/get-started/install
    echo Then add Flutter to your PATH environment variable
    pause
    exit /b 1
)

echo ✅ Flutter found
echo.

REM Install dependencies
echo Installing dependencies...
echo.
call flutter pub get

if errorlevel 1 (
    echo ❌ Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo ✅ Dependencies installed
echo.
echo ====================================================
echo Running on Chrome...
echo ====================================================
echo.

REM Run on Chrome
call flutter run -d chrome

if errorlevel 1 (
    echo.
    echo ❌ Failed to run app
    echo.
    echo Troubleshooting:
    echo - Make sure Chrome is installed
    echo - Check if port 59540 is available
    echo - Run: flutter clean
    echo Then try again
    pause
    exit /b 1
)

pause
