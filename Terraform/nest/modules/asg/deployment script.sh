#!/bin/bash

# ================================================================
# Define environment variables
# ================================================================

# Define environment variables (templated by Terraform templatefile)
export PROJECT_NAME='${PROJECT_NAME}'
export ENVIRONMENT='${ENVIRONMENT}'
export RECORD_NAME='${RECORD_NAME}'
export DOMAIN_NAME='${DOMAIN_NAME}'
export S3_BUCKET_NAME='${S3_BUCKET_NAME}'
export SERVICE_PROVIDER_FILE_NAME='${SERVICE_PROVIDER_FILE_NAME}'
export APPLICATION_CODE_FILE_NAME='${APPLICATION_CODE_FILE_NAME}'
export RDS_ENDPOINT='${RDS_ENDPOINT}'
export RDS_DB_NAME='${RDS_DB_NAME}'
export RDS_DB_USERNAME='${RDS_DB_USERNAME}'
export SECRET_NAME='${SECRET_NAME}'
export AWS_REGION='${AWS_REGION}'

# ================================================================
# Verify all environment variables are set
# ================================================================

# Verify all variables are set
echo "PROJECT_NAME: $PROJECT_NAME"
echo "ENVIRONMENT: $ENVIRONMENT"
echo "RECORD_NAME: $RECORD_NAME"
echo "DOMAIN_NAME: $DOMAIN_NAME"
echo "S3_BUCKET_NAME: $S3_BUCKET_NAME"
echo "SERVICE_PROVIDER_FILE_NAME: $SERVICE_PROVIDER_FILE_NAME"
echo "APPLICATION_CODE_FILE_NAME: $APPLICATION_CODE_FILE_NAME"
echo "RDS_ENDPOINT: $RDS_ENDPOINT"
echo "RDS_DB_NAME: $RDS_DB_NAME"
echo "RDS_DB_USERNAME: $RDS_DB_USERNAME"
echo "SECRET_NAME: $SECRET_NAME"
echo "AWS_REGION: $AWS_REGION"

# ================================================================
# Retrieve RDS database credentials from AWS Secrets Manager
# ================================================================

# Install jq if not available (for JSON parsing)
sudo yum install -y jq

# Retrieve secret from Secrets Manager
SECRET_JSON=$(aws secretsmanager get-secret-value \
  --secret-id ${SECRET_NAME} \
  --region ${AWS_REGION} \
  --query SecretString \
  --output text)

# Parse username and password from JSON
export RDS_DB_USERNAME=$(echo $SECRET_JSON | jq -r '.username')
export RDS_DB_PASSWORD=$(echo $SECRET_JSON | jq -r '.password')

# ================================================================
# Install server dependencies
# ================================================================

# Update all packages
sudo yum update -y

# Install PHP 8 and required extensions
sudo dnf install -y httpd php php-cli php-fpm php-mysqlnd php-bcmath php-ctype php-fileinfo php-json php-mbstring php-openssl php-pdo php-gd php-tokenizer php-xml php-curl

# Update PHP settings for memory and execution time
sudo sed -i '/^memory_limit =/ s/=.*$/= 256M/' /etc/php.ini
sudo sed -i '/^max_execution_time =/ s/=.*$/= 300/' /etc/php.ini

# Enable mod_rewrite in Apache for .htaccess support
sudo sed -i '/<Directory "\/var\/www\/html">/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/httpd/conf/httpd.conf

# ================================================================
# Upload application code to EC2
# ================================================================

# Download the app zip file from S3
sudo aws s3 cp s3://${S3_BUCKET_NAME}/${APPLICATION_CODE_FILE_NAME}.zip /var/www/html

# Navigate to web directory
cd /var/www/html

# Unzip the app code
sudo unzip ${APPLICATION_CODE_FILE_NAME}.zip

# Copy all files from 'nest' to web root
sudo cp -R ${APPLICATION_CODE_FILE_NAME}/. /var/www/html/

# Remove the 'nest' directory and zip file
sudo rm -rf ${APPLICATION_CODE_FILE_NAME} ${APPLICATION_CODE_FILE_NAME}.zip

# ================================================================
# Set permissions for directories
# ================================================================

# Set permissions for web and storage directories
sudo chmod -R 777 /var/www/html
sudo chmod -R 777 /var/www/html/bootstrap/cache/
sudo chmod -R 777 /var/www/html/storage/

# ================================================================
# Update the .env file
# ================================================================

# Update .env variables
sudo sed -i "/^APP_NAME=/ s|=.*$|=${PROJECT_NAME}-${ENVIRONMENT}|" .env
sudo sed -i "/^APP_URL=/ s|=.*$|=https://${RECORD_NAME}.${DOMAIN_NAME}/|" .env
sudo sed -i "/^DB_HOST=/ s|=.*$|=${RDS_ENDPOINT}|" .env
sudo sed -i "/^DB_DATABASE=/ s|=.*$|=${RDS_DB_NAME}|" .env
sudo sed -i "/^DB_USERNAME=/ s|=.*$|=${RDS_DB_USERNAME}|" .env
sudo sed -i "/^DB_PASSWORD=/ s|=.*$|=$(printf '%s\n' "$RDS_DB_PASSWORD" | sed 's/[\/&|]/\\&/g')|" .env

# ================================================================
# verify .env contents
# ================================================================



# ================================================================
# Replace the AppServiceProvider.php file
# ================================================================

# Replace AppServiceProvider.php
sudo aws s3 cp s3://${S3_BUCKET_NAME}/${SERVICE_PROVIDER_FILE_NAME}.php /var/www/html/app/Providers/AppServiceProvider.php

# ================================================================
# Start and enable Apache to run on boot
# ================================================================

# Enable Apache to start automatically on boot
sudo systemctl enable httpd

# Start Apache service
sudo systemctl start httpd

# Verify Apache is running
sudo systemctl status httpd
