# Challenge Public API

This API processes and analyzes data about employees, departments and jobs. It is built with Flask, uses Spark for data processing, and uses MySQL as the database.

The challenge statement is in [docs/challenge.pdf](docs/challenge.pdf).

## Prerequisites
- Docker Desktop installed
- Git installed
- At least 4GB of RAM available
- 2GB of free disk space

## Installation

1. Clone the repository:
```bash
git clone https://github.com/<your-username>/challenge-public-api.git
cd challenge-public-api
```

2. Build and start the containers:
```bash
docker-compose up --build
```

### Notes by operating system:

#### Windows:
- Make sure Docker Desktop is running in WSL 2 mode
- If you use PowerShell, run it as administrator
- You may need to run:
```powershell
wsl --set-default-version 2
```

#### macOS:
- On Apple Silicon Macs, make sure Docker Desktop is set to use Rosetta 2
- You may need to increase the resources assigned to Docker Desktop:
  - Open Docker Desktop
  - Go to Preferences > Resources
  - Adjust CPU and memory as needed

#### Linux:
- Make sure your user is in the docker group:
```bash
sudo usermod -aG docker $USER
```
- Log out and back in after adding the user to the group

## Using the API

Once the containers are running, the API is available at `http://localhost:8080`.

The `curl` commands below are run from the root of the repository (the sample CSV files are in `data/`). It is recommended to run them in order.

### Available endpoints:

1. **Check the database connection**
   - URL: `http://localhost:8080/db-check`
   - Method: GET
   - Description: Checks the connection to the database

2. **Load jobs or departments data**
   - URL: `http://localhost:8080/upload-files-truncate`
   - Method: POST
   - Description: Loads and processes the jobs or departments CSV files (replaces the table contents)
   - Example:
   ```bash
   curl -X POST -F "file=@data/jobs.csv" http://localhost:8080/upload-files-truncate
   curl -X POST -F "file=@data/departments.csv" http://localhost:8080/upload-files-truncate
   ```

3. **Process employees**
   - URL: `http://localhost:8080/process-employees`
   - Method: POST
   - Description: Saves the full file to `hired_employees_historical` and upserts the valid records into `hired_employees`
   - Example:
   ```bash
   curl -X POST -F "file=@data/hired_employees.csv" http://localhost:8080/process-employees
   ```

4. **Query 1: Employees hired by quarter**
   - URL: `http://localhost:8080/query-1`
   - Method: GET
   - Description: Shows the number of employees hired per job and department in 2021, split by quarter

5. **Query 2: Departments hiring above the average**
   - URL: `http://localhost:8080/query-2`
   - Method: GET
   - Description: Lists the departments that hired more employees than the average in 2021

Queries are shown as an HTML table in the browser and as a text table in the terminal:
```bash
curl http://localhost:8080/query-1
```

### Useful commands:

```bash
# View container logs
docker-compose logs -f

# Restart the containers
docker-compose restart

# Rebuild and restart
docker-compose up --build --force-recreate

# Stop and remove the containers
docker-compose down
```

## Project Structure

```
challenge-public-api/
├── app/
│   ├── main.py          # Flask API: endpoints, schemas and processing with Spark
│   ├── render.py        # Rendering of results (HTML table or plain text)
│   └── validators.py    # Validation of received files
├── data/                # Sample CSV files to load into the API
│   ├── departments.csv
│   ├── hired_employees.csv
│   └── jobs.csv
├── db/
│   └── init.sql         # Table creation when MySQL starts
├── docs/
│   └── challenge.pdf    # Challenge statement
├── docker-compose.yml   # MySQL and API services
├── Dockerfile           # API image (Python + Java for Spark)
└── requirements.txt     # Python dependencies
```

## Planned Improvements

- Split `main.py` into modules: configuration, Spark schemas, data access and routes (Flask Blueprints).
- Add automated tests with `pytest` for validation, rendering and endpoints.
- Serve the API with a WSGI server (for example `gunicorn`) instead of `flask run`.
