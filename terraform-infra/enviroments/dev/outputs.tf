# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "nat_gateway_ips" {
  description = "Elastic IPs of NAT Gateways"
  value       = module.vpc.nat_gateway_ips
}

# Bastion Outputs
output "bastion_public_ip" {
  description = "Public IP of bastion host"
  value       = module.bastion.bastion_public_ip
}

# ALB Outputs
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "application_url" {
  description = "URL to access the application"
  value       = "http://${module.alb.alb_dns_name}"
}

# RDS Outputs
output "db_endpoint" {
  description = "RDS database endpoint"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "db_name" {
  description = "Database name"
  value       = module.rds.db_name
}

# Secrets Outputs
output "db_secret_name" {
  description = "Name of database credentials secret in Secrets Manager"
  value       = module.secrets.db_secret_name
}

output "frontend_docker_image" {
  description = "Frontend ECR Public Docker image"
  value       = "${module.public_ecr.repository_uri}:frontend-latest"
}

output "backend_docker_image" {
  description = "Backend ECR Public Docker image"
  value       = "${module.public_ecr.repository_uri}:backend-latest"
}

# ASG Outputs
output "frontend_asg_name" {
  description = "Name of frontend Auto Scaling Group"
  value       = module.frontend_asg.asg_name
}

output "backend_asg_name" {
  description = "Name of backend Auto Scaling Group"
  value       = module.backend_asg.asg_name
}

output "ecr_public_repository_uri" {
  description = "ECR Public repository URI"
  value       = module.public_ecr.repository_uri
}

output "ecr_public_repository_name" {
  description = "ECR Public repository name"
  value       = module.public_ecr.repository_name
}

output "ecr_public_repository_arn" {
  description = "ECR Public repository ARN"
  value       = module.public_ecr.repository_arn
}


# Quick Start Commands
output "helpful_commands" {
  description = "Helpful commands for working with this infrastructure"
  value       = <<-EOT
    
    ═══════════════════════════════════════════════════════════════════
                    Goal Tracker Infrastructure - Dev
    ═══════════════════════════════════════════════════════════════════
    
output "application_url" {
  description = "Application URL"
  value       = "http://${module.alb.alb_dns_name}"
}

output "bastion_public_ip" {
  description = "Bastion host public IP"
  value       = module.bastion.bastion_public_ip
}

output "frontend_asg_name" {
  description = "Frontend Auto Scaling Group name"
  value       = module.frontend_asg.asg_name
}

output "backend_asg_name" {
  description = "Backend Auto Scaling Group name"
  value       = module.backend_asg.asg_name
}

output "db_secret_name" {
  description = "Database secret name in AWS Secrets Manager"
  value       = module.secrets.db_secret_name
}
    
    ═══════════════════════════════════════════════════════════════════
  EOT
}
