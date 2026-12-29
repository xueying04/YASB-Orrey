@echo off
setlocal
cd /d "%~dp0" || goto fail
if not exist ".git" goto fail
set "url=https://github.com/wed2345123/YASB-Orrey.git"
for /f "delims=" %%a in ('git remote get-url --push origin') do if /i not "%%a"=="%url%" goto fail
git remote get-url --push origin >nul || goto fail
git symbolic-ref --short HEAD | findstr /x main >nul || goto fail
git diff --cached --quiet || goto staged
git add -u -- . || goto fail
git diff --cached --stat || goto fail
git diff --cached --quiet
if errorlevel 2 goto fail
if errorlevel 1 git commit -m "Update YASB configuration %date% %time%" || goto fail
git push -u origin main || goto fail
echo Sync complete.
pause
exit /b 0
:staged
echo Review and commit existing staged changes first.
pause
exit /b 1
:fail
echo Sync stopped. Check the repository, branch, sign-in and output above.
pause
exit /b 1
