# FoodHub — Full-Stack Application with Docker Compose & Kubernetes

A containerized three-tier food ordering application built to explore how real-world applications are developed, containerized, deployed, secured, and managed using Docker, Docker Compose, and Kubernetes.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Project Goals](#project-goals)
- [Application Architecture](#application-architecture)
- [Technology Stack](#technology-stack)
- [Application Features](#application-features)
- [Docker and Docker Compose](#docker-and-docker-compose)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Security Implementation](#security-implementation)
- [Networking](#networking)
- [Storage Management](#storage-management)
- [Resource Management and Scaling](#resource-management-and-scaling)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Kubernetes Setup](#kubernetes-setup)
- [Demo Videos](#demo-videos)
- [What I Learned](#what-i-learned)
- [Future Improvements](#future-improvements)

---

## Project Overview

FoodHub is a full-stack food ordering application developed as a practical infrastructure and DevOps learning project.

The application consists of three main components:

- **Frontend:** A React application built with Vite.
- **Backend:** A REST API developed using Node.js and Express.js.
- **Database:** PostgreSQL for persistent application data.

The project started with building and understanding the application components, then moved to containerization using Docker and orchestration using Docker Compose.

After that, the same application was deployed to Kubernetes to explore container orchestration, service discovery, networking, persistent storage, security, resource management, and scaling.

The main focus was not only to run the application, but also to understand how its components communicate and how infrastructure is designed to support a multi-tier application.

## Project Goals

The main objectives of this project were:

- Understand the architecture of a multi-tier application.
- Learn how frontend, backend, and database components communicate.
- Build Docker images for application services.
- Manage multiple containers using Docker Compose.
- Understand container networking and service discovery.
- Deploy the same application using Kubernetes.
- Configure internal and external application networking.
- Implement persistent database storage.
- Apply container and Kubernetes security practices.
- Manage CPU and memory resources.
- Configure Horizontal Pod Autoscaling.

## Application Architecture

FoodHub follows a three-tier architecture.

```text
                         Users
                           |
                           v
                       Web Browser
                           |
                           v
                 +-------------------+
                 |     Frontend      |
                 |    React + Nginx  |
                 +---------+---------+
                           |
                           v
                 +-------------------+
                 |      Backend      |
                 |   Node.js + API   |
                 |      Express      |
                 +---------+---------+
                           |
                           v
                 +-------------------+
                 |     Database      |
                 |    PostgreSQL     |
                 +---------+---------+
                           |
                           v
                    Persistent Data
```

### Application Components

| Component | Technology | Responsibility |
|---|---|---|
| Frontend | React, Vite, Nginx | User interface and application access |
| Backend | Node.js, Express.js | REST API, authentication, and application logic |
| Database | PostgreSQL | Persistent application data |

The same application is deployed using two different approaches:

1. Docker Compose for managing the application containers.
2. Kubernetes for orchestrating and managing the application workloads.

## Technology Stack

| Category | Technologies |
|---|---|
| Frontend | React, Vite, JavaScript |
| Backend | Node.js, Express.js |
| Database | PostgreSQL |
| Authentication | JWT, bcrypt |
| Web Server | Nginx |
| Containerization | Docker, Docker Compose |
| Orchestration | Kubernetes |
| Networking | Docker Networking, Kubernetes Services, Ingress |
| Storage | Docker Volumes, PersistentVolumeClaims |
| Security | TLS, Kubernetes Secrets, NetworkPolicies, Pod Security |
| Infrastructure Management | Resource Requests, Limits, ResourceQuota, HPA |
| Development Environment | Windows 11, VS Code |

---

## Application Features

FoodHub provides the following application functionality:

- Browse available food products.
- Search and filter products.
- Add products to a shopping cart.
- Register and log in.
- Authenticate users using JSON Web Tokens (JWT).
- Checkout and place orders.
- View previous orders.

### Authentication

The backend provides JWT-based authentication.

Passwords are hashed using bcrypt before being stored in PostgreSQL.

Authenticated API requests use the following authorization header:

```http
Authorization: Bearer <token>
```

The backend validates the token before processing protected operations.

---

## Docker and Docker Compose

The first infrastructure stage focused on containerizing the application and managing its services using Docker Compose.

Three main services are defined in the Compose configuration:

| Service | Container Name | Image |
|---|---|---|
| Frontend | foodhub-frontend | foodhub-frontend:1.0.0 |
| Backend | foodhub-backend | foodhub-backend:1.0.0 |
| Database | foodhub-database | PostgreSQL 18 |

### Docker Image Building

Custom Docker images are built for the frontend and backend.

The frontend uses a multi-stage Docker build:

```text
Node.js Build Environment
          |
          v
       npm ci
          |
          v
    Vite Production Build
          |
          v
       dist/
          |
          v
      Nginx Server
```

This separates the frontend build environment from the final Nginx runtime image.

### Docker Compose Services

Docker Compose manages the application services and their dependencies.

The configuration includes:

- Service definitions and container configuration.
- Custom frontend and backend image builds.
- Internal service-to-service communication.
- Environment-based application configuration.
- Health checks.
- Service startup dependencies.
- Persistent database storage.
- CPU and memory limits.

### Docker Networking

Docker Compose provides internal networking and service discovery.

The backend connects to PostgreSQL using the database service name:

```text
database:5432
```

Instead of using `localhost`, Docker's internal DNS resolves the service name to the appropriate container.

### Persistent Storage

PostgreSQL uses a named Docker volume:

```yaml
volumes:
  postgres_data:
```

This keeps database data separate from the database container lifecycle.

The database can be stopped and recreated without automatically removing its stored data.

To stop the application while preserving the volume:

```bash
docker compose down
```

Avoid using `docker compose down -v` when you need to preserve database data.

### Container Security

The Compose configuration includes several security controls:

- Non-root container users.
- Read-only root filesystems.
- Dropped Linux capabilities.
- `no-new-privileges`.
- Writable temporary filesystems only where required.
- CPU and memory limits.
- Health checks for application services.

---

## Kubernetes Deployment

After containerizing the application, the next stage was deploying the same application architecture using Kubernetes.

The Kubernetes manifests are maintained in the `k8s/` directory.

The deployment separates the application into independent workloads and services.

### Kubernetes Workloads

The project uses three main Deployments:

| Deployment | Replicas | Container |
|---|---:|---|
| foodhub-frontend | 3 | Frontend |
| foodhub-backend | 3 | Backend |
| foodhub-database | 1 | PostgreSQL |

The frontend and backend use RollingUpdate deployment strategies.

The application images are configured for local Kubernetes use with `imagePullPolicy: Never`.

### Kubernetes Services

ClusterIP Services provide internal communication between application components.

| Service | Port | Target |
|---|---:|---|
| foodhub-frontend-service | 80 | 8080 |
| foodhub-backend-service | 3000 | 3000 |
| foodhub-database-service | 5432 | 5432 |

The frontend communicates with the backend using the backend Service name.

The backend communicates with PostgreSQL using:

```text
foodhub-database-service:5432
```

### Ingress

An NGINX Ingress Controller is used to expose the application through a single entry point.

The configured hostname is:

```text
foodhub.local
```

The Ingress routes requests as follows:

| Path | Destination |
|---|---|
| `/` | Frontend Service |
| `/api` | Backend Service |

The Ingress configuration includes:

- HTTP to HTTPS redirection.
- TLS termination using the `foodhub-tls` Secret.
- Request body size restrictions.
- Connection and read timeouts.
- Request rate limiting.
- Security-related response headers.

### Configuration Management

The project uses:

- ConfigMaps for non-sensitive configuration and database initialization scripts.
- Kubernetes Secrets for sensitive application credentials.
- Dedicated ServiceAccounts for the frontend, backend, and database workloads.

Automatic ServiceAccount token mounting is disabled for these application workloads.

### Health Checks

Kubernetes probes are configured to monitor application health.

These include:

- Liveness probes.
- Readiness probes.
- Startup configuration where required.

They help Kubernetes determine whether containers are healthy and ready to receive traffic.

---

## Security Implementation

Security was considered in both Docker Compose and Kubernetes deployments.

### Container Security

Application containers use:

- Non-root execution.
- Read-only root filesystems.
- Dropped Linux capabilities.
- Restricted privilege escalation.
- Temporary writable filesystems only where required.

### Kubernetes Security

The Kubernetes configuration includes:

- Dedicated ServiceAccounts.
- Disabled automatic ServiceAccount token mounting.
- Restricted Pod Security Admission labels.
- Resource requests and limits.
- ResourceQuota.
- Kubernetes Secrets for sensitive values.
- NetworkPolicies to restrict communication.

### Network Isolation

NetworkPolicies are used to control communication between application workloads.

The intended communication rules are:

| Source | Destination | Access |
|---|---|---|
| Ingress Controller | Frontend | Allowed |
| Ingress Controller | Backend | Allowed |
| Backend | Database | Allowed |
| Frontend | Database | Blocked |
| Backend | Frontend | Blocked |

DNS traffic is allowed for workloads that require name resolution.

Connectivity checks were performed in Minikube to verify the allowed and denied traffic paths.

### TLS

HTTPS is configured at the NGINX Ingress layer using a Kubernetes TLS Secret.

The TLS certificate and private key are provisioned separately and are not stored in the repository.

### Security Considerations

The current Minikube environment does not enable Kubernetes Secret encryption at rest or API audit logging.

These controls should be configured when moving to a production Kubernetes environment.

---

## Networking

The project demonstrates networking at two levels.

### Docker Networking

Docker Compose provides internal DNS and service discovery.

The backend uses the Compose database service name to connect to PostgreSQL.

### Kubernetes Networking

Kubernetes networking is implemented using:

- ClusterIP Services for internal communication.
- Ingress for external HTTP/HTTPS access.
- NetworkPolicies for workload traffic isolation.
- DNS for internal service discovery.

This provides a clear separation between internal application communication and external application access.

---

## Storage Management

### Docker Compose

PostgreSQL uses a named Docker volume:

```text
postgres_data
```

This preserves database data across container recreation.

### Kubernetes

PostgreSQL uses a PersistentVolumeClaim:

```text
foodhub-postgres-pvc
```

The claim is configured with:

- Access mode: ReadWriteOnce
- Requested storage: 1Gi

The database Deployment mounts the persistent storage to retain database data independently of the database Pod lifecycle.

The database initialization scripts are provided through a ConfigMap.

**Important:** The database PVC contains persistent data. Avoid deleting or replacing it unless you intend to remove the stored database data.

---

## Resource Management and Scaling

Kubernetes resource management is configured to provide resource boundaries for application workloads.

### Resource Requests and Limits

CPU and memory requests and limits are configured for the frontend, backend, and database containers.

The frontend and backend configurations include:

| Workload | CPU Request | Memory Request | CPU Limit | Memory Limit |
|---|---:|---:|---:|---:|
| Frontend | 25m | 32Mi | 250m | 128Mi |
| Backend | 100m | 128Mi | 500m | 512Mi |

The database workload also has configured CPU and memory requests and limits.

### ResourceQuota

A ResourceQuota is configured to control resource consumption within the namespace.

The configuration includes limits for:

- Pod count.
- CPU requests and limits.
- Memory requests and limits.
- PersistentVolumeClaims.
- Storage requests.

### Horizontal Pod Autoscaler

Horizontal Pod Autoscalers are configured for the frontend and backend.

| HPA | Minimum Replicas | Maximum Replicas | CPU Target |
|---|---:|---:|---:|
| foodhub-frontend-hpa | 3 | 6 | 70% |
| foodhub-backend-hpa | 3 | 6 | 70% |

Metrics Server is enabled in the Minikube environment to provide resource metrics.

**Note:** HPA resources are configured in the project. Their configuration should not be interpreted as proof of successful scaling under a production load test.

---

## Project Structure

The repository contains the application source code, Docker configuration, database initialization scripts, and Kubernetes manifests.

```text
foodhub-docker-compose-and-k8s/
│
├── frontend/
│   ├── src/
│   ├── public/
│   ├── Dockerfile
│   ├── package.json
│   └── package-lock.json
│
├── backend/
│   ├── src/
│   ├── Dockerfile
│   ├── package.json
│   └── package-lock.json
│
├── database/
│   ├── 001_schema.sql
│   ├── 002_products.sql
│   └── 003_product_image_paths.sql
│
├── k8s/
│   └── Kubernetes manifests
│
├── docker-compose.yml
├── .gitignore
└── README.md
```

The exact Kubernetes manifest filenames and folder organization are available in the `k8s/` directory.

---

## Getting Started

### Prerequisites

To run the Docker Compose version, you need:

- Git
- Docker Desktop
- Docker Compose

### Clone the Repository

```bash
git clone https://github.com/TomasTawfik/foodhub-docker-compose-and-k8s.git
```

Move into the project directory:

```bash
cd foodhub-docker-compose-and-k8s
```

### Configure Environment Variables

Create the required local environment files using the provided example files.

The root `.env` file must contain the required database credentials:

- `DB_PASSWORD`
- `DB_APP_PASSWORD`

The backend environment configuration also requires:

- `DB_APP_PASSWORD`
- `JWT_SECRET`

Use unique, strong values for all credentials.

Do not commit `.env` files or expose credentials in screenshots, videos, or logs.

### Build and Start the Application

```bash
docker compose up -d --build
```

Check the running containers:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs
```

Open FoodHub in your browser:

```text
http://localhost:8080
```

### Stop the Application

```bash
docker compose down
```

This stops and removes the containers while preserving the named database volume.

---

## Kubernetes Setup

The Kubernetes deployment was developed and tested using Minikube.

### Prerequisites

- Docker Desktop
- Minikube
- kubectl
- Kubernetes Ingress Controller
- Metrics Server

### Start Minikube

```bash
minikube start
```

Enable the required addons where they are not already enabled:

```bash
minikube addons enable ingress
minikube addons enable metrics-server
```

### Build Application Images

Build the application images using the same names and tags configured in the Kubernetes Deployments:

```bash
docker build -t foodhub-backend:1.0.0 ./backend
docker build -t foodhub-frontend:1.0.0 ./frontend
```

Make sure the images are available to the Minikube cluster before deploying the workloads.

### Configure Kubernetes Secrets

Before applying the workloads, provision the required Kubernetes Secrets:

- `foodhub-secrets` for application credentials.
- `foodhub-tls` for the Ingress TLS certificate and private key.

Use the keys expected by the Kubernetes Deployment manifests.

Do not commit secret values or private TLS keys to GitHub.

### Apply Kubernetes Manifests

From the repository root, apply the Kubernetes YAML manifests in the `k8s/` directory.

```bash
kubectl apply -f k8s/
```

If the manifests are organized into subdirectories, apply the relevant directories according to the repository structure and ensure that Secrets are available before their workloads start.

### Check Kubernetes Resources

Check Pods:

```bash
kubectl get pods
```

Check Deployments:

```bash
kubectl get deployments
```

Check Services:

```bash
kubectl get services
```

Check Ingress:

```bash
kubectl get ingress
```

Check Horizontal Pod Autoscalers:

```bash
kubectl get hpa
```

Check resource usage:

```bash
kubectl top pods
```

### Access the Application

The configured Ingress hostname is:

```text
foodhub.local
```

For the local Minikube setup, the hostname must resolve to the local machine, and the Ingress Controller must be reachable.

For example, the Windows hosts file can include:

```text
127.0.0.1 foodhub.local
```

A local port-forward to the Ingress Controller can be used:

```bash
kubectl port-forward -n ingress-nginx service/ingress-nginx-controller 18443:443
```

Then open:

```text
https://foodhub.local:18443
```

The browser may show a certificate warning if the locally provisioned TLS certificate is not trusted by the operating system.

---

## Demo Videos

The following demonstrations will show the application running in both environments.

### Docker Compose Demo

**Video:** [Add Docker Compose Demo Link]

The demonstration will cover:

- Building Docker images.
- Starting the application services.
- Running containers.
- Docker Compose service communication.
- Persistent database volume.
- Application functionality.

### Kubernetes Demo

**Video:** [Add Kubernetes Demo Link]

The demonstration will cover:

- Kubernetes application deployment.
- Pods and Deployments.
- Internal Services.
- Ingress and HTTPS access.
- Persistent database storage.
- NetworkPolicies.
- ResourceQuota and resource limits.
- Horizontal Pod Autoscaler configuration.

---

## What I Learned

Working on FoodHub helped me connect application development with infrastructure and DevOps concepts.

During this project, I gained practical experience with:

- Understanding three-tier application architecture.
- Working with frontend, backend, and database components.
- Building Docker images.
- Writing and managing Dockerfiles.
- Containerizing a multi-tier application.
- Managing multiple services using Docker Compose.
- Understanding container networking and service discovery.
- Managing persistent data using Docker Volumes.
- Deploying workloads using Kubernetes.
- Managing Deployments, Pods, and Services.
- Configuring Kubernetes Ingress and TLS.
- Managing application configuration and Secrets.
- Implementing Kubernetes NetworkPolicies.
- Applying container and Pod security controls.
- Managing CPU and memory resources.
- Configuring PersistentVolumeClaims.
- Configuring Horizontal Pod Autoscalers.
- Monitoring Kubernetes resource usage with Metrics Server.

The most important lesson was understanding how an application moves from a local development environment to a containerized environment and then to a Kubernetes-managed infrastructure.

---

## Future Improvements

The project provides a foundation for further infrastructure automation and cloud deployment.

Possible future improvements include:

- Deploying the application to Azure Kubernetes Service (AKS).
- Provisioning Azure infrastructure using Terraform.
- Implementing CI/CD pipelines.
- Adding automated testing and deployment workflows.
- Integrating container image vulnerability scanning.
- Implementing centralized logging and monitoring.
- Performing structured load testing and validating autoscaling behavior.

These are potential next steps and are not presented as completed features of the current project.

---

## Author

**Tomas**

Cloud / DevOps Engineering Learner

GitHub: [TomasTawfik](https://github.com/TomasTawfik)

---

*FoodHub was built as a hands-on learning project to understand the complete journey from application development to containerization and Kubernetes deployment.*
