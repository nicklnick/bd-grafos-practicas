@echo off
setlocal enabledelayedexpansion

REM ==== LOAD CONFIG FROM .env ====
echo [0/5] Cargando configuracion desde .env...
if not exist .env (
    echo ERROR: .env file not found!
    echo Please copy .env.example to .env and configure your settings.
    pause
    exit /b 1
)

REM Load environment variables from .env file
for /f "usebackq tokens=1* delims==" %%A in (".env") do (
    set "line=%%A=%%B"
    REM skip empty lines or comments
    if not "!line!"=="" (
        if not "!line:~0,1!"=="#" (
            for /f "tokens=1* delims==" %%X in ("!line!") do (
                set "%%X=%%Y"
            )
        )
    )
)

REM ==== CONFIG ====
set "DUMPFILE=!DUMP_FILE!"
set "IMAGE=!NEO4J_IMAGE!"
set "CONTAINER=!CONTAINER_NAME!"
set "DBNAME=!DB_NAME!"
set "DUMPLOCALDIR=!DUMP_LOCAL_DIR!"
set "HTTP_PORT=!HTTP_PORT!"
set "BOLT_PORT=!BOLT_PORT!"
set "NEO4J_AUTH=!NEO4J_AUTH!"

REM Print environment variables
echo [0/5] Variables cargadas desde .env:
echo DUMPFILE=!DUMPFILE!
echo IMAGE=!IMAGE!
echo CONTAINER=!CONTAINER!
echo DBNAME=!DBNAME!
echo DUMPLOCALDIR=!DUMPLOCALDIR!
echo HTTP_PORT=!HTTP_PORT!
echo BOLT_PORT=!BOLT_PORT!
echo NEO4J_AUTH=!NEO4J_AUTH!


REM ==== SCRIPT ====
echo [1/5] Verificando si existe el contenedor...
docker ps -a --format "{{.Names}}" | findstr /I "!CONTAINER!" >nul
if !ERRORLEVEL! == 0 (
    echo El contenedor !CONTAINER! ya existe, usándolo...
    docker start !CONTAINER! >nul
) else (
    echo [1/5] Iniciando contenedor Neo4j sin autenticacion...
    docker run -d ^
      --name !CONTAINER! ^
      -p!HTTP_PORT!:7474 -p!BOLT_PORT!:7687 ^
      -e NEO4J_AUTH=!NEO4J_AUTH! ^
      -v %cd%/plugins:/plugins ^
      !IMAGE!
    timeout /t 5 >nul
)

echo [2/5] Copiando dump al contenedor...
docker cp !DUMPLOCALDIR!!DUMPFILE! !CONTAINER!:/tmp

echo [3/5] Importando base de datos...
docker exec !CONTAINER! bash -c "cat /tmp/!DUMPFILE! | neo4j-admin database load --from-stdin !DBNAME! || cat /tmp/!DUMPFILE! | neo4j-admin database load --from-stdin !DBNAME! --overwrite-destination=true"

echo [4/5] Configurando base por defecto en neo4j.conf...
docker exec !CONTAINER! bash -c "echo initial.dbms.default_database=!DBNAME! >> /var/lib/neo4j/conf/neo4j.conf"

echo [5/5] Reiniciando contenedor para aplicar cambios...
docker restart !CONTAINER!

echo ==== LISTO ====
echo Accede a Neo4j en http://localhost:!HTTP_PORT! con base de datos !DBNAME!
