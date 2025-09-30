# Graph Databases Course Repository

This repository contains materials and database dumps for a Graph Databases course, specifically focused on Neo4j implementations and practices.

## Repository Structure

```
graph-dbs-course/
├── plugins/                          # Neo4j APOC plugins
│   ├── apoc-5.25.0-extended.jar     # Extended APOC procedures
│   └── apoc-5.25.1-core.jar         # Core APOC procedures
├── practica-2/                       # Practice 2 materials
│   └── dumps/
│       └── minigraphweb.db.dump     # MiniGraphWeb database dump
├── practica-3/                       # Practice 3 materials
│   └── dumps/
│       ├── northwindhg.db.dump      # Northwind graph database dump
│       └── rivers.db.dump           # Rivers database dump
├── practica-5/
├── practica-6/
├── .gitattributes                    # Git attributes and LFS configuration
├── .gitignore                        # Git ignore file
├── script-neo4j.bat                  # Neo4j Docker setup script
├── script-sparql.bat                 # Virtuoso (SPARQL) Docker setup script
└── README.md                         # This file

**Note**: Database dump files (`.dump`) and JAR plugins may be stored using Git LFS due to their large size.
```

## Prerequisites

Before using this repository, ensure you have the following installed:

- **Docker**: Required to run Neo4j and Virtuoso containers
- **Git LFS**: Required to download large database dump files and JAR plugins
- **Windows PowerShell** or **Command Prompt**: To run the batch scripts

### Installing Git LFS

If you don't have Git LFS installed:

1. **Download and install** from [git-lfs.github.io](https://git-lfs.github.io/)
2. **Or install via package manager**:
   - **Windows (Chocolatey)**: `choco install git-lfs`
   - **Windows (Scoop)**: `scoop install git-lfs`
   - **macOS (Homebrew)**: `brew install git-lfs`
   - **Linux**: `sudo apt install git-lfs` (Ubuntu/Debian)

3. **Initialize Git LFS** in your local repository:
   ```bash
   git lfs install
   ```

4. **Pull the large files**:
   ```bash
   git lfs pull
   ```

## Database Dumps

### Practice 2 - MiniGraphWeb
- **File**: `practica-2/dumps/minigraphweb.db.dump`
- **Description**: A small graph database for learning basic Neo4j concepts

### Practice 3 - Northwind & Rivers
- **File**: `practica-3/dumps/northwindhg.db.dump`
- **Description**: Northwind database converted to graph format (hierarchical graph)
- **File**: `practica-3/dumps/rivers.db.dump`
- **Description**: Rivers and geographical data in graph format

## APOC Plugins

The repository includes APOC (Awesome Procedures on Cypher) plugins for Neo4j:

- **apoc-5.25.0-extended.jar**: Extended procedures for advanced graph operations
- **apoc-5.25.1-core.jar**: Core APOC procedures for data import/export and utilities

These plugins are automatically mounted to the Neo4j container when using the provided script.

## Neo4j (Cypher) workflow

The `script-neo4j.bat` file automates the setup of a Neo4j Docker container with your database dumps. It uses environment variables from a `.env` file so you can customize settings without modifying the script itself.

**Important**: This script reads environment variables from the root `.env` file. Make sure `.env` exists and is correctly filled out before running the script.

### How to Run

1. **Create a `.env` file** in the repository root
2. **Open Command Prompt or PowerShell** in the repository root directory
3. **Execute the script**:
   ```bash
  script-neo4j.bat
   ```

### What the Script Does

The script performs the following steps automatically:

1. **Container Check**: Verifies if the Neo4j container already exists
2. **Container Creation/Start**: 
   - If container exists: starts the existing container
  - If not: creates a new Neo4j container with:
    - Authentication as configured by `NEO4J_AUTH`
    - APOC plugins mounted from `plugins/`
    - Ports 7474 (HTTP) and 7687 (Bolt) exposed
3. **Database Import**: Copies and imports the database dump
4. **Configuration**: Sets the imported database as default
5. **Restart**: Restarts the container to apply changes

### Accessing Neo4j

After the script completes successfully:

- **Web Interface**: Open http://localhost:7474 in your browser (or the port specified in your `.env` file)
- **Database**: The configured database will be loaded and set as default
- **Authentication**: Based on your `.env` configuration (default: no authentication required)

### `.env` example for Neo4j

Create or edit the `.env` file with content like:

```env
NEO4J_IMAGE=neo4j:5.25.1-community
CONTAINER_NAME=neo4j-practica-3-northwindhg
DB_NAME=northwindhg
DUMP_LOCAL_DIR=./practica-3/dumps/
DUMP_FILE=northwindhg.db.dump
HTTP_PORT=7474
BOLT_PORT=7687
NEO4J_AUTH=none
```

### Example: Using MiniGraphWeb Database

To use the MiniGraphWeb database from Practice 2, modify your `.env` file:

```env
CONTAINER_NAME=neo4j-practica-2-minigraphweb
DB_NAME=minigraphweb
DUMP_LOCAL_DIR=./practica-2/dumps/
DUMP_FILE=minigraphweb.db.dump
```

### Troubleshooting

**Container already exists**: The script will reuse existing containers. To start fresh:
```bash
docker stop neo4j-practica-3-northwindhg
docker rm neo4j-practica-3-northwindhg
```

**Port conflicts**: If the default ports are in use, modify the port configuration in your `.env` file:
```env
HTTP_PORT=7475
BOLT_PORT=7688
```

**Permission issues**: Run Command Prompt as Administrator if you encounter permission errors.

**Missing .env file**: Create the file manually if needed and ensure it follows the example above.

**Windows encoding issues**: If you're on Windows and the script doesn't work out of the box, it may be due to the encoding of the `.env` file. Try these solutions:

1. **Recreate the .env file with proper encoding**:
   ```bash
   del .env
   copy .env.example .env
   ```

2. **Use PowerShell instead of Command Prompt**:
   ```powershell
   Copy-Item .env.example .env
   ```

3. **If still having issues, create the .env file manually**:
   - Open Notepad
   - Copy the contents from `.env.example`
   - Save as `.env` with "UTF-8" encoding (not UTF-8 with BOM)
   - Make sure the file is saved in the repository root directory

4. **Alternative: Use WSL (Windows Subsystem for Linux)** if available on your system.

**Git LFS issues**: If you encounter problems with large files not downloading:

1. **Check if Git LFS is installed**:
   ```bash
   git lfs version
   ```

2. **Initialize Git LFS** (if not already done):
   ```bash
   git lfs install
   ```

3. **Pull LFS files manually**:
   ```bash
   git lfs pull
   ```

4. **If files show as pointers instead of actual content**:
   ```bash
   git lfs checkout
   ```

5. **For fresh clones, ensure LFS is set up before pulling**:
   ```bash
   git clone <repository-url>
   cd graph-dbs-course
   git lfs install
   git lfs pull
   ```

---

## Virtuoso (SPARQL) workflow

The `script-sparql.bat` file automates the setup of an OpenLink Virtuoso container to run SPARQL queries via the built-in endpoint. It uses environment variables from a `.env.sparql` file.

**Important**: This script reads environment variables from the root `.env.sparql` file. Make sure `.env.sparql` exists and is correctly filled out before running the script.

### How to Run

1. **Create a `.env.sparql` file** in the repository root
2. **Open Command Prompt or PowerShell** in the repository root directory
3. **Execute the script**:
   ```bash
   script-sparql.bat
   ```

### `.env.sparql` example for Virtuoso

Use values similar to the following:

```env
VIRTUOSO_IMAGE=openlink/virtuoso-opensource-7:latest
CONTAINER_NAME=virtuoso-sparql
DB_NAME=dataset
HTTP_PORT=8890
ISQL_PORT=1111
VOLUME_DIR=data/virtuoso
DBA_PASSWORD=dba
```

Notes:
- If you keep `DBA_PASSWORD=dba` (default), the script will not pass it explicitly to the container. Set a stronger password for non-local setups.
- `VOLUME_DIR` is created if missing and mapped to the container at `/database`.

### What the Script Does

1. Checks for an existing container, starts it if present, or creates a new one
2. Waits until Virtuoso is ready to accept connections
3. Grants SPARQL update permissions to the `SPARQL` user
4. Tests `dba` login via `isql`
5. Prints access information

### Accessing Virtuoso

- SPARQL endpoint: `http://localhost:HTTP_PORT/sparql`
- Conductor (admin UI): `http://localhost:HTTP_PORT/conductor`
- User: `dba`
- Password: value of `DBA_PASSWORD`

### Troubleshooting (Virtuoso)

- **Container not starting**: Verify `VIRTUOSO_IMAGE` exists and ports are free.
- **Readiness timeout**: The script waits up to ~60s; check container logs if it times out.
- **Port conflicts**: Adjust `HTTP_PORT` and `ISQL_PORT` in `.env.sparql`.
- **Permissions on data dir**: Ensure `VOLUME_DIR` is writable by Docker.
- **Missing `.env.sparql`**: Create it manually if no example file is present.
