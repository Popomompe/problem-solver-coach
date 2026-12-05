@echo off
echo ===== Problem Solver Coach: one-time setup =====
echo.
echo Step 1 of 4: protecting my code
xcopy /e /i /y lib lib_backup >nul
echo Step 2 of 4: creating the Android, web and Windows folders
call flutter create --platforms=android,web,windows .
echo Step 3 of 4: restoring my code and removing the default test
xcopy /e /i /y lib_backup lib >nul
rmdir /s /q lib_backup
if exist test\widget_test.dart del test\widget_test.dart
echo Step 4 of 4: downloading packages and running the tests
call flutter pub get
call flutter test
echo.
echo Setup finished. Now open this folder in VS Code and press F5 to run the app.
pause
