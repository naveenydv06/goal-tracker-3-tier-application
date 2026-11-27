output "repository_name" {
  description = "Name of the ECR Public repository"
  value       = aws_ecrpublic_repository.this.repository_name
}

output "repository_uri" {
  description = "URI of the ECR Public repository"
  value       = aws_ecrpublic_repository.this.repository_uri
}

output "repository_arn" {
  description = "ARN of the ECR Public repository"
  value       = aws_ecrpublic_repository.this.arn
}