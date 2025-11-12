# NOVA IoT Backend - PowerShell Starter
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " NOVA IoT Backend - Iniciando" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Definir JAVA_HOME
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.8.9-hotspot"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"

# Ir para o diretório do script
Set-Location -Path $PSScriptRoot

Write-Host "[1/4] Verificando Java..." -ForegroundColor Yellow
try {
    & java -version
    Write-Host "OK - Java encontrado!" -ForegroundColor Green
} catch {
    Write-Host "ERRO: Java nao encontrado!" -ForegroundColor Red
    Read-Host "Pressione Enter para sair"
    exit 1
}
Write-Host ""

Write-Host "[2/4] Limpando compilacoes antigas..." -ForegroundColor Yellow
if (Test-Path "target") {
    Remove-Item -Path "target" -Recurse -Force
}
Write-Host "OK" -ForegroundColor Green
Write-Host ""

Write-Host "[3/4] Compilando projeto..." -ForegroundColor Yellow
Write-Host "(Isso pode demorar 2-5 minutos na primeira vez)" -ForegroundColor Gray
Write-Host ""
& .\mvnw.cmd clean package -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Host "" -ForegroundColor Red
    Write-Host "ERRO ao compilar! Veja os erros acima." -ForegroundColor Red
    Read-Host "Pressione Enter para sair"
    exit 1
}
Write-Host "OK - Compilado com sucesso!" -ForegroundColor Green
Write-Host ""

Write-Host "[4/4] Iniciando backend..." -ForegroundColor Yellow
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " Backend iniciando em http://localhost:8080" -ForegroundColor Cyan
Write-Host " Pressione Ctrl+C para parar" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

& java -jar target\nova-iot-backend-1.0.0.jar
