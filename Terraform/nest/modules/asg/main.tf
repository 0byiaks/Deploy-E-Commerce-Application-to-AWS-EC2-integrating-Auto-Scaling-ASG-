# Launch Template for Auto Scaling Group
resource "aws_launch_template" "app_server_launch_template" {
  name                   = "${var.environment}-${var.project_name}-app-server-launch-template"
  image_id               = var.amazon_linux_2_ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [var.app_server_security_group_id]
  iam_instance_profile {
    name = var.iam_instance_profile_name
  }
  monitoring {
    enabled = true
  }
  user_data = base64encode(templatefile("${path.module}/deployment script.sh", {
    PROJECT_NAME               = var.project_name
    ENVIRONMENT                = var.environment
    RECORD_NAME                = var.record_name
    DOMAIN_NAME                = var.domain_name
    S3_BUCKET_NAME             = var.s3_bucket_name
    SERVICE_PROVIDER_FILE_NAME = var.service_provider_file_name
    APPLICATION_CODE_FILE_NAME = var.application_code_file_name
    RDS_ENDPOINT               = var.rds_endpoint
    RDS_DB_NAME                = var.rds_db_name
    RDS_DB_USERNAME            = var.rds_db_username
    SECRET_NAME                = var.secret_name
    AWS_REGION                 = var.aws_region
  }))
}

# Auto Scaling Group for the application server
resource "aws_autoscaling_group" "asg" {
  name                = "${var.environment}-${var.project_name}-asg"
  vpc_zone_identifier = var.private_app_subnet_ids
  launch_template {
    id      = aws_launch_template.app_server_launch_template.id
    version = "$Latest"
  }
  min_size          = 1
  max_size          = 2
  desired_capacity  = 1
  health_check_type = "ELB"
  target_group_arns = [var.target_group_arn]

  tag {
    key                 = "Name"
    value               = "${var.environment}-${var.project_name}-app-server"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

# SNS notification for ASG events
resource "aws_autoscaling_notification" "asg_notification" {
  count       = var.sns_topic_arn == null ? 0 : 1
  group_names = [aws_autoscaling_group.asg.name]
  notifications = [
    "autoscaling:EC2_INSTANCE_LAUNCH",
    "autoscaling:EC2_INSTANCE_TERMINATE",
    "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
    "autoscaling:EC2_INSTANCE_TERMINATE_ERROR"
  ]
  topic_arn  = var.sns_topic_arn
  depends_on = [aws_autoscaling_group.asg]
}