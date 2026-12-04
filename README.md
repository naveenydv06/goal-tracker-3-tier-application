# Goal Tracker – 3-Tier Application on AWS

A containerized three-tier web application deployed on **Amazon Web Services (AWS)** using **Terraform, Docker, and GitHub Actions**.

The project demonstrates modular Infrastructure as Code (IaC), automated application delivery, AWS networking, container image management, security scanning, and cloud infrastructure operations.

---

## Project Overview

The Goal Tracker application uses a three-tier architecture:

- **Frontend:** Node.js application running in Docker containers.
- **Backend:** Go application running in Docker containers.
- **Database:** PostgreSQL hosted on Amazon RDS.

The infrastructure is provisioned using Terraform, while GitHub Actions automates infrastructure deployment and application image delivery.

### Key Highlights

- Three-tier AWS architecture across multiple Availability Zones.
- Modular Terraform infrastructure.
- Public and internal Application Load Balancers.
- Separate frontend and backend EC2 Auto Scaling Groups.
- Managed PostgreSQL database using Amazon RDS.
- Docker-based application deployment.
- Amazon ECR Public for container image storage.
- GitHub Actions CI/CD automation.
- AWS authentication through GitHub Actions OIDC.
- Trivy security scanning.
- AWS Secrets Manager for database credentials.
- AWS Systems Manager for instance administration.
- Amazon S3 remote Terraform state with state locking.

---

## Architecture

The application follows a layered architecture that separates public traffic, application services, and database resources.

```mermaid
flowchart TB
    User([Users / Internet])

    subgraph AWS["AWS Cloud"]
        subgraph VPC["Amazon VPC"]
            subgraph Public["Public Subnets"]
                PublicALB["Public Application Load Balancer"]
            end

            subgraph Frontend["Frontend Subnets"]
                FrontendASG["Frontend Auto Scaling Group"]
                FrontendEC2["Node.js Containers"]
            end

            subgraph Backend["Backend Subnets"]
                InternalALB["Internal Application Load Balancer"]
                BackendASG["Backend Auto Scaling Group"]
                BackendEC2["Go Containers"]
            end

            subgraph Database["Private Database Subnets"]
                RDS[("Amazon RDS - PostgreSQL")]
            end
        end

        ECR["Amazon ECR Public"]
        Secrets["AWS Secrets Manager"]
        SSM["AWS Systems Manager"]
        CW["Amazon CloudWatch"]
    end

    User --> PublicALB
    PublicALB --> FrontendASG
    FrontendASG --> FrontendEC2
    FrontendEC2 --> InternalALB
    InternalALB --> BackendASG
    BackendASG --> BackendEC2
    BackendEC2 --> RDS

    ECR -. "Container images" .-> FrontendEC2
    ECR -. "Container images" .-> BackendEC2
    Secrets -. "Database credentials" .-> BackendEC2
    SSM -. "Instance management" .-> FrontendEC2
    SSM -. "Instance management" .-> BackendEC2
    CW -. "Monitoring and logs" .-> FrontendEC2
    CW -. "Monitoring and logs" .-> BackendEC2
    CW -. "Monitoring" .-> RDS
```

### Request Flow

1. Users access the application through the public Application Load Balancer.
2. The public load balancer forwards requests to the frontend tier.
3. The frontend communicates with the backend through the internal Application Load Balancer.
4. The backend processes application requests and communicates with PostgreSQL on Amazon RDS.
5. Application containers retrieve their images from Amazon ECR Public.
6. AWS services support secrets management, instance administration, and monitoring.

### Infrastructure Design

The VPC is divided into separate subnet tiers across two Availability Zones.

| Layer | AWS resources |
|---|---|
| Network | VPC, public and private subnets, route tables, Internet Gateway, NAT Gateway |
| Frontend | Frontend EC2 Auto Scaling Group |
| Backend | Backend EC2 Auto Scaling Group |
| Load balancing | Public and internal Application Load Balancers |
| Database | Amazon RDS for PostgreSQL |
| Container registry | Amazon ECR Public |
| Security | IAM, Security Groups, Secrets Manager |
| Operations | Systems Manager, CloudWatch |
| IaC state | Amazon S3 remote backend |

---

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud platform | AWS |
| Frontend | Node.js |
| Backend | Go |
| Database | PostgreSQL |
| Containerization | Docker, Docker Compose |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions |
| Container registry | Amazon ECR Public |
| Authentication | AWS IAM OIDC |
| Security scanning | Trivy |
| Compute | Amazon EC2, Auto Scaling Groups |
| Load balancing | Application Load Balancer |
| Database hosting | Amazon RDS |
| Secrets management | AWS Secrets Manager |
| Instance management | AWS Systems Manager |
| Monitoring | Amazon CloudWatch |
| Remote state | Amazon S3 |

---

## Repository Structure

The project is organized into application, deployment, and infrastructure components.

```text
goal-tracker-3-tier-application/
│
├── frontend/                  # Node.js frontend application
│
├── backend/                   # Go backend application
│
├── docker-local-deployment/   # Local Docker Compose deployment
│   └── docker-compose.yml
│
├── terraform-infra/
│   ├── enviroments/
│   │   └── dev/               # Development environment
│   │
│   └── modules/
│       ├── alb/
│       ├── backend-asg/
│       ├── bastion/
│       ├── frontend-asg/
│       ├── iam/
│       ├── public_ecr/
│       ├── rds/
│       ├── secrets/
│       ├── security-groups/
│       └── vpc/
│
└── .github/
    └── workflows/             # GitHub Actions workflows
```

*The tree highlights the main project components. Individual configuration files may vary as the project evolves.*

---

## Infrastructure as Code – Terraform

Terraform provisions and manages the AWS infrastructure through reusable modules.

### Terraform Modules

| Module | Responsibility |
|---|---|
| `vpc` | VPC, subnet, routing, Internet Gateway and NAT Gateway resources |
| `alb` | Public and internal Application Load Balancers and target groups |
| `frontend-asg` | Frontend launch template and Auto Scaling Group |
| `backend-asg` | Backend launch template and Auto Scaling Group |
| `rds` | PostgreSQL database infrastructure |
| `iam` | IAM roles, policies and instance profiles |
| `secrets` | Secrets Manager integration |
| `security-groups` | Network traffic access controls |
| `public_ecr` | Amazon ECR Public repository |
| `bastion` | Administrative access infrastructure |

### Remote State Management

Terraform state is stored remotely in Amazon S3.

The backend is configured to use S3 state locking through Terraform's `use_lockfile` option.

Example configuration:

```hcl
terraform {
  backend "s3" {
    bucket       = "YOUR_TERRAFORM_STATE_BUCKET"
    key          = "goal-tracker/dev/terraform.tfstate"
    region       = "YOUR_AWS_REGION"
    encrypt      = true
    use_lockfile = true
  }
}
```

The S3 bucket must be created and secured before initializing this backend. Bucket versioning is recommended for state recovery.

### Common Terraform Commands

Run these commands from the repository root in PowerShell:

```powershell
# Format Terraform configuration
terraform -chdir=terraform-infra/enviroments/dev fmt -recursive

# Initialize Terraform
terraform -chdir=terraform-infra/enviroments/dev init

# Validate configuration
terraform -chdir=terraform-infra/enviroments/dev validate

# Review planned infrastructure changes
terraform -chdir=terraform-infra/enviroments/dev plan
```

Infrastructure changes should be reviewed before being applied through the deployment workflow.

---

## CI/CD – GitHub Actions

GitHub Actions automates infrastructure management and application image delivery.

### 1. Infrastructure Deployment Pipeline

The infrastructure workflow follows this general process:

```mermaid
flowchart TD
    A["Code pushed to GitHub"] --> B["GitHub Actions"]
    B --> C["Configure AWS credentials using OIDC"]
    C --> D["Install Terraform"]
    D --> E["Terraform Init"]
    E --> F["Terraform Format and Validate"]
    F --> G["Terraform Plan"]
    G --> H{"Plan reviewed and approved?"}
    H -->|Yes| I["Terraform Apply"]
    H -->|No| J["Stop deployment"]
    I --> K["AWS infrastructure updated"]
```

The workflow includes:

- Repository checkout.
- AWS authentication using OpenID Connect.
- Terraform installation and initialization.
- Formatting and configuration validation.
- Infrastructure planning.
- Controlled infrastructure deployment.

### 2. Application CI/CD Pipeline

The application workflow automates container build, security scanning, and image publishing.

```mermaid
flowchart TD
    A["Application code pushed"] --> B["GitHub Actions"]
    B --> C["Checkout repository"]
    C --> D["Build frontend image"]
    C --> E["Build backend image"]
    D --> F["Security scanning"]
    E --> F
    F --> G["Authenticate with ECR Public"]
    G --> H["Tag application images"]
    H --> I["Push images to ECR Public"]
    I --> J["Images available for deployment"]
```

### Container Image Tagging

The project uses separate frontend and backend image tags.

Example naming convention:

| Component | Example tag |
|---|---|
| Frontend | `frontend-v1` |
| Backend | `backend-v1` |
| Frontend commit build | `frontend-<commit-sha>` |
| Backend commit build | `backend-<commit-sha>` |

Commit-specific tags help identify the exact application version associated with a deployment.

### Deployment Flow

1. Application changes are pushed to GitHub.
2. GitHub Actions builds the frontend and backend images.
3. Trivy scans the application files for vulnerabilities.
4. The workflow authenticates with Amazon ECR Public.
5. Versioned images are pushed to the container registry.
6. The EC2 deployment configuration retrieves the required images and starts the application containers.

---

## Security Implementation

Security is considered across infrastructure provisioning, CI/CD, and application deployment.

| Security area | Implementation |
|---|---|
| CI/CD authentication | GitHub Actions OIDC with AWS IAM |
| AWS permissions | IAM roles and policies |
| Database credentials | AWS Secrets Manager |
| Network isolation | Separate application and database subnet tiers |
| Database access | Restricted through security group rules |
| Instance administration | AWS Systems Manager |
| Container security | Trivy vulnerability scanning |
| Infrastructure state | S3 remote state and locking |
| Container delivery | Amazon ECR Public |

### GitHub Actions OIDC

The deployment workflow uses OpenID Connect to authenticate with AWS.

This avoids relying on long-lived AWS access keys stored as GitHub repository secrets.

The workflow requires appropriate GitHub Actions permissions, including:

```yaml
permissions:
  id-token: write
  contents: read
```

The AWS IAM trust policy should restrict which GitHub repository and branch or environment can assume the deployment role.

### Trivy Security Scanning

Trivy is integrated into the application workflow to identify vulnerabilities in application dependencies and files.

The pipeline can be configured to fail when findings meet the selected severity threshold.

Security scanning should be treated as an ongoing process: findings need to be reviewed, fixed where appropriate, and retested.

---

## Running the Application Locally

Docker Compose is used for local containerized deployment.

### Prerequisites

- Docker Desktop
- Docker Compose
- Git

### Clone the Repository

```bash
git clone https://github.com/naveenydv06/goal-tracker-3-tier-application.git

cd goal-tracker-3-tier-application
```

### Build the Application Containers

```bash
docker compose -f docker-local-deployment/docker-compose.yml build
```

### Start the Application

```bash
docker compose -f docker-local-deployment/docker-compose.yml up -d
```

### Check Running Containers

```bash
docker ps
```

### View Container Logs

```bash
docker compose -f docker-local-deployment/docker-compose.yml logs -f
```

### Stop the Application

```bash
docker compose -f docker-local-deployment/docker-compose.yml down
```

Refer to the Docker Compose configuration for the application's local ports, environment variables, and service dependencies.

---

## Deployment Prerequisites

Before deploying the infrastructure, ensure the following are available:

- An AWS account with the required permissions.
- Terraform installed locally or through GitHub Actions.
- AWS CLI configured for authorized local operations.
- A GitHub repository containing the application and Terraform configuration.
- An AWS IAM OIDC identity provider and appropriately scoped deployment role.
- A pre-created S3 bucket for Terraform remote state.
- An Amazon ECR Public repository.
- GitHub Actions workflows configured with the required non-sensitive variables and permissions.

**Important:** Do not commit AWS credentials, account-specific IAM ARNs, Terraform state files, database passwords, private keys, or other secrets to the repository.

Use GitHub secrets, protected environment variables, AWS IAM, and AWS Secrets Manager where appropriate.

---

## Engineering Challenges and Lessons Learned

Building and deploying the project involved resolving practical infrastructure and CI/CD challenges.

| Challenge | Engineering lesson |
|---|---|
| Terraform module path and version issues | Keep module references and tool versions consistent across local and CI environments. |
| Remote state access failures | Configure S3 bucket-level, object-level, and lockfile permissions correctly. |
| Duplicate infrastructure resources | Reconcile Terraform state with existing AWS resources before applying changes. |
| IAM permission errors | Understand the read, create, update, tagging, and delete permissions required by Terraform. |
| ECR Private vs. ECR Public authentication | Use the correct registry endpoint and authentication flow. |
| Registry alias configuration | Validate CI/CD variables before constructing image names. |
| Go toolchain mismatch | Keep the Docker builder version compatible with the application's Go requirements. |
| EC2 bootstrap and Docker installation | Verify instance initialization, container startup, and deployment logs. |
| ALB target health failures | Check application availability, health endpoints, target ports, and security group rules. |
| Terraform destroy dependencies | Understand resource dependencies and cleanup requirements before infrastructure teardown. |

These challenges provided practical experience with troubleshooting distributed infrastructure, CI/CD permissions, container deployment, and Terraform state management.

---

## Future Improvements

Potential enhancements for future iterations include:

- Implement automated application deployment with health-based verification.
- Introduce a rollback strategy for unsuccessful releases.
- Add Terraform plan approval using protected GitHub Environments.
- Add CloudWatch alarms for ALB, EC2, Auto Scaling, and RDS.
- Publish Trivy scan results in GitHub Security.
- Add automated backend unit and integration tests.
- Add frontend automated tests.
- Introduce infrastructure and container image policy checks.
- Improve deployment observability and centralized logging.
- Evaluate a managed container orchestration platform as a future architecture enhancement.

These are planned improvements, not claims about features already implemented.

---

## Key Learning Outcomes

Through this project, I gained practical experience in:

- Designing and deploying multi-tier AWS infrastructure.
- Building reusable Terraform modules.
- Managing Terraform state with Amazon S3 and state locking.
- Configuring AWS IAM permissions and GitHub OIDC authentication.
- Building and publishing Docker images.
- Automating application delivery with GitHub Actions.
- Integrating vulnerability scanning into CI/CD.
- Configuring Application Load Balancers and Auto Scaling Groups.
- Deploying applications on EC2.
- Managing PostgreSQL infrastructure with Amazon RDS.
- Using AWS Secrets Manager and Systems Manager.
- Troubleshooting infrastructure, deployment, and application health issues.

---

## Official Documentation

The following documentation was used as a reference during implementation:

| Technology | Documentation |
|---|---|
| Terraform S3 Backend | [HashiCorp – S3 Backend](https://developer.hashicorp.com/terraform/language/backend/s3) |
| Terraform Modules | [HashiCorp – Modules](https://developer.hashicorp.com/terraform/language/modules) |
| GitHub Actions OIDC | [GitHub – Configuring OIDC in AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws) |
| Amazon ECR Public | [AWS – Amazon ECR Public](https://docs.aws.amazon.com/AmazonECR/latest/public/what-is-ecr.html) |
| EC2 Auto Scaling | [AWS – EC2 Auto Scaling](https://docs.aws.amazon.com/autoscaling/ec2/userguide/what-is-amazon-ec2-auto-scaling.html) |
| ALB Health Checks | [AWS – Target Group Health Checks](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/target-group-health-checks.html) |
| Trivy GitHub Action | [Aqua Security – Trivy Action](https://github.com/aquasecurity/trivy-action) |
| Docker Compose | [Docker – Compose Documentation](https://docs.docker.com/compose/) |

---

## Author

**Naveen Yadav**

DevOps Engineer | AWS | Linux | CI/CD | Docker | Terraform

GitHub: [naveenydv06](https://github.com/naveenydv06)

Project Repository: [goal-tracker-3-tier-application](https://github.com/naveenydv06/goal-tracker-3-tier-application)

---

*This project is a hands-on demonstration of AWS infrastructure automation, containerization, CI/CD engineering, and DevOps practices.*
