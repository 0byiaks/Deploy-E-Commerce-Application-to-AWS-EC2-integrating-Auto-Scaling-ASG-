
# Environment
environment  = "dev"
project_name = "nest"
aws_region   = "us-east-1"

# VPC
vpc_cidr                     = "10.0.0.0/16"
public_subnet_az1_cidr       = "10.0.0.0/24"
public_subnet_az2_cidr       = "10.0.1.0/24"
private_subnet_app_az1_cidr  = "10.0.2.0/24"
private_subnet_app_az2_cidr  = "10.0.3.0/24"
private_subnet_data_az1_cidr = "10.0.4.0/24"
private_subnet_data_az2_cidr = "10.0.5.0/24"

# Secrets Manager
secret_name = "dev-app-secrets"

# RDS 
engine              = "mysql"
engine_version      = "8.4.7"
instance_class      = "db.t3.micro"
allocated_storage   = 20
multi_az_deployment = false

# EC2 Migration
amazon_linux_2_ami_id = "ami-0532be01f26a3de55"
instance_type         = "t3.micro"
s3_uri                = "s3://dev-nest-app-webfiles1/V1__nest.sql"
aws_account_id        = "716769866080"

# ACM
domain_name = "titotest.co.uk"
zone_id     = "Z03698368RPB0I5RZFI7"


# ALB
load_balancer_type = "application"
health_check_path  = "/"
target_type        = "instance"

# Route 53
record_name    = "www"
operator_email = "austinbale667@gmail.com"

# Application values
s3_bucket_name             = "dev-nest-app-webfiles1"
service_provider_file_name = "AppServiceProvider"
application_code_file_name = "nest"

# ASG


