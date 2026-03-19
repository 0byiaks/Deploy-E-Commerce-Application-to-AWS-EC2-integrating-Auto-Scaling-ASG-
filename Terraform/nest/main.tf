# VPC Module
module "vpc" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/vpc"

  vpc_cidr                     = var.vpc_cidr
  public_subnet_az1_cidr       = var.public_subnet_az1_cidr
  public_subnet_az2_cidr       = var.public_subnet_az2_cidr
  private_subnet_app_az1_cidr  = var.private_subnet_app_az1_cidr
  private_subnet_app_az2_cidr  = var.private_subnet_app_az2_cidr
  private_subnet_data_az1_cidr = var.private_subnet_data_az1_cidr
  private_subnet_data_az2_cidr = var.private_subnet_data_az2_cidr
  project_name                 = var.project_name
  environment                  = var.environment
}

# Secrets Manager Module
module "secrets_manager" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/secrets-manager"

  secret_name = var.secret_name
}

# IAM Module
module "iam" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/iam"

  environment    = var.environment
  project_name   = var.project_name
  secret_name    = var.secret_name
  aws_region     = var.aws_region
  aws_account_id = var.aws_account_id
  s3_uri         = var.s3_uri
}

# RDS Module
module "rds" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/rds"

  environment          = var.environment
  project_name         = var.project_name
  db_security_group_id = module.vpc.db_security_group_id
  database_subnet_ids  = module.vpc.private_data_subnet_ids
  secrets_json         = module.secrets_manager.secrets_json
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  allocated_storage    = var.allocated_storage
  multi_az_deployment  = var.multi_az_deployment
}
# EC2 Migration Module (depends on RDS)
module "ec2-migrate" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/ec2-migrate"

  environment            = var.environment
  project_name           = var.project_name
  instance_type          = var.instance_type
  amazon_linux_2_ami_id  = var.amazon_linux_2_ami_id
  private_app_subnet_ids = module.vpc.private_app_subnet_ids
  dms_security_group_id  = module.vpc.dms_security_group_id
  ec2_role_name          = module.iam.ec2_instance_profile_name
  db_endpoint            = module.rds.db_endpoint
  rds_db_name            = module.secrets_manager.db_name
  rds_db_username        = module.secrets_manager.username
  s3_uri                 = var.s3_uri
  aws_region             = var.aws_region
  secret_name            = var.secret_name

  depends_on = [module.rds]

}



# ALB Module
module "alb" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/alb?ref=main"

  project_name          = var.project_name
  environment           = var.environment
  load_balancer_type    = var.load_balancer_type
  alb_security_group_id = module.vpc.alb_security_group_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  certificate_arn       = module.acm.acm_certificate_arn
  target_type           = var.target_type
  vpc_id                = module.vpc.vpc_id
  health_check_path     = "/"
}

# ACM Module
module "acm" {
  source = "git@github.com:0byiaks/terraform-aws-modules.git//modules/acm"

  environment  = var.environment
  project_name = var.project_name
  domain_name  = var.domain_name

}

# Route 53 Module
module "route53" {
  source = "git::ssh://git@github.com/0byiaks/terraform-aws-modules.git//modules/route53"

  environment    = var.environment
  project_name   = var.project_name
  zone_id        = var.zone_id
  record_name    = var.record_name
  alb_dns_name   = module.alb.alb_dns_name
  alb_zone_id    = module.alb.alb_zone_id
  operator_email = var.operator_email
}

# ASG Module
module "asg" {
  source = "./modules/asg"

  environment  = var.environment
  project_name = var.project_name

  amazon_linux_2_ami_id        = var.amazon_linux_2_ami_id
  instance_type                = var.instance_type
  app_server_security_group_id = module.vpc.app_server_security_group_id
  private_app_subnet_ids       = module.vpc.private_app_subnet_ids
  target_group_arn             = module.alb.alb_target_group_arn

  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  aws_region                = var.aws_region
  secret_name               = var.secret_name

  record_name                = var.record_name
  domain_name                = var.domain_name
  s3_bucket_name             = var.s3_bucket_name
  service_provider_file_name = var.service_provider_file_name
  application_code_file_name = var.application_code_file_name

  rds_endpoint    = module.rds.db_endpoint
  rds_db_name     = module.secrets_manager.db_name
  rds_db_username = module.secrets_manager.username

  # Optional; set if you add an SNS topic for ASG notifications
  # sns_topic_arn = var.sns_topic_arn

  depends_on = [module.ec2-migrate]
}
