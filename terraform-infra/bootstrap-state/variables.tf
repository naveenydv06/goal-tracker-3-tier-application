variable "aws_region" {
  description = "AWS region where infrastructure will be deployed"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name used for resource naming"
  type        = string
  default     = "goal-tracker"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}