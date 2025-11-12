@echo off
cls
echo ========================================
echo  NOVA IoT Backend - Iniciando
echo ========================================
echo.

REM Definir JAVA_HOME
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-21.0.8.9-hotspot"
set "PATH=%JAVA_HOME%\bin;%PATH%"

REM Ir para o diretório do script
cd /d "%~dp0"

echo [1/4] Verificando Java...
java -version
if errorlevel 1 (
    echo ERRO: Java nao encontrado!
    pause
    exit /b 1
)
echo OK - Java encontrado!
echo.

echo [2/4] Limpando compilacoes antigas...
if exist target rmdir /s /q target
echo OK
echo.

echo [3/4] Compilando projeto...
echo (Isso pode demorar 2-5 minutos na primeira vez)
echo.
call mvnw.cmd clean package -DskipTests
if errorlevel 1 (
    echo.
    echo ERRO ao compilar! Veja os erros acima.
    pause
    exit /b 1
)
echo OK - Compilado com sucesso!
echo.

echo [4/4] Iniciando backend...
echo.
echo ========================================
echo  Backend iniciando em http://localhost:8080
echo  Pressione Ctrl+C para parar
echo ========================================
echo.

java -jar target\nova-iot-backend-1.0.0.jar

pause
