output "api_ecr_repository_url" {
  description = "URL of the API ECR repository."
  value       = aws_ecr_repository.api.repository_url
}

output "ui_ecr_repository_url" {
  description = "URL of the UI ECR repository."
  value       = aws_ecr_repository.ui.repository_url
}
