
variable "aws_region" {
  description = "AWS region where the Terraform state bucket will be created"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state"
  type        = string
  default     = "goal-tracker-terraform-state-410247952638-us-east-1"
}
