output "api_ecr_repository_url" {
  description = "URL of the API ECR repository."
  value       = aws_ecr_repository.api.repository_url
}

output "ui_ecr_repository_url" {
  description = "URL of the UI ECR repository."
  value       = aws_ecr_repository.ui.repository_url
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Endpoint of the EKS cluster."
  value       = module.eks.cluster_endpoint
}

output "eks_vpc_id" {
  description = "ID of the VPC hosting EKS."
  value       = module.vpc.vpc_id
}