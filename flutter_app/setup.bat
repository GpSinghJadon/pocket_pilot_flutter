@echo off
echo Setting up PocketPilot Flutter project...

echo.
echo Installing dependencies...
call flutter pub get

echo.
echo Running code generation...
call flutter packages pub run build_runner build --delete-conflicting-outputs

echo.
echo Setup complete! You can now run the project with:
echo flutter run

pause