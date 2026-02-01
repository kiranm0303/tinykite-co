# Architecture & Setup Guide (TinyKite FastAPI on ECS Fargate)

This document explains what we built, why, and how to run/deploy it. It is intended for new joiners.

## 1) High‑level architecture

- FastAPI app container built with Docker
- Image stored in AWS ECR
- AWS ECS (Fargate) runs the container in private subnets
- Public ALB (HTTP only) routes internet traffic to ECS
- NAT gateway provides outbound access for private tasks
- CloudWatch Logs collects application logs

### Diagram (wireframe)

```
+-------------------+       +--------------------+       +--------------------+
|   Developer       |       |   GitHub Repo      |       |  GitHub Actions    |
|  (git push)       +------->+  (source code)     +------->+  CI/CD pipeline    |
+-------------------+       +--------------------+       +---------+----------+
                                                                   |
                                                                   | build & push
                                                                   v
                                                         +---------+----------+
                                                         |   AWS ECR         |
                                                         |  (Docker images)  |
                                                         +---------+----------+

                       +-----------------------------------------------------+
                       |                    AWS VPC (eu-west-2)             |
                       |                                                     |
                       |  +---------------------+     +-------------------+  |
Internet <------------>|  | Public Subnet (AZ1) |     | Public Subnet (AZ2)|  |
                       |  |  - ALB (HTTP)       |     |  - ALB (HTTP)      |  |
                       |  |  - NAT GW (single)  |     |                   |  |
                       |  +----------+----------+     +----------+---------+  |
                       |             |                           |            |
                       |             | incoming HTTP            |            |
                       |             v                           v            |
                       |  +-----------------------------------------------+   |
                       |  |          ECS Service (Fargate)                |   |
                       |  |          (Private Subnets - AZ1/AZ2)           |   |
                       |  +------------------+----------------------------+   |
                       |                     |                                |
                       |                     v                                |
                       |             CloudWatch Logs                          |
                       +-----------------------------------------------------+
```

## 2) Repository layout

- `backend/app/main.py` — FastAPI app
- `backend/requirements.txt` — Python deps
- `backend/Dockerfile` — container build recipe
- `backend/.dockerignore` — excludes from build
- `backend/nginx/nginx.conf` — local reverse proxy config
- `backend/docker-compose.yml` — local dev stack (app + nginx)
- `terraform/` — IaC for ECR, VPC, ALB, ECS, IAM, CloudWatch
- `terraform/ecs-fargate-architecture.txt` — architecture notes

## 3) Local development (Docker + Nginx)

### Build/run
```
cd backend
docker compose up --build
```

### Local URL
- `http://localhost:8080/health`

Notes:
- Nginx listens on **host port 8080** and proxies to the app container on 8000.
- Port 80 is not used locally to avoid conflicts (If any service was using it).

### Stop local stack
```
cd backend
docker compose down --remove-orphans
```

## 4) Container build

The image is built from `backend/Dockerfile`:
- Base image: `python:3.11-slim`
- Install deps from `requirements.txt`
- Copy the app to `/app/app`
- Run `uvicorn app.main:app --host 0.0.0.0 --port 8000`

## 5) AWS ECR (Image registry)

Terraform provisions:
- ECR repo: `tinykite-backend`
- Image scanning on push

Push flow (immutable tags):
1) Login to ECR
2) Build Docker image
3) Tag image with git SHA
4) Push to ECR

### Commands
```
export AWS_REGION=eu-west-2
export ECR_URL=$(cd terraform && terraform output -raw ecr_repository_url)

aws ecr get-login-password --region "$AWS_REGION" | \
  docker login --username AWS --password-stdin "$ECR_URL"

GIT_SHA=$(git rev-parse HEAD)
docker build -t tinykite-backend:$GIT_SHA ./backend
docker tag tinykite-backend:$GIT_SHA "$ECR_URL:$GIT_SHA"
docker push "$ECR_URL:$GIT_SHA"
```

## 6) AWS ECS/Fargate (Runtime)

Terraform provisions:
- VPC with 2 public + 2 private subnets
- Internet Gateway
- Single NAT gateway (cheaper, not HA)
- Public Application Load Balancer (HTTP only)
- ECS Cluster + Service (Fargate)
- IAM execution role + task role
- CloudWatch Logs

Deployment defaults:
- CPU: 512 (0.5 vCPU)
- Memory: 1024 MiB
- Desired count: 1
- Health check: `/health`

### Terraform apply (full stack)
```
cd terraform
terraform init
terraform plan
terraform apply
```

### Get ALB URL
```
cd terraform
terraform output -raw alb_dns_name
```

### Test service
```
curl http://<alb_dns_name>/health
```

## 7) Accessing the service (HTTP only)

The ALB is **HTTP only**. Use **http**, not https.

Example:
```
http://tinykite-backend-alb-1957314249.eu-west-2.elb.amazonaws.com/health
```

If the browser auto-switches to HTTPS, it will fail.

### Example Terraform outputs (current)
```
alb_dns_name = "tinykite-backend-alb-1957314249.eu-west-2.elb.amazonaws.com"
ecr_repository_url = "516466084416.dkr.ecr.eu-west-2.amazonaws.com/tinykite-backend"
ecs_cluster_name = "tinykite-backend-cluster"
github_actions_role_arn = "arn:aws:iam::516466084416:role/tinykite-backend-github-actions-role"
```

## 8) Common issues

- **Port 80 in use locally**: Use 8080 with docker‑compose.
- **HTTPS doesn’t work**: We only provisioned HTTP. HTTPS requires ACM + listener update.
- **ECR auth denied**: Ensure task execution role has `AmazonECSTaskExecutionRolePolicy`.

## 9) Redeploying a new image

We use immutable image tags (git SHA). Each push registers a new task definition revision.

If you need to deploy manually, register a new task definition with the new image tag and update the service.

## 10) Next improvements (optional)

- Add HTTPS (ACM + HTTPS listener)
- Add CI/CD (GitHub Actions)
- Use immutable image tags (git SHA)
- Add autoscaling for ECS tasks

## 11) GitHub Actions (OIDC deploy)

We use GitHub OIDC to avoid long‑lived AWS keys in GitHub secrets.

Terraform outputs:
- `github_actions_role_arn` (role assumed by GitHub Actions)

GitHub setup:
1) Go to GitHub repo → Settings → Secrets and variables → Actions
2) Add secret:
   - Name: `AWS_GITHUB_ACTIONS_ROLE_ARN`
   - Value: output of `terraform output -raw github_actions_role_arn`

Workflow:
- `.github/workflows/deploy.yml`
- Trigger: push to `kiran/infra-code`
- Steps:
  1) Build image tagged with `GITHUB_SHA`
  2) Push to ECR
  3) Register new ECS task definition revision
  4) Update ECS service to that revision

### Troubleshooting GitHub Actions

- **Workflow not triggering**:
  - Confirm the push is to branch `kiran/infra-code`.
  - Check workflow path filters include your changes.

- **OIDC role assume failed**:
  - Verify secret `AWS_GITHUB_ACTIONS_ROLE_ARN` is set.
  - Confirm Terraform output `github_actions_role_arn` matches the secret.
  - Ensure repo and branch match the OIDC `sub` condition.

- **ECR push denied**:
  - Confirm the GitHub role has ECR permissions.
  - Check the ECR repo name in workflow (`ECR_REPO`).

- **ECS update failed**:
  - Ensure permissions include `ecs:UpdateService` and `iam:PassRole`.
  - Verify `ECS_CLUSTER` and `ECS_SERVICE` values match outputs.
