@echo off
REM Auto deploy to GitHub (Windows batch)
REM Run this script from the project root directory

cd /d "%~dp0"

git --version >nul 2>&1
if errorlevel 1 (
    echo Git not found. Please install Git: https://git-scm.com/downloads
    exit /b 1
)

gh --version >nul 2>&1
if errorlevel 1 (
    echo gh (GitHub CLI) not found. Script will attempt manual push instead.
)

REM init and commit
git init
git add .
git commit -m "Initial commit: deploy site" 2>nul || echo No changes to commit, continuing...

REM try gh create
gh repo create xiaoying-pink-world --public --source=. --remote=origin --push --confirm 2>nul
if errorlevel 1 (
    echo gh failed or not installed, falling back to manual remote push...
    git remote add origin https://github.com/2772298674/xiaoying-pink-world.git 2>nul
    git branch -M main
    git push -u origin main
)

REM create gh-pages branch and push
git checkout -b gh-pages 2>nul
git push -u origin gh-pages
git checkout main 2>nul || git checkout master 2>nul

echo.
echo Deployment attempted. If successful, site will be available at:
echo https://2772298674.github.io/xiaoying-pink-world/
exit /b 0
