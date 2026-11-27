variable "repository_name" {
  description = "Name of the AWS ECR Public repository"
  type        = string
}

variable "repository_description" {
  description = "Description of the ECR Public repository"
  type        = string
  default     = "Public Docker image repository"
}

variable "tags" {
  description = "Tags to assign to the ECR repository"
  type        = map(string)
  default     = {}
}