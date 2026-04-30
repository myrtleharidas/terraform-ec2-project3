This project uses Terraform to provision a complete web server infrastructure on AWS, including:

EC2 instance (Apache + PHP)
Security Groups (HTTP, HTTPS, SSH)
Elastic IP
Route 53 DNS record
Automated server setup using user data script
📌 Project Overview

This setup deploys a web server that:

Installs Apache & PHP
Hosts a simple PHP application displaying hostname
Exposes the server via Elastic IP
Maps a custom domain using Route 53
