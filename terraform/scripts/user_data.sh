#!/bin/bash
### Scripts entered as user data are run as the root user, so do not use the sudo command in the script
### Get the latest bug fixes and security updates by updating the software on your EC2 instance
dnf update -y
### Install the Amazon SSM Agent
sudo yum install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm
sudo systemctl enable amazon-ssm-agent
sudo systemctl start amazon-ssm-agent
### Install Apache Websever
dnf install httpd -y
### Start the web server
systemctl start httpd
### Configure the web server to start with each system boot
systemctl enable httpd
# Create .html for internet access
echo "<h1>Hello World from $(hostname -f)</h1>" > /var/www/html/index.html

# Self-signed cert. Add TLS support by installing the Apache module mod_ssl.
dnf install -y mod_ssl