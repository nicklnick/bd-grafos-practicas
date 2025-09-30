@echo off
setlocal enabledelayedexpansion

REM ==== LOAD CONFIG FROM .env.sparql ====
echo [0/6] Cargando configuracion desde .env.sparql...

if not exist .env.sparql (
  echo ERROR: .env.sparql file not found!
  echo Please copy .env.sparql.example to .env.sparql and configure your settings.
  pause
  exit /b 1
)

REM Load environment variables from .env.sparql file
for /f "usebackq tokens=1* delims==" %%A in (".env.sparql") do (
  set "line=%%A=%%B"
  if not "!line!"=="" (
    if not "!line:~0,1!"=="#" (
      for /f "tokens=1* delims==" %%X in ("!line!") do (
        set "%%X=%%Y"
      )
    )
  )
)

REM ==== CONFIG ====
set "IMAGE=!VIRTUOSO_IMAGE!"
set "CONTAINER=!CONTAINER_NAME!"
set "DBNAME=!DB_NAME!"
set "HTTP_PORT=!HTTP_PORT!"
set "ISQL_PORT=!ISQL_PORT!"
set "VOLUME_DIR=!VOLUME_DIR!"

REM Print environment variables for debugging
echo [0/6] Variables cargadas desde .env.sparql:
echo IMAGE=!IMAGE!
echo CONTAINER=!CONTAINER!
echo DBNAME=!DBNAME!
echo HTTP_PORT=!HTTP_PORT!
echo ISQL_PORT=!ISQL_PORT!
echo VOLUME_DIR=!VOLUME_DIR!
echo DBA_PASSWORD=!DBA_PASSWORD!

REM Validate required variables
if "!IMAGE!"=="" (
    echo ERROR: VIRTUOSO_IMAGE no está definido en .env.sparql
    pause
    exit /b 1
)
if "!CONTAINER!"=="" (
    echo ERROR: CONTAINER_NAME no está definido en .env.sparql
    pause
    exit /b 1
)
if "!DBA_PASSWORD!"=="" (
    echo ERROR: DBA_PASSWORD no está definido en .env.sparql
    pause
    exit /b 1
)
if "!VOLUME_DIR!"=="" (
    echo ERROR: DATA_DIR no está definido en .env.sparql
    pause
    exit /b 1
)

REM ==== SCRIPT ====
echo [1/6] Verificando si existe el contenedor...
docker ps -a --format "{{.Names}}" | findstr /I "^!CONTAINER!$" >nul 2>&1
if !ERRORLEVEL! == 0 (
  echo El contenedor !CONTAINER! ya existe, verificando si está corriendo...
  docker ps --format "{{.Names}}" | findstr /I "^!CONTAINER!$" >nul 2>&1
  if !ERRORLEVEL! == 0 (
    echo El contenedor !CONTAINER! ya está corriendo.
  ) else (
    echo Iniciando contenedor existente !CONTAINER!...
    docker start !CONTAINER!
    if !ERRORLEVEL! neq 0 (
      echo ERROR: No se pudo iniciar el contenedor !CONTAINER!
      pause
      exit /b 1
    )
  )
) else (
  echo [1/6] Creando nuevo contenedor Virtuoso...
  
  REM Crear directorio de datos si no existe
  if not exist "!VOLUME_DIR!" (
    echo Creando directorio de datos: !VOLUME_DIR!
    mkdir "!VOLUME_DIR!"
    if !ERRORLEVEL! neq 0 (
      echo ERROR: No se pudo crear el directorio !VOLUME_DIR!
      pause
      exit /b 1
    )
  )
  
  REM Ejecutar contenedor con variables de entorno necesarias
  REM Solo usar DBA_PASSWORD si no es "dba" (contraseña por defecto)
  if "!DBA_PASSWORD!"=="dba" (
    docker run -d ^
      --name !CONTAINER! ^
      -p !HTTP_PORT!:8890 ^
      -p !ISQL_PORT!:1111 ^
      -v "%cd%\!VOLUME_DIR!":/database ^
      !IMAGE!
  ) else (
    docker run -d ^
      --name !CONTAINER! ^
      -p !HTTP_PORT!:8890 ^
      -p !ISQL_PORT!:1111 ^
      -e DBA_PASSWORD=!DBA_PASSWORD! ^
      -v "%cd%\!VOLUME_DIR!":/database ^
      !IMAGE!
  )
  
  if !ERRORLEVEL! neq 0 (
    echo ERROR: No se pudo crear el contenedor !CONTAINER!
    echo Verifica que la imagen !IMAGE! exista o que los puertos no estén en uso.
    pause
    exit /b 1
  )
  
  echo Esperando a que el contenedor se inicie completamente...
  timeout /t 10 >nul
)

echo [2/6] Verificando estado del contenedor...
docker ps --filter "name=!CONTAINER!"
if !ERRORLEVEL! neq 0 (
  echo ERROR: El contenedor no está corriendo correctamente
  echo Logs del contenedor:
  docker logs !CONTAINER!
  pause
  exit /b 1
)

REM Esperar a que Virtuoso esté listo para aceptar conexiones
echo [2.5/6] Esperando a que Virtuoso esté listo...
set /a "wait_count=0"
:wait_loop
set /a "wait_count+=1"
if !wait_count! gtr 20 (
  echo ERROR: Virtuoso no se inició después de 60 segundos
  echo Mostrando logs del contenedor:
  docker logs !CONTAINER!
  echo.
  echo Verifica que:
  echo 1. La imagen sea correcta: !IMAGE!
  echo 2. Los puertos no estén ocupados: !HTTP_PORT!, !ISQL_PORT!
  echo 3. El directorio de datos tenga permisos: !VOLUME_DIR!
  pause
  exit /b 1
)

REM Primero verificar que el contenedor esté corriendo
docker ps --filter "name=!CONTAINER!" --format "{{.Status}}" | findstr "Up" >nul 2>&1
if !ERRORLEVEL! neq 0 (
  echo ERROR: El contenedor no está corriendo
  echo Estado del contenedor:
  docker ps -a --filter "name=!CONTAINER!"
  echo Logs:
  docker logs !CONTAINER!
  pause
  exit /b 1
)

REM Intentar conexión a Virtuoso
echo Intento !wait_count!/20 - Verificando conexión...
echo status^(^)^; | docker exec -i !CONTAINER! isql 1111 dba !DBA_PASSWORD! >nul 2>&1
if !ERRORLEVEL! neq 0 (
  echo Virtuoso aún no está listo, esperando...
  timeout /t 3 >nul
  goto wait_loop
)

echo [3/6] Configurando permisos para el usuario SPARQL...
(
  echo grant execute on DB.DBA.SPARQL_UPDATE to "SPARQL";
  echo grant execute on DB.DBA.SPARUL_LOAD to "SPARQL";
  echo grant execute on DB.DBA.SPARUL_CREATE to "SPARQL";
) | docker exec -i !CONTAINER! isql 1111 dba !DBA_PASSWORD!

if !ERRORLEVEL! neq 0 (
  echo WARNING: Hubo un problema configurando los permisos SPARQL
  echo Esto puede ser normal si ya están configurados
)

echo [4/6] Probando login como dba...
echo status^(^)^; | docker exec -i !CONTAINER! isql 1111 dba !DBA_PASSWORD!

if !ERRORLEVEL! neq 0 (
  echo ERROR: No se pudo conectar como usuario dba
  echo Verifica la contraseña DBA_PASSWORD en .env.sparql
  pause
  exit /b 1
)

echo [5/6] Contenedor listo.
echo Accede a Virtuoso en http://localhost:!HTTP_PORT!/sparql

echo [6/6] Ahora el usuario SPARQL puede ejecutar INSERT/DELETE/CREATE GRAPH desde la interfaz web.
echo.
echo === INFORMACION ADICIONAL ===
echo - Interfaz Conductor: http://localhost:!HTTP_PORT!/conductor
echo - Usuario: dba
echo - Password: !DBA_PASSWORD!
echo - Para detener: docker stop !CONTAINER!
echo - Para eliminar: docker rm !CONTAINER!

pause