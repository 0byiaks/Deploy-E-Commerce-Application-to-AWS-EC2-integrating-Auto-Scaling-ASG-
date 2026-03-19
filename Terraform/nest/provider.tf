terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Assumes TerraformExecutionRole
  # Note: In CI/CD, the role is already assumed via OIDC in GitHub Actions
  # The assume_role block is only needed for local development
  # assume_role {
  #   role_arn = "arn:aws:iam::716769866080:role/TerraformExecutionRole"
  # }
}