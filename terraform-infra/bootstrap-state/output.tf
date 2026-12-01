output "aws_region" {
  description = "AWS region used for deployment"
  value       = var.aws_region
}

output "project_name" {
  description = "Project name"
  value       = var.project
}

output "environment" {
  description = "Deployment environment"
  value       = var.environment
}

output "terraform_state_bucket" {
  description = "S3 bucket used for Terraform remote state"
  value       = "goal-tracker-terraform-state-410247952638-us-east-1"
}

output "terraform_state_key" {
  description = "S3 key used for Terraform remote state"
  value       = "goal-tracker/dev/terraform.tfstate"
}