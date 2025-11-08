@echo off
REM Cüzdanım - Setup Script for Windows
REM This script automates the initial setup process

echo 🚀 Starting Cüzdanım setup...
echo.

REM Check if Flutter is installed
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Flutter is not installed!
    echo Please install Flutter from: https://flutter.dev/docs/get-started/install
    exit /b 1
)

echo ✅ Flutter found
flutter --version | findstr /C:"Flutter"
echo.

REM Clean previous builds
echo 🧹 Cleaning previous builds...
flutter clean
echo.

REM Get dependencies
echo 📥 Getting dependencies...
flutter pub get
echo.

REM Generate Isar code
echo ⚙️ Generating Isar database code...
dart run build_runner build --delete-conflicting-outputs
echo.

REM Check for connected devices
echo 📱 Checking for connected devices...
flutter devices
echo.

REM Run Flutter doctor
echo 🏥 Running Flutter doctor...
flutter doctor
echo.

echo ✅ Setup complete!
echo.
echo 📝 Next steps:
echo 1. Connect a device or start an emulator
echo 2. Run: flutter run
echo 3. For release build: flutter build apk --release
echo.
echo 📚 For more information, see SETUP_GUIDE.md
echo.
echo Happy coding! 🎉
pause

