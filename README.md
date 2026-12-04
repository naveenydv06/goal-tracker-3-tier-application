# Goal Tracker – 3-Tier Application on AWS

A containerized three-tier application deployed on **AWS using Terraform, Docker, and GitHub Actions**.

This project demonstrates Infrastructure as Code, CI/CD automation, AWS networking, containerization, and cloud infrastructure management.

## Architecture

**Application Stack**

- **Frontend:** Node.js
- **Backend:** Go
- **Database:** PostgreSQL (Amazon RDS)

**AWS Architecture**

```mermaid
flowchart TB
    U([Internet Users])
    ALB[Public Application Load Balancer]
    F[Frontend EC2 Auto Scaling Group]
    IALB[Internal Application Load Balancer]
    B[Backend EC2 Auto Scaling Group]
    DB[(Amazon RDS - PostgreSQL)]

    U --> ALB --> F --> IALB --> B --> DB

    ECR[Amazon ECR Public]
    SM[AWS Secrets Manager]
    SSM[AWS Systems Manager]
    CW[Amazon CloudWatch]

    ECR -.-> F
    ECR -.-> B
    SM -.-> B
    SSM -.-> F
    SSM -.-> B
    CW -.-> F
    CW -.-> B
```

## AWS Infrastructure Screenshots

Screenshots of the AWS resources provisioned using Terraform.

All images are stored in the [`docs/`](docs/) directory.

### 1. VPC and Networking
![VPC and Networking](docs/01-vpc-and-subnets.png)

### 2. EC2 Instances
![EC2 Instances](docs/02-ec2-instances.png)

### 3. Auto Scaling Groups
![Auto Scaling Groups](docs/03-auto-scaling-groups.png)

### 4. Application Load Balancers
![Application Load Balancers](docs/04-application-load-balancers.png)

### 5. Amazon RDS
![Amazon RDS](docs/05-rds-database.png)

### 6. Amazon ECR Public
![Amazon ECR Public](docs/06-ecr-public.png)

### 7. IAM Roles and Policies
![IAM Roles and Policies](docs/07-iam-roles-and-policies.png)

### 8. AWS Secrets Manager
![AWS Secrets Manager](docs/08-secrets-manager.png)

### 9. Amazon CloudWatch
![Amazon CloudWatch](docs/09-cloudwatch-monitoring.png)

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS |
| IaC | Terraform |
| Frontend | Node.js |
| Backend | Go |
| Database | PostgreSQL, Amazon RDS |
| Containers | Docker, Docker Compose |
| CI/CD | GitHub Actions |
| Registry | Amazon ECR Public |
| Authentication | AWS IAM OIDC |
| Security | Trivy, IAM, Security Groups |
| Secrets | AWS Secrets Manager |
| Monitoring | Amazon CloudWatch |
| Administration | AWS Systems Manager |
| Remote State | Amazon S3 |

## Terraform Infrastructure

Infrastructure is organized into reusable Terraform modules.

| Module | Responsibility |
|---|---|
| `vpc` | VPC, subnets, routing, NAT and Internet Gateway |
| `alb` | Public and internal load balancers |
| `frontend-asg` | Frontend EC2 Auto Scaling |
| `backend-asg` | Backend EC2 Auto Scaling |
| `rds` | PostgreSQL database |
| `iam` | IAM roles and policies |
| `public_ecr` | ECR Public repository |
| `secrets` | Secrets Manager |
| `security-groups` | Network access controls |
| `bastion` | Administrative infrastructure |

Terraform state is stored in Amazon S3 with native state locking using `use_lockfile`.

## CI/CD – GitHub Actions

Two automated workflows support the project:

**Infrastructure Pipeline**
1. Checkout repository.
2. Authenticate to AWS using OIDC.
3. Initialize and validate Terraform.
4. Generate infrastructure plan.
5. Apply infrastructure changes.

**Application Pipeline**
1. Build frontend and backend Docker images.
2. Scan application dependencies using Trivy.
3. Authenticate with Amazon ECR Public.
4. Tag and push container images.
5. Publish versioned images for deployment.

## Security

- GitHub Actions OIDC authentication instead of long-lived AWS access keys.
- IAM roles and least-privilege permissions.
- AWS Secrets Manager for database credentials.
- Security Groups for network isolation.
- Trivy vulnerability scanning.
- S3 remote Terraform state and locking.
- AWS Systems Manager for instance administration.

## Running Locally

**Prerequisites:** Git, Docker Desktop, and Docker Compose.

```powershell
git clone https://github.com/naveenydv06/goal-tracker-3-tier-application.git

cd goal-tracker-3-tier-application

docker compose -f docker-local-deployment/docker-compose.yml build

docker compose -f docker-local-deployment/docker-compose.yml up -d

docker ps
```

Stop the application:

```powershell
docker compose -f docker-local-deployment/docker-compose.yml down
```

## Repository Structure

```text
├── frontend/
├── backend/
├── docker-local-deployment/
├── terraform-infra/
│   ├── enviroments/
│   └── modules/
├── .github/
│   └── workflows/
├── docs/
│   └── AWS infrastructure screenshots
└── README.md
```

## Key Learning Outcomes

- AWS three-tier architecture design.
- Modular Terraform and remote state management.
- AWS networking, load balancing, and Auto Scaling.
- Docker image creation and registry management.
- GitHub Actions CI/CD and OIDC authentication.
- Security scanning and IAM permissions.
- AWS infrastructure troubleshooting.

## Documentation

- [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- [AWS Documentation](https://docs.aws.amazon.com/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Docker Documentation](https://docs.docker.com/)

## Author

**Naveen Yadav**

DevOps Engineer | AWS | Linux | CI/CD | Docker | Terraform

- GitHub: [@naveenydv06](https://github.com/naveenydv06)
- Project: [Goal Tracker – 3-Tier Application](https://github.com/naveenydv06/goal-tracker-3-tier-application)

---

*Built to demonstrate practical AWS infrastructure automation and DevOps engineering skills.*