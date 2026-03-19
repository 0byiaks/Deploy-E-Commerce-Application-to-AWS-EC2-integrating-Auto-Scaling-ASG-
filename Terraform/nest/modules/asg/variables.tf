variable "project_name" {
  type        = string
  description = "The name of the project"
}

variable "environment" {
  type        = string
  description = "The environment of the project"
}

variable "instance_type" {
  type        = string
  description = "The instance type of the project"
}

variable "app_server_security_group_id" {
  type        = string
  description = "Security group ID for the application instances"
}

variable "amazon_linux_2_ami_id" {
  type        = string
  description = "The AMI ID of the project"
}

variable "record_name" {
  type        = string
  description = "The record name of the project"
}

variable "domain_name" {
  type        = string
  description = "The domain name of the project"
}

variable "iam_instance_profile_name" {
  type        = string
  description = "The instance profile name of the project"
}

variable "s3_bucket_name" {
  type        = string
  description = "The S3 bucket name of the project"
}

variable "service_provider_file_name" {
  type        = string
  description = "The service provider file name of the project"
}

variable "application_code_file_name" {
  type        = string
  description = "The application code file name of the project"
}

variable "rds_endpoint" {
  type        = string
  description = "The RDS endpoint of the project"
}

variable "rds_db_name" {
  type        = string
  description = "The RDS database name of the project"
}

variable "rds_db_username" {
  type        = string
  description = "The RDS database username of the project"
}

variable "private_app_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for the application instances"
}

variable "target_group_arn" {
  type        = string
  description = "ALB target group ARN to register instances in"
}

variable "sns_topic_arn" {
  type        = string
  description = "SNS topic ARN for ASG notifications (optional)"
  default     = null
}

variable "secret_name" {
  type        = string
  description = "Secrets Manager secret name/id used by user-data"
}

variable "aws_region" {
  type        = string
  description = "AWS region used by user-data AWS CLI calls"
}