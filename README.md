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
├── .env.example                      # Environment configuration template
├── .gitattributes                    # Git attributes and LFS configuration
├── .gitignore                        # Git ignore file
├── script.bat                        # Neo4j Docker setup script
└── README.md                         # This file

**Note**: Database dump files (`.dump`) and JAR plugins are stored using Git LFS due to their large size.
```

## Prerequisites

Before using this repository, ensure you have the following installed:

- **Docker**: Required to run Neo4j containers
- **Git LFS**: Required to download large database dump files and JAR plugins
- **Windows PowerShell** or **Command Prompt**: To run the batch script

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

## Configuration

The script uses environment variables from a `.env` file for configuration. This makes it easy to customize settings without modifying the script itself.

### Initial Setup

1. **Copy the environment template**:
   ```bash
   copy .env.example .env
   ```

2. **Edit the `.env` file** to match your desired configuration (optional - defaults work for most cases)

### Current Default Configuration

The `.env.example` file contains the default configuration for **Practice 3 - Northwind**:
- **Container Name**: `neo4j-practica-3-northwindhg`
- **Database**: `northwindhg`
- **Neo4j Version**: `5.25.1-community`
- **Ports**: 7474 (HTTP), 7687 (Bolt)
- **Authentication**: Disabled

## Using the script.bat

The `script.bat` file automates the setup of a Neo4j Docker container with your database dumps. Here's how to use it:

### How to Run

1. **Ensure you have a `.env` file** (copy from `.env.example` if needed)
2. **Open Command Prompt or PowerShell** in the repository root directory
3. **Execute the script**:
   ```bash
   script.bat
   ```

### What the Script Does

The script performs the following steps automatically:

1. **Container Check**: Verifies if the Neo4j container already exists
2. **Container Creation/Start**: 
   - If container exists: starts the existing container
   - If not: creates a new Neo4j container with:
     - No authentication required (`NEO4J_AUTH=none`)
     - APOC plugins mounted
     - Ports 7474 and 7687 exposed
3. **Database Import**: Copies and imports the database dump
4. **Configuration**: Sets the imported database as default
5. **Restart**: Restarts the container to apply changes

### Accessing Neo4j

After the script completes successfully:

- **Web Interface**: Open http://localhost:7474 in your browser (or the port specified in your `.env` file)
- **Database**: The configured database will be loaded and set as default
- **Authentication**: Based on your `.env` configuration (default: no authentication required)

### Customizing the Configuration

To use different database dumps or change settings, edit the `.env` file:

```env
# Container Configuration
CONTAINER_NAME=neo4j-practica-3-northwindhg

# Database Configuration
DB_NAME=northwindhg

# Dump File Configuration
DUMP_LOCAL_DIR=./practica-3/dumps/
DUMP_FILE=northwindhg.db.dump

# Port Configuration
HTTP_PORT=7474
BOLT_PORT=7687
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

**Missing .env file**: If you get an error about missing `.env` file, make sure to copy `.env.example` to `.env`:
```bash
copy .env.example .env
```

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
