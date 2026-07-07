@echo off
:: ==============================================================================
:: LANCADOR DA AUDITORIA DE HARDWARE
:: Apenas chama o Auditoria_Hardware.ps1 (deve estar na MESMA PASTA deste .bat)
:: ==============================================================================
chcp 65001 >nul
cd /d "%~dp0"

if not exist "%~dp0Auditoria_Hardware.ps1" (
    echo.
    echo [ERRO] O arquivo "Auditoria_Hardware.ps1" nao foi encontrado nesta pasta.
    echo Coloque o .bat e o .ps1 no MESMO diretorio e tente novamente.
    echo.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Auditoria_Hardware.ps1"

if errorlevel 1 (
    echo.
    echo [AVISO] O script PowerShell terminou com um erro.
    echo.
    pause
)
