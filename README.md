# FoodHub - Docker Compose

FoodHub is a full-stack food ordering application built as a practical project to learn how to build, containerize, and run a multi-container application using Docker Compose.

The application was developed with React, Node.js, Express.js, and PostgreSQL, then containerized into separate services and connected together using Docker Compose.

## Project Overview

FoodHub allows users to:

- Browse food products
- Search and filter products
- Add products to a shopping cart
- Register and log in
- Authenticate using JWT
- Checkout and place orders
- View previous orders

The main goal of this project was to understand how a full-stack application moves from a local development environment to a containerized architecture.

## Architecture

The application consists of three main services:

```text
                         Browser
                            |
                            v
                  +-------------------+
                  | React + Nginx     |
                  |    Frontend       |
                  +---------+---------+
                            |
                            v
                  +-------------------+
                  | Node.js + Express |
                  |     Backend       |
                  +---------+---------+
                            |
                            | database:5432
                            v
                  +-------------------+
                  |    PostgreSQL     |
                  |     Database      |
                  +---------+---------+
                            |
                            v
                     Docker Volume
                     postgres_data
```

Docker Compose is responsible for running the services together and providing the network between them.

## Technologies

### Application

- React
- Vite
- Node.js
- Express.js
- PostgreSQL

### Authentication

- JWT
- bcrypt

### Containerization

- Docker
- Docker Compose
- Nginx
- Docker Networks
- Docker Volumes

## Docker Architecture

The project runs three main containers:

```text
foodhub-frontend
foodhub-backend
foodhub-database
```

### Frontend

The React application is built using Vite.

A multi-stage Docker build is used to build the application with Node.js and then serve the production files using Nginx.

```text
Node.js
   |
   v
npm ci
   |
   v
React / Vite Build
   |
   v
dist/
   |
   v
Nginx
```

### Backend

The backend is built with Node.js and Express.js.

It provides the REST API for authentication, products, cart operations, and orders.

### Database

PostgreSQL stores the application's persistent data.

The database is initialized automatically using SQL scripts stored in the `database` directory.

## Docker Networking

One of the main concepts practiced in this project was container-to-container communication.

The backend does not connect to PostgreSQL using `localhost`.

Inside Docker, `localhost` refers to the current container.

Instead, the backend connects to PostgreSQL using the Docker Compose service name:

```text
database:5432
```

The communication flow is:

```text
Frontend
   |
   v
Backend
   |
   | database:5432
   v
PostgreSQL
```

Docker Compose provides the internal network and DNS that allow the services to communicate using their service names.

## Persistent Storage

PostgreSQL uses a Docker named volume:

```text
postgres_data
```

The volume keeps database data separate from the PostgreSQL container lifecycle.

This allows the database container to be recreated without automatically losing its stored data.

To stop the containers while preserving the database:

```bash
docker compose down
```

Do not add `-v` or manually remove the Compose volume when you need to keep the data.
The Compose project name is pinned so routine starts continue using the existing
`docker-compose-project_postgres_data` volume.

## Security hardening

### Local credentials

Copy `.env.example` to `.env` and `backend/.env.example` to `backend/.env`, then
replace every placeholder with a unique, high-entropy value from a password
manager or secret manager. The Compose database uses `DB_PASSWORD` for its
administrative account and `DB_APP_PASSWORD` for the restricted application
account. The backend uses that same application password and `JWT_SECRET`.
Never commit either `.env` file or paste credential values into logs or reports.
The Docker build contexts exclude local environment files.

Changing `POSTGRES_PASSWORD` does not change the password in an already
initialized database volume. Rotate the database role password in PostgreSQL
and update the corresponding Kubernetes Secret/local environment file together.
For AKS, use Azure Workload Identity with the Key Vault Secrets Store CSI Driver
or External Secrets Operator, and grant workloads access only to the required
secret names.

### Container and Kubernetes controls

Compose and Kubernetes app containers run as non-root users, drop Linux
capabilities, disallow privilege escalation, and use read-only root filesystems
with writable temporary filesystems only where needed. PostgreSQL uses UID 999,
restricted capabilities, and a read-only root filesystem. Kubernetes workloads
use dedicated ServiceAccounts with token mounting disabled, Restricted Pod
Security Admission labels, resource requests/limits, and a ResourceQuota.

The Kubernetes manifests are under `k8s/`. The `foodhub-secrets` and
`foodhub-tls` Secrets must be provisioned separately; do not commit their
values. The database deployment uses the existing `foodhub-postgres-pvc`; do
not delete or replace it. Applying a changed single-replica database Deployment
causes a short database outage, even though its PVC is retained.

Least-privilege NetworkPolicy resources are in `k8s/network-policies.yaml`.
They are applied in Minikube. Connectivity checks confirmed DNS and
backend-to-PostgreSQL traffic are allowed, frontend-to-PostgreSQL and
backend-to-frontend traffic are blocked, and Ingress still reaches both
frontend and API. Re-run both allowed and denied connectivity checks if the CNI
or cluster configuration changes.

The NGINX Ingress redirects HTTP to HTTPS, uses `foodhub-tls`, applies request
limits, and serves security headers. Check certificate validity and renew it
before expiry. Kubernetes Secret encryption at rest and API audit logging are
not enabled by this Minikube profile; configure both for a production cluster.

### Dependency and image scanning

Run `npm audit` in both `backend/` and `frontend/` and run the project's tests,
lint, and production build before publishing images. The current base images
are versioned and digest-pinned; pin published application images by digest as
well. Add an authenticated image scanner (for example Trivy or Docker Scout)
to CI before pushing images, and fail builds on agreed vulnerability
thresholds. Keep dependency and base-image updates regular.

## Database

The main database tables are:

```text
users
products
carts
cart_items
orders
order_items
```

Database initialization scripts:

```text
database/
├── 001_schema.sql
├── 002_products.sql
└── 003_product_image_paths.sql
```

## Authentication

FoodHub uses JWT-based authentication.

Passwords are hashed using bcrypt before being stored in PostgreSQL.

Authenticated requests use:

```text
Authorization: Bearer <token>
```

The backend validates the token and identifies the authenticated user before handling protected operations such as orders.

## Project Structure

```text
foodhub-docker-compose/
|
├── backend/
│   ├── src/
│   ├── Dockerfile
│   ├── package.json
│   └── package-lock.json
|
├── frontend/
│   ├── src/
│   ├── public/
│   ├── Dockerfile
│   ├── package.json
│   └── package-lock.json
|
├── database/
│   ├── 001_schema.sql
│   ├── 002_products.sql
│   └── 003_product_image_paths.sql
|
├── docker-compose.yml
├── .gitignore
└── README.md
```

## Running the Project

Make sure Docker Desktop is running.

Clone the repository:

```bash
git clone git@github.com:TomasTawfik/foodhub-docker-compose.git
```

Move into the project:

```bash
cd foodhub-docker-compose
```

Create the ignored `.env` files as described in
[Local credentials](#local-credentials) and replace all example placeholders.

Start the application:

```bash
docker compose up -d
```

Check the running services:

```bash
docker compose ps
```

View the logs:

```bash
docker compose logs
```

The application will be available at:

```text
http://localhost:8080
```

To stop the application:

```bash
docker compose down
```

## What I Practiced

This project helped me connect application development with containerization and infrastructure.

During the project, I practiced:

- Building a full-stack application
- Working with React and JavaScript
- Building REST APIs with Express.js
- Connecting Node.js to PostgreSQL
- Implementing JWT authentication
- Creating Dockerfiles
- Building Docker images
- Running Docker containers
- Using Docker Compose
- Understanding Docker networking
- Using Docker service names for internal communication
- Managing persistent storage with Docker volumes
- Using environment variables for configuration
- Using Nginx to serve a production React build
- Understanding the difference between local and containerized environments

The main lesson from this project was understanding how multiple application services communicate and work together as one system.

## Demo

The demo shows the FoodHub application running with Docker Compose, including:

- Docker images
- Docker containers
- Docker volumes
- Docker Compose
- Application runtime
- Authentication
- Products
- Cart
- Checkout
- Orders

### Demo Video

Demo video will be added here.

## Next Step

This project is the first stage of the FoodHub architecture journey.

The next step is to take the same application and move from Docker Compose to Kubernetes.

The planned progression is:

```text
FoodHub Application
        |
        v
Docker
        |
        v
Docker Compose
        |
        v
Kubernetes
        |
        v
Azure / AKS
        |
        v
Terraform
```

The goal is to continue using the same application while learning how the architecture changes at each stage and why each technology is useful.
