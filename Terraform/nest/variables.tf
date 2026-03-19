variable "aws_region" {
  description = "AWS region"
  type        = string
}

# VPC
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_az1_cidr" {
  description = "CIDR block for public subnet in AZ1"
  type        = string
}

variable "public_subnet_az2_cidr" {
  description = "CIDR block for public subnet in AZ2"
  type        = string
}

variable "private_subnet_app_az1_cidr" {
  description = "CIDR block for private subnet in AZ1 for application"
  type        = string
}

variable "private_subnet_app_az2_cidr" {
  description = "CIDR block for private subnet in AZ2 for application"
  type        = string
}

variable "private_subnet_data_az1_cidr" {
  description = "CIDR block for private subnet in AZ1 for database"
  type        = string
}

variable "private_subnet_data_az2_cidr" {
  description = "CIDR block for private subnet in AZ2 for database"
  type        = string
}
variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "secret_name" {
  description = "Name of the secret in AWS Secrets Manager"
  type        = string
}

variable "engine" {
  description = "Database engine (e.g., mysql, postgres)"
  type        = string
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "allocated_storage" {
  description = "Allocated storage for RDS in GB"
  type        = number
}

variable "multi_az_deployment" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
}

variable "amazon_linux_2_ami_id" {
  description = "AMI ID for Amazon Linux 2"
  type        = string
}

variable "instance_type" {
  description = "Instance type for the EC2 instance"
  type        = string
}


variable "s3_uri" {
  description = "S3 URI for the migration SQL script"
  type        = string
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "domain_name" {
  description = "Domain name"
  type        = string
}

variable "load_balancer_type" {
  description = "Type of the load balancer"
  type        = string
}

variable "health_check_path" {
  description = "Path for the health check"
  type        = string
}

variable "target_type" {
  description = "Type of the target group"
  type        = string
}

variable "zone_id" {
  description = "Zone ID"
  type        = string
}

variable "record_name" {
  description = "Record name"
  type        = string
}

variable "operator_email" {
  description = "Email address of the operator"
  type        = string
}

variable "s3_bucket_name" {
  description = "S3 bucket name"
  type        = string
}

variable "service_provider_file_name" {
  description = "Service provider file name"
  type        = string
}

variable "application_code_file_name" {
  description = "Application code file name"
}




