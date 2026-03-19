# Nest Terraform Stack (EC2 + ASG + ALB)

This directory deploys the `nest` application on AWS using Terraform.

## What This Stack Creates

- VPC with public and private subnets
- Secrets Manager secret for app/database settings
- IAM resources used by EC2 instances
- RDS database
- EC2 migration instance/module
- ALB with HTTPS
- ACM certificate
- Route53 record pointing to ALB
- EC2 Auto Scaling Group (ASG) for the application

Root module entrypoint: `main.tf`  
ASG child module: `modules/asg`

## Reusable Module Source

This stack uses reusable Terraform modules hosted in a separate GitHub repository:
`git@github.com:0byiaks/terraform-aws-modules.git`.

In `main.tf`, shared modules (for example VPC, IAM, RDS, ALB, ACM, Route53, and EC2 migration)
are consumed directly from that repository, while only the local ASG module is sourced from
`./modules/asg`.

## Prerequisites

- Terraform `>= 1.5.0`
- AWS credentials configured locally (or CI role)
- Access to the remote state backend:
  - S3 bucket: `cloudporject-terraform-remote-state`
  - DynamoDB lock table: `terraform-state-lock`
- SSH access to private module sources on GitHub (`git@github.com:0byiaks/terraform-aws-modules.git`)

## Key Files

- `provider.tf`: Terraform and provider versions
- `backend.tf`: remote state backend config
- `variables.tf`: input variable schema
- `terraform.tfvars`: environment values for deployment
- `main.tf`: root module wiring
- `modules/asg/main.tf`: launch template + ASG
- `modules/asg/deployment script.sh`: EC2 bootstrap/user-data script

## Configuration Notes

- Region comes from `aws_region` in `terraform.tfvars`.
- ALB target group type should be `instance` for EC2 targets.
- Health check path is configured in `main.tf` via ALB module input and is currently `/`.
- DB password is retrieved at boot from AWS Secrets Manager in `modules/asg/deployment script.sh`.

## Deploy Steps

From this directory (`Terraform/nest`):

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

## Destroy

```bash
terraform destroy
```

## Verify Deployment

- Check ASG has healthy instances in private app subnets
- Check target group health in ALB console
- Open `https://<record_name>.<domain_name>` after DNS propagation

## Deployment Screenshots

### 1) EC2 Instance Bootstrap and App Files

Shows successful Apache start and deployed app files under `/var/www/html`.

![EC2 instance terminal output](docs/screenshots/ec2-instance-terminal-output.png)

### 2) EC2 Instances Overview

Shows application and database EC2 instances in running state.

![EC2 instances overview](docs/screenshots/ec2-instances-overview.png)

### 3) RDS Database Overview

Shows the `dev-nest-db-instance` status and connectivity view.

![RDS instance overview](docs/screenshots/rds-instance-overview.png)

### 4) VPC Resource Map

Shows VPC, public/private subnets, route tables, Internet Gateway, and NAT Gateway layout.

![VPC resource map](docs/screenshots/vpc-resource-map.png)

### 5) EC2 SSH Session and Server Configuration

Shows SSH access to the EC2 instance and application/server configuration details on the host.

![Application homepage](docs/screenshots/application-homepage.png)

## Troubleshooting

### Target is unhealthy

If target health fails:

1. Confirm app server is running on instance:
   - `sudo systemctl status httpd`
2. Check user-data execution logs:
   - `/var/log/cloud-init-output.log`
3. Verify app files exist under `/var/www/html`
4. Validate ALB health check path matches a real route (`/` or `/index.php` as appropriate)
5. Ensure security groups allow ALB -> app instance on port 80

### DB connection issues

- Confirm instance role can call `secretsmanager:GetSecretValue`
- Confirm secret contains expected JSON keys (`username`, `password`)
- Confirm RDS security group allows traffic from app server SG




