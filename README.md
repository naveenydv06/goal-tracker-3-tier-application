# Goal Tracker 3-Tier Application

## AWS Deployment, Terraform Infrastructure & CI/CD Engineering Report

**Project:** Goal Tracker -- 3-Tier Web Application\
**Repository:** `naveenydv06/goal-tracker-3-tier-application`\
**Cloud Provider:** Amazon Web Services (AWS)\
**Infrastructure as Code:** Terraform\
**CI/CD:** GitHub Actions\
**Containerization:** Docker\
**Backend:** Go\
**Frontend:** Node.js\
**Database:** PostgreSQL\
**AWS Region:** `us-east-1`

------------------------------------------------------------------------

# 1. Executive Summary

The Goal Tracker project demonstrates the deployment of a containerized,
three-tier web application on AWS using Terraform and GitHub Actions.

The objective was to build an automated deployment pipeline that
provisions the infrastructure, builds and scans application containers,
publishes Docker images, and deploys the application using AWS
resources.

The project involved several practical engineering challenges:

-   Designing and provisioning a multi-tier AWS network.
-   Organizing infrastructure into reusable Terraform modules.
-   Managing Terraform remote state through Amazon S3.
-   Configuring GitHub Actions authentication using AWS IAM OIDC.
-   Resolving IAM permission and policy errors.
-   Building Go and Node.js Docker images.
-   Publishing images to Amazon ECR Public.
-   Configuring Application Load Balancers and Auto Scaling Groups.
-   Troubleshooting EC2 bootstrap, Docker installation, and application
    health checks.
-   Handling existing infrastructure, Terraform imports, duplicate
    resources, and cleanup.

The project provided hands-on experience with real infrastructure
deployment problems rather than only a theoretical DevOps
implementation.

# 2. Application Architecture

## 2.1 Application layers

The application consists of three primary layers.

### Frontend layer

-   Node.js application.
-   Runs inside a Docker container.
-   Exposed on port `3000`.
-   Deployed through an EC2 Auto Scaling Group.
-   Receives external requests through the public Application Load
    Balancer.

### Backend layer

-   Go application.
-   Runs inside a Docker container.
-   Exposed on port `8080`.
-   Deployed through a separate EC2 Auto Scaling Group.
-   Receives application requests through an internal Application Load
    Balancer.

### Database layer

-   Amazon RDS PostgreSQL.
-   Database name: `goalsdb`.
-   Located in private database subnets.
-   Database credentials managed through AWS Secrets Manager.

## 2.2 AWS infrastructure

  -----------------------------------------------------------------------
  AWS service                         Purpose
  ----------------------------------- -----------------------------------
  Amazon VPC                          Isolated network environment

  Public subnets                      Public-facing infrastructure and
                                      load balancers

  Frontend subnets                    Frontend EC2 instances

  Backend subnets                     Backend EC2 instances

  Database subnets                    Private database infrastructure

  Internet Gateway                    Internet connectivity for public
                                      subnets

  NAT Gateway                         Outbound internet connectivity for
                                      private resources

  Application Load Balancer           External and internal traffic
                                      distribution

  EC2 Auto Scaling Groups             Application instance management

  Amazon RDS                          PostgreSQL database

  AWS Secrets Manager                 Database credentials

  Amazon ECR Public                   Docker image repository

  AWS IAM                             Access control and service
                                      permissions

  AWS Systems Manager                 Instance management without SSH

  Amazon CloudWatch                   Monitoring and logs

  Amazon S3                           Terraform remote state storage
  -----------------------------------------------------------------------

## 2.3 Network design

The VPC uses the CIDR range:

`10.0.0.0/16`

The subnet design is divided by application tier and availability zone.

  Tier       Subnet CIDR
  ---------- ----------------
  Public     `10.0.1.0/24`
  Public     `10.0.2.0/24`
  Frontend   `10.0.11.0/24`
  Frontend   `10.0.12.0/24`
  Backend    `10.0.21.0/24`
  Backend    `10.0.22.0/24`
  Database   `10.0.31.0/24`
  Database   `10.0.32.0/24`

Two Availability Zones were configured: `us-east-1a` and `us-east-1b`.

The intended traffic flow:

Internet → Public ALB → Frontend EC2 → Internal ALB → Backend EC2 → RDS
PostgreSQL.

The frontend and backend are independently deployed, allowing separate
scaling and management.

## 2.4 Terraform module structure

The infrastructure was divided into reusable modules.

  Module              Responsibility
  ------------------- ------------------------------------------------
  `vpc`               VPC, subnets, routes, NAT and Internet Gateway
  `alb`               Public and internal load balancers
  `frontend-asg`      Frontend launch template and Auto Scaling
  `backend-asg`       Backend launch template and Auto Scaling
  `bastion`           Administrative access infrastructure
  `iam`               IAM roles, policies and instance profiles
  `rds`               PostgreSQL database resources
  `secrets`           Secrets Manager integration
  `security-groups`   Network access rules
  `public_ecr`        ECR Public repository

Terraform root configuration:

`terraform-infra/enviroments/dev`

Note: `enviroments` is the actual directory spelling used in this
project.

# 3. CI/CD Pipeline

The GitHub Actions pipeline was designed to automate infrastructure and
application deployment.

## 3.1 Infrastructure pipeline

The Terraform workflow includes:

1.  Checkout repository.
2.  Configure AWS credentials through GitHub OIDC.
3.  Install the required Terraform version.
4.  Initialize Terraform.
5.  Format-check Terraform files.
6.  Validate Terraform configuration.
7.  Generate a Terraform plan.
8.  Apply infrastructure changes through the intended deployment
    process.

The infrastructure uses a remote S3 backend.

## 3.2 Application pipeline

The application workflow includes:

1.  Checkout application repository.
2.  Build frontend and backend Docker images.
3.  Run security scanning using Trivy.
4.  Authenticate with Amazon ECR Public.
5.  Tag Docker images.
6.  Push images to ECR Public.

The repository URI:

`public.ecr.aws/u6r2h0x3/goal-tracker-3-tier-application`

The application image naming convention includes frontend and backend
tags, including versioned and commit-specific tags.

Example:

-   `frontend-v1`
-   `backend-v1`
-   `frontend-<commit-sha>`
-   `backend-<commit-sha>`

The EC2 launch configuration is intended to retrieve the public images
and run the containers.

# 4. Issues Faced and How They Were Addressed

## Issue 1: Terraform module paths were not resolved in GitHub Actions

**Error encountered:**

Terraform reported that module directories were unreadable, including
the `modules` directory and the `public_ecr` module source.

**Root cause:**

The module paths and repository structure were not being resolved
correctly by the CI runner.

**Resolution:**

-   Inspected the repository directory structure.
-   Verified that the Terraform module directories were tracked in Git.
-   Checked the module source paths in the root Terraform configuration.
-   Corrected the module references and ensured the module directories
    were committed.

**Learning:** Terraform module source paths must be valid relative to
the calling module, and all required module files must be present in the
CI checkout.

## Issue 2: Terraform version mismatch

**Error encountered:**

The configuration required Terraform `>= 1.13`, while the GitHub Actions
runner was using Terraform `1.9.8`.

**Root cause:**

The Terraform version installed by the workflow did not satisfy the
configuration's version constraint.

**Resolution:**

Updated the GitHub Actions Terraform setup to use a compatible version.

**Learning:** Terraform versions should be explicitly pinned in CI/CD so
that local and remote execution use compatible tooling.

## Issue 3: Terraform formatting failed

**Error encountered:**

`terraform fmt -check -recursive` returned exit code 3 and identified
formatting issues in `variables.tf`.

**Root cause:**

The Terraform source files did not conform to Terraform's standard
formatting.

**Resolution:**

-   Ran `terraform fmt -recursive`.
-   Reviewed the modified files.
-   Committed the formatted configuration.
-   Re-ran the workflow.

**Learning:** Formatting should be part of the CI pipeline to catch
configuration inconsistencies before planning or applying
infrastructure.

## Issue 4: Invalid Terraform backend syntax

**Error encountered:**

Terraform reported:

`Error: Invalid block definition`

The error occurred in `providers.tf` around the S3 backend
configuration.

**Root cause:**

The backend description was written as plain text instead of a Terraform
comment.

**Resolution:**

Corrected the syntax by using a comment before the backend block.

The intended configuration:

``` hcl
terraform {
  backend "s3" {
    bucket       = "goal-tracker-terraform-state-410247952638-us-east-1"
    key          = "goal-tracker/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

**Learning:** Terraform configuration is strict about HCL syntax.
Comments must use `#` or `//`, not arbitrary plain text.

## Issue 5: Terraform state was inconsistent between local and GitHub Actions

**Problem encountered:**

Infrastructure already existed in AWS, but GitHub Actions attempted to
create resources that were already present.

Errors occurred involving:

-   Existing Application Load Balancers.
-   Target groups.
-   IAM roles.
-   ECR Public repository.
-   RDS subnet and parameter groups.
-   Secrets Manager secrets.

A separate VPC was also created by the CI run.

**Root cause:**

Terraform state was not consistently shared between local execution and
GitHub Actions.

Terraform uses its state file to understand which real-world resources
it manages. If two execution environments use different state files,
they can both attempt to manage or create similar infrastructure.

**Resolution and recovery:**

-   Investigated existing AWS resources.
-   Inspected the existing VPC, subnets, security groups and load
    balancers.
-   Identified stale resource IDs in an older state backup.
-   Avoided blindly restoring the stale state.
-   Imported existing resources into the appropriate Terraform state
    where needed.
-   Compared Terraform state with the actual AWS infrastructure.

The project subsequently adopted an S3 remote backend with state
locking.

**Learning:** A shared remote state backend is essential when multiple
environments, developers or CI runners manage the same infrastructure.

## Issue 6: Duplicate VPCs and orphaned resources

**Problem encountered:**

Multiple project VPCs were found in AWS:

-   `vpc-04f5ebca5b4c752f0`
-   `vpc-00eac723a793dcc0f`
-   `vpc-0003451d2b18a57de`

The default VPC was:

`vpc-0f3fa1d33a430a1dd`

**Root cause:**

Different Terraform state contexts attempted to manage the same
infrastructure independently.

This caused additional resources to be created while existing resources
were already present.

**Resolution:**

-   Inventoried the VPCs and associated resources.
-   Distinguished project-created VPCs from the default VPC.
-   Reconciled Terraform-managed resources.
-   Used Terraform imports and state inspection rather than immediately
    deleting resources through the console.
-   Preserved the default VPC.

**Learning:** Infrastructure reconciliation requires both AWS resource
inventory and Terraform state inspection. Resource names alone are not
sufficient to establish ownership.

## Issue 7: S3 backend access denied

**Error encountered:**

Terraform initialization failed with an S3 `403 AccessDenied` error when
accessing the remote state object.

The affected backend:

-   Bucket: `goal-tracker-terraform-state-410247952638-us-east-1`
-   Key: `goal-tracker/dev/terraform.tfstate`

**Root cause:**

The GitHub Actions IAM role did not have all the required S3 permissions
to access the state and lock files.

**Resolution:**

The IAM policy was updated to include the appropriate permissions,
including:

-   `s3:ListBucket`
-   `s3:GetBucketLocation`
-   `s3:GetObject`
-   `s3:PutObject`
-   `s3:DeleteObject` where required for state/lock management.

Access to the state object and lockfile was considered separately from
bucket-level access.

**Learning:** S3 remote state requires both bucket-level and
object-level permissions. State locking must also be authorized.

## Issue 8: IAM policy JSON syntax errors

**Error encountered:**

The IAM policy contained an invalid nested structure. A second `Version`
and `Statement` block had been inserted inside the existing `Statement`
array.

Another policy update also failed because of a missing comma.

**Root cause:**

The IAM policy document did not follow the required JSON structure.

**Resolution:**

-   Flattened the policy into one top-level `Version`.
-   Kept all permission statements inside one top-level `Statement`
    array.
-   Corrected missing commas.
-   Used JSON validation before updating the IAM policy.

Validation command:

``` powershell
python -m json.tool .\updated-iam-policy.json
```

**Learning:** IAM policy syntax and IAM authorization are separate
concerns. A policy can be valid JSON but still lack the permissions
needed by Terraform.

## Issue 9: Terraform refresh failed on Secrets Manager permissions

**Error encountered:**

Terraform failed while reading a Secrets Manager resource policy:

`secretsmanager:GetResourcePolicy AccessDenied`

**Root cause:**

The live GitHub Actions IAM inline policy did not contain every
permission required by the Terraform provider to refresh existing
resources.

**Resolution approach:**

The missing `secretsmanager:GetResourcePolicy` permission was
identified, along with other missing permissions in the live policy.

The policy needed to be updated and verified before rerunning Terraform.

**Learning:** Terraform requires read permissions during refresh and
planning, not just create/update/delete permissions during apply.

## Issue 10: Missing IAM permissions for Terraform resource creation

**Errors encountered:**

Several operations failed due to missing permissions, including:

-   `ec2:AllocateAddress`
-   `iam:TagPolicy`
-   `iam:TagInstanceProfile`
-   `ecr-public:CreateRepository`
-   `secretsmanager:GetResourcePolicy`

**Root cause:**

The GitHub Actions role had incomplete permissions for the resources
managed by the Terraform modules.

**Resolution:**

Reviewed the failed API operations and updated the role's permissions to
match the required infrastructure operations.

**Learning:** Least-privilege IAM policies should be built around actual
resource operations. Terraform often needs read, create, update, tagging
and deletion permissions.

## Issue 11: Docker push failed with HTTP 403

**Error encountered:**

Docker push to the private ECR registry returned `403 Forbidden`.

The attempted registry was:

`410247952638.dkr.ecr.us-east-1.amazonaws.com/goal-tracker-3-tier-application`

**Root cause:**

The repository was actually hosted in Amazon ECR Public, not private
ECR.

**Resolution:**

Identified the correct public repository:

`public.ecr.aws/u6r2h0x3/goal-tracker-3-tier-application`

Changed the workflow to use ECR Public authentication.

Example:

``` yaml
- name: Login to Amazon ECR Public
  uses: aws-actions/amazon-ecr-login@v2
  with:
    registry-type: public
```

**Learning:** Amazon ECR Private and ECR Public use different registry
endpoints and authentication flows.

## Issue 12: ECR Public authentication failed

**Error encountered:**

The GitHub Actions role could not authenticate with ECR Public because
it lacked:

`ecr-public:GetAuthorizationToken`

**Root cause:**

The IAM role had been configured without all the permissions needed for
public registry authentication.

**Resolution:**

Identified the required authentication permissions:

-   `ecr-public:GetAuthorizationToken`
-   `sts:GetServiceBearerToken`

The image-publishing role also needed the relevant image upload
permissions.

**Learning:** Container registry authentication is a separate step from
image upload authorization.

## Issue 13: ECR Public registry alias was missing

**Error encountered:**

The generated Docker image path contained an empty registry alias:

`public.ecr.aws//goal-tracker-3-tier-application`

**Root cause:**

The workflow depended on an unset or unavailable registry alias
variable.

**Resolution:**

Used the known public registry alias:

`u6r2h0x3`

The image paths were corrected to use:

`$REGISTRY/u6r2h0x3/$ECR_REPOSITORY`

**Learning:** CI/CD variables should be explicitly validated, and
critical registry identifiers should not silently resolve to empty
strings.

## Issue 14: Go dependencies and security scanning

**Problem encountered:**

The Go backend dependencies needed security-related updates, and Trivy
was included in the GitHub Actions workflow.

The project upgraded dependencies including:

-   `golang.org/x/crypto`
-   `golang.org/x/net`
-   `golang.org/x/text`

Commands used:

``` powershell
go get golang.org/x/crypto@v0.55.0
go get golang.org/x/net@v0.62.0
go get golang.org/x/text@v0.41.0

go mod tidy
go test ./...
```

Later dependency versions reported in the project included:

-   `golang.org/x/crypto v0.58.0`
-   `golang.org/x/net v0.62.0`
-   `golang.org/x/text v0.43.0`

**Resolution:**

-   Updated Go dependencies.
-   Cleaned dependency metadata with `go mod tidy`.
-   Executed Go tests.
-   Used Trivy filesystem scanning to detect HIGH and CRITICAL
    vulnerabilities.

**Learning:** Dependency security should be integrated into CI/CD, and
dependency updates should be followed by automated tests.

## Issue 15: Go Docker build failed because of toolchain mismatch

**Error encountered:**

The backend Dockerfile used:

`golang:1.23-alpine`

However, the backend `go.mod` required:

`go >= 1.26.0`

The Docker build environment was using Go 1.23.12 with
`GOTOOLCHAIN=local`.

**Root cause:**

The Go version in the Docker builder image did not satisfy the Go
version required by the application.

**Resolution direction:**

The builder image needed to use a Go version compatible with the backend
module.

The final Dockerfile version should be verified against the actual Go
version installed in the successful build pipeline.

**Learning:** Local Go versions and Docker builder versions must be
compatible with the application's `go.mod` requirements.

## Issue 16: EC2 instances were not serving frontend traffic

**Problem encountered:**

The public ALB returned:

`502 Bad Gateway`

Target health checks showed:

-   Frontend targets on port `3000`: unhealthy.
-   Backend target on port `8080`: one unhealthy and one draining.

Both target groups used:

-   Health check protocol: HTTP.
-   Health check path: `/health`.
-   Success codes: `200-299`.

**Investigation:**

Used AWS CLI to inspect target health:

``` powershell
aws elbv2 describe-target-health `
  --target-group-arn "<target-group-arn>" `
  --region us-east-1 `
  --output table
```

Checked SSM connectivity:

``` powershell
aws ssm describe-instance-information `
  --filters "Key=InstanceIds,Values=i-0e08168eb9c5592d6,i-00cb750ccf2dc30ab" `
  --region us-east-1
```

Both frontend instances were online in Systems Manager.

Then executed a remote Docker inspection command through SSM.

**Error discovered:**

``` text
sudo: docker: command not found
```

This showed that Docker was not available on either frontend EC2
instance.

**Root cause identified:**

The frontend instances did not have a usable Docker installation,
meaning the expected frontend containers could not be started through
Docker.

**Learning:**

An EC2 instance being healthy at the operating-system or SSM level does
not mean that the application is running.

The EC2 bootstrap process, Docker installation, ECR image pull,
container startup and ALB health checks must all be verified
independently.

## Issue 17: Terraform destroy failed due to IAM policy permissions

**Error encountered:**

``` text
iam:ListPolicyVersions AccessDenied
```

**Root cause:**

The GitHub Actions role did not have permission to list versions of the
managed IAM policy.

**Resolution proposed:**

Add the required IAM policy inspection and deletion permissions to the
GitHub Actions role.

**Learning:**

Terraform destroy requires read permissions as well as delete
permissions. The provider may need to inspect resource metadata and
versions before deletion.

## Issue 18: ECR Public repository deletion failed

**Error encountered:**

``` text
RepositoryNotEmptyException
```

**Root cause:**

The ECR Public repository still contained Docker images.

AWS does not allow a non-empty ECR repository to be deleted.

**Resolution proposed:**

Add a pre-destroy GitHub Actions step to:

1.  List ECR Public image digests.
2.  Delete the image digests.
3.  Run `terraform destroy`.
4.  Allow Terraform to delete the now-empty repository.

**Learning:**

Resource dependencies and deletion order matter during infrastructure
teardown.

# 5. Important Terraform State and Infrastructure Lessons

The most important infrastructure lesson from this project was the
relationship between Terraform state and real AWS resources.

Terraform does not automatically know that an AWS resource belongs to a
particular configuration simply because its name matches.

It tracks managed resources through state.

The project encountered duplicate infrastructure because different
execution environments were not consistently using the same state.

The final intended backend configuration was:

``` hcl
terraform {
  backend "s3" {
    bucket       = "goal-tracker-terraform-state-410247952638-us-east-1"
    key          = "goal-tracker/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

Key lessons:

-   Use one shared remote state for the same environment.
-   Enable state locking.
-   Never commit Terraform state files to Git.
-   Never delete the state file as a way of cleaning up infrastructure.
-   Import existing resources when bringing unmanaged resources under
    Terraform.
-   Review `terraform plan` before applying changes.
-   Distinguish resources managed by Terraform from manually created or
    orphaned resources.

# 6. What the Project Demonstrates Technically

The project demonstrates the following practical DevOps skills:

  Skill             Demonstration
  ----------------- -----------------------------------------
  Terraform         Modular infrastructure provisioning
  AWS networking    VPC, subnet and routing design
  AWS IAM           Role and policy management
  OIDC              Keyless GitHub-to-AWS authentication
  S3 backend        Remote Terraform state
  Docker            Application containerization
  Go                Backend build and dependency management
  Node.js           Frontend deployment
  ECR Public        Container image publishing
  GitHub Actions    CI/CD automation
  Trivy             Vulnerability scanning
  ALB               Application traffic distribution
  ASG               Application instance scaling
  RDS               Managed PostgreSQL
  Secrets Manager   Secure database credentials
  SSM               Remote EC2 administration
  CloudWatch        Monitoring and logs

# 7. Improvements Recommended for the Next Iteration

These are improvements worth implementing or demonstrating before
presenting the project as production-ready.

## 7.1 Separate CI and CD workflows

Keep application build and security scanning separate from
infrastructure provisioning.

A recommended structure:

-   `application-ci.yml`
-   `application-cd.yml`
-   `terraform-plan.yml`
-   `terraform-apply.yml`
-   `terraform-destroy.yml`

## 7.2 Add Terraform plan approval

Use a reviewed Terraform plan and a protected GitHub Environment for
production deployment.

Do not automatically apply every infrastructure change without reviewing
its impact.

## 7.3 Improve EC2 bootstrap reliability

The EC2 launch template should:

-   Install Docker.
-   Enable and start the Docker service.
-   Authenticate to ECR Public where needed.
-   Pull the expected application image.
-   Start the container.
-   Configure container restart behavior.
-   Write bootstrap logs.
-   Report failures clearly.

Validate user-data execution through cloud-init logs.

## 7.4 Add application health endpoints

The frontend and backend should expose health endpoints that return HTTP
200 when the application is ready.

For example:

`GET /health`

Ensure the target-group health-check path matches the actual application
endpoint.

## 7.5 Improve monitoring

Recommended CloudWatch alarms:

-   EC2 status check failures.
-   ALB unhealthy host count.
-   ALB HTTP 5xx responses.
-   Auto Scaling Group capacity.
-   RDS CPU and storage utilization.
-   RDS connection count.

## 7.6 Improve secrets and network security

-   Keep database credentials in Secrets Manager.
-   Avoid hardcoding credentials in user-data.
-   Restrict database access to the backend security group.
-   Restrict internal ALB access to the frontend tier.
-   Use SSM instead of exposing SSH wherever possible.
-   Avoid granting wildcard IAM permissions when resource-level
    permissions are supported.

## 7.7 Improve deployment reliability

Use immutable image tags based on Git commit SHA instead of relying only
on mutable tags such as `latest`.

Consider a deployment health check and rollback mechanism before
declaring a release successful.

# 8. Final Project Summary

The Goal Tracker application demonstrates how a modern three-tier
application can be deployed on AWS using infrastructure as code and
automated CI/CD.

The most valuable part of this project was not simply creating AWS
resources. It was learning how to troubleshoot and resolve real
infrastructure and pipeline failures.

The project involved:

-   Terraform module and version compatibility issues.
-   Remote state and infrastructure ownership problems.
-   IAM and OIDC authentication failures.
-   ECR Public registry authentication and image publishing.
-   Docker and Go toolchain compatibility.
-   Application health-check and EC2 bootstrap troubleshooting.
-   Resource cleanup and dependency management.

These experiences helped develop practical knowledge of AWS
infrastructure, CI/CD, container deployment, security and operational
troubleshooting.
