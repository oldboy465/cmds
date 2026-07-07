@echo off
:: Garante que o prompt use codificacao UTF-8 para exibir acentos corretamente
chcp 65001 > nul
title Gerenciador de Inicializacao Limpa
cls

:menu
echo ==========================================
echo       ESCOLHA UMA OPCAO DE ENERGIA
echo ==========================================
echo.
echo  [1] Desligar Completamente (Zera o tempo de atividade)
echo  [2] Reiniciar Completamente (Zera o tempo de atividade)
echo  [3] Cancelar / Sair
echo.
echo ==========================================
set /p opcao="Digite o numero da opcao desejada e pressione Enter: "

if "%opcao%"=="1" goto desligar
if "%opcao%"=="2" goto reiniciar
if "%opcao%"=="3" goto sair

:: Caso o usuario digite algo invalido
echo.
echo Opcao invalida! Tente novamente.
pause
cls
goto menu

:desligar
echo.
echo Desligando o computador completamente em 5 segundos...
:: O parametro /f forca o fechamento de apps, /s desliga, /t 5 define o tempo e /hybrid garante que NAO use a inicializacao rapida
shutdown /s /f /t 5
goto sair

:reiniciar
echo.
echo Reiniciando o computador completamente em 5 segundos...
:: O parametro /r reinicia de forma limpa, limpando todo o cache do processador
shutdown /r /f /t 5
goto sair

:sair
exit