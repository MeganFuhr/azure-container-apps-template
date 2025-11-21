# Welcome Application

A full-stack application with a TypeScript/React frontend and FastAPI backend that greets users by name.

## Project Structure

```
azure-appservices-builtin-auth/
├── frontend/          # Vite + TypeScript + React frontend
│   ├── src/
│   │   ├── App.tsx
│   │   ├── App.css
│   │   ├── main.tsx
│   │   └── vite-env.d.ts
│   ├── index.html
│   ├── package.json
│   ├── tsconfig.json
│   ├── tsconfig.node.json
│   └── vite.config.ts
└── backend/           # FastAPI backend
    ├── main.py
    └── requirements.txt
```

## Features

- Clean, modern UI with a text input and submit button
- User enters their name and receives a personalized welcome message
- Message displays in large font with smooth animations
- FastAPI backend with CORS enabled for local development
- **Production-ready**: Nginx reverse proxy for Azure Container Apps deployment
- **Portable API configuration**: Environment-based backend URL configuration

## Prerequisites

- Node.js (v16 or higher)
- Python 3.8 or higher
- npm or yarn
- Docker and Docker Compose (for containerized deployment)
- Azure CLI (for Azure deployment)
- Terraform (for infrastructure as code deployment)

## Deployment Methods

This application can be deployed in three different ways:

### Method 1: Azure Deployment (Automated)

Deploy the entire stack to Azure Container Apps using the automated PowerShell script:

1. Navigate to the terraform directory:
   ```powershell
   cd terraform
   ```

2. Copy and configure your variables:
   ```powershell
   cp terraform.tfvars.example terraform.tfvars
   ```

3. Edit `terraform.tfvars` and set your Azure subscription ID:
   ```terraform
   subscription_id = "YOUR_SUBSCRIPTION_ID_HERE"
   project_name = "YOUR_PROJECT_NAME"
   location = "AZURE_REGION"
   ```

4. Run the automated deployment script:
   ```powershell
   .\demo-app-containers-build.ps1
   ```

This script will:
- Log you into Azure
- Initialize Terraform
- Create Azure resources (Resource Group, Container Registry, Container Apps)
- Build and push Docker images to ACR
- Deploy frontend and backend containers
- Output the public URL for your application

### Method 2: Local Development with Docker Compose

Run the entire application stack locally using Docker:

```powershell
# From the root directory
docker-compose up --build

# Or run in detached mode
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

Access the application at `http://localhost`

### Method 3: Local Development (Native)

Run the application natively using Python virtual environment and npm:

#### Backend Setup

1. Navigate to the backend directory:
   ```powershell
   cd backend
   ```

2. Create and activate a virtual environment:
   ```powershell
   python -m venv venv
   .\venv\Scripts\Activate.ps1  # Windows PowerShell
   # or
   source venv/bin/activate      # macOS/Linux
   ```

3. Install Python dependencies:
   ```powershell
   pip install -r requirements.txt
   ```

4. Start the FastAPI server:
   ```powershell
   uvicorn main:app --reload
   ```

   The backend will run on `http://localhost:8000`

#### Frontend Setup

1. Open a new terminal and navigate to the frontend directory:
   ```powershell
   cd frontend
   ```

2. Install dependencies:
   ```powershell
   npm install
   ```

3. Start the development server:
   ```powershell
   npm run dev
   ```

   The frontend will run on `http://localhost:5173`

4. Open your browser to `http://localhost:5173`

## Quick Start Guide

Choose the deployment method that works best for you:

| Method | Use Case | Requirements |
|--------|----------|-------------|
| **Azure (Automated)** | Production deployment | Azure subscription, Docker, Terraform |
| **Docker Compose** | Local testing with containers | Docker Desktop |
| **Native (npm/Python)** | Development and debugging | Node.js, Python |

## Usage

1. Enter a name in the text box
2. Click "Submit" or press Enter
3. See the personalized welcome message displayed

## API Configuration

The frontend uses a configurable API base URL:
- **Local Development (Native)**: Uses `http://localhost:8000/api` by default in Vite dev mode
- **Docker Compose**: Uses `/api` which nginx proxies to the backend container
- **Azure Production**: Uses `/api` by default, which nginx will proxy to the backend service

### Backend URL Configuration (Production)

The nginx reverse proxy uses the `BACKEND_URL` environment variable to determine where to forward API requests. This is set at container runtime:

- **Environment Variable**: `BACKEND_URL` (e.g., `backend:8000` or backend FQDN from Azure)
- **Configured in**: `frontend/nginx.conf` (template), processed by `frontend/docker-entrypoint.sh`
- **Terraform**: See `terraform-example.tf` for how to pass the backend FQDN automatically

For details, see `frontend/BACKEND_URL.md`.

## Docker & Azure Deployment

Ready for containerized deployment to Azure Container Apps:
- Frontend: Nginx container serving React app with reverse proxy
- Backend: Python container running FastAPI

### Deployment Options

For detailed deployment instructions:

1. **Azure Container Apps (Automated)**: Run `.\demo-app-containers-build.ps1` in the `terraform/` directory
2. **Azure CLI (Manual)**: See **[DEPLOYMENT.md](./DEPLOYMENT.md)** for step-by-step Azure CLI deployment
3. **Terraform (Custom)**: See **[terraform/README.md](./terraform/README.md)** for infrastructure customization

The Terraform configuration automatically:
- Creates all required Azure resources
- Sets up Container Registry
- Deploys both frontend and backend containers
- Configures `BACKEND_URL` environment variable automatically

## API Endpoints

### POST `/api/greet`
Accepts a JSON payload with a name and returns a welcome message.

**Request:**
```json
{
  "name": "John"
}
```

**Response:**
```json
{
  "message": "Welcome, John"
}
```

## Technologies Used

### Frontend
- TypeScript
- React 18
- Vite
- CSS3

### Backend
- FastAPI
- Python
- Uvicorn
- Pydantic

## License

See LICENSE file for details.
