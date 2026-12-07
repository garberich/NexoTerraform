resource "aws_ecr_repository" "api" {
  name                 = "nexo-api"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name      = "nexo-api"
    Project   = "NexoOrders"
    ManagedBy = "Terraform"
  }
}

resource "aws_ecr_repository" "ui" {
  name                 = "nexo-ui"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name      = "nexo-ui"
    Project   = "NexoOrders"
    ManagedBy = "Terraform"
  }
}
