@echo on
echo ============================================
echo   BCATPAngular - FULL Build (Angular + .NET)
echo ============================================

REM Use system node (works locally + DevOps)
set NODE=node

REM ============================================
REM 1. Resolve Build ID (DevOps or Local)
REM ============================================
if "%BUILD_BUILDID%"=="" (
    echo BUILD_BUILDID is empty - generating local timestamp ID...
    for /f "tokens=1-3 delims=/- " %%a in ("%date%") do (
        for /f "tokens=1-2 delims=:." %%x in ("%time%") do (
            set BUILDID=local-%%a%%b%%c-%%x%%y
        )
    )
) else (
    set BUILDID=%BUILD_BUILDID%
)

echo Using Build ID: %BUILDID%

REM ============================================
REM 2. Set paths
REM ============================================
set NODE=C:\Tools2\Node12\node.exe
set ROOT=C:\DevOpsRepo\BCATPAngular\BCATPAngular
set CLIENTAPP=%ROOT%\ClientApp
set PUBLISH=%ROOT%\publish
set LOCAL_WWWROOT=%ROOT%\wwwroot

REM ⭐ ALWAYS produce BCATPAngular.zip
set ZIP=%ROOT%\BCATPAngular.zip

echo ZIP will be created at: %ZIP%

REM ============================================
REM 3. Build Angular
REM ============================================
echo Building Angular...
cd "%CLIENTAPP%"
"%NODE%" node_modules\@angular\cli\bin\ng build --prod
if %errorlevel% neq 0 (
    echo ANGULAR BUILD FAILED
    pause
    exit /b 1
)

REM ============================================
REM 4. Copy Angular dist into LOCAL wwwroot (for VS2022 debugging)
REM ============================================
echo Copying Angular dist into LOCAL wwwroot...
if exist "%LOCAL_WWWROOT%" rd /s /q "%LOCAL_WWWROOT%"
mkdir "%LOCAL_WWWROOT%"
xcopy "%CLIENTAPP%\dist\*" "%LOCAL_WWWROOT%\" /s /e /y

REM ============================================
REM 5. Publish .NET
REM ============================================
echo Publishing .NET...
cd "%ROOT%"

if exist "%PUBLISH%" (
    echo Removing old publish folder...
    rd /s /q "%PUBLISH%"
)

mkdir "%PUBLISH%"

dotnet publish "%ROOT%\BCATPAngular.csproj" -c Release -o "%PUBLISH%"
if %errorlevel% neq 0 (
    echo DOTNET PUBLISH FAILED
    pause
    exit /b 1
)

REM ============================================
REM 6. Copy Angular dist into publish/wwwroot (for deployment)
REM ============================================
echo Copying Angular dist into publish/wwwroot...

if not exist "%PUBLISH%\wwwroot" (
    echo Creating publish/wwwroot...
    mkdir "%PUBLISH%\wwwroot"
)

xcopy "%CLIENTAPP%\dist\*" "%PUBLISH%\wwwroot\" /s /e /y
if %errorlevel% geq 1 echo (xcopy returned %errorlevel%)

REM ============================================
REM 7. Create ZIP from publish folder ONLY
REM ============================================
echo Creating ZIP from publish folder: %PUBLISH%
if exist "%ZIP%" del "%ZIP%"

powershell -NoLogo -NoProfile -Command ^
    "Compress-Archive -LiteralPath '%PUBLISH%' -DestinationPath '%ZIP%' -Force"

if not exist "%ZIP%" (
    echo ZIP CREATION FAILED
    pause
    exit /b 1
)

echo ZIP CREATED SUCCESSFULLY: %ZIP%

echo DONE.
pause
