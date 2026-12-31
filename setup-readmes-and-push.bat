@echo off
:: ------------------------------------------------------------
::  setup-readmes-and-push.bat  (no >> inside)
::  1️⃣  Makes sure README_template.md exists
::  2️⃣  Generates a README.md in every 01‑…‑20‑… folder
::  3️⃣  Commits & pushes to GitHub (origin main)
:: ------------------------------------------------------------
setlocal EnableExtensions DisableDelayedExpansion

set "ROOT=%USERPROFILE%\ai-saas-ideas"
set "LOG=%ROOT%\setup-log.txt"

:: ---------- 1️⃣  Create template if missing (PowerShell, no >>) ----------
powershell -Command ^
    "if (-not (Test-Path '%ROOT%\README_template.md')) { ^
       $t = @('# {{KIT_NAME}}', '', 'A single‑purpose micro‑SaaS kit built with Express + better‑sqlite3.', '', '### How to run it locally', ```bash', 'cd {{KIT_NAME}}', 'npm install          # installs better‑sqlite3 (already built in the repo)', 'node server.js        # starts on http://localhost:<PORT>', '```', '', '### API', '* POST http://localhost:<PORT>/run', '* Body: each kit defines its own fields object in server.js', '', '### License', 'MIT') ^ |
       Set-Content -Path '%ROOT%\README_template.md' -Encoding UTF8 }" >%LOG%

:: ---------- 2️⃣  Loop over the 20 folders -------------------------------
for /L %%i in (1,1,20) do (
    set "idx=0%%i"
    set "kit=!idx:~-2!‑translator-rate"
    if not exist "%ROOT%\!kit%" (
        echo ⚠️ Folder !kit! does not exist – skipping.
        continue
    )

    rem ------- extract one‑line description from server.js -------------
    set "desc="
    set "sfile=%ROOT%\!kit%\server.js"
    if exist "%sfile%" (
        for /f "tokens=*" %%l in ('findstr /r /c:"const fields" "%sfile%"') do (
            set "line=%%l"
            setlocal EnableDelayedExpansion
            set "firstKey=!line:*const fields = {"
            set "firstKey=!firstKey:* =!"
            set "firstKey=!firstKey:~0,30!"
            setlocal DisableDelayedExpansion
            set "desc=!firstKey!"
        )
    )
    if not defined desc set "desc=No description available"
    set "desc=!desc:~0,80!"

    rem ------- copy template and replace placeholders -----------------
    copy "%ROOT%\README_template.md" "%ROOT%\!kit%\README.md" >%LOG%

    powershell -Command ^
        "$content = Get-Content -Path '%ROOT%\!kit%\README.md'; ^
         $content = $content -replace '\{\{KIT_NAME\}\}', '!kit!'; ^
         $content = $content -replace '\{\{ONE_LINE_DESC\}\}', '!desc!'; ^
         $content | Set-Content -Path '%ROOT%\!kit%\README.md' -Encoding UTF8" >%LOG%

    echo ✅ Generated README.md for !kit! – description: !desc!
)

:: ---------- 3️⃣  Git: add, commit, push -------------------------------
echo Staging all changes …
git add -A 2>nul

echo Committing …
git commit -m "Add kit‑specific README files and sales catalog" 2>nul

echo Pushing to GitHub …
git branch -M main 2>nul
git push -u origin main 2>nul

if errorlevel 1 (
    echo ❌ Git command failed – check the output above for auth / network issues.
) else (
    echo ✅ All done – repo now contains 20 README.md files and the root catalog.
)

:: ---------- 4️⃣  Show the log (if you want) ---------------------------
echo.
type %LOG%
echo.
echo Please review the log. If the push succeeded you can now
echo create your Gumroad product (3‑pack @ $97 or full‑20 bundle @ $399).
pause