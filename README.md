# Network-Admin-AWS-Docker
This project was developed as part of the Administration of Computer Networks course and focuses on designing and deploying a hybrid on-premise/cloud network infrastructure with automated application deployment using Docker.

Within the project we:

Configured a local network with a Windows Server providing Active Directory, DNS and DHCP services, and joined multiple Windows clients to the domain.

Set up an AWS VPC with public and private subnets, NAT Gateway and an Elastic IP, securing inbound/outbound traffic via security groups.

Deployed an Ubuntu Server (EC2) running Apache2 as a virtual host and implemented continuous deployment of a web application from GitLab using GitLab Runner and Terraform.

Ran the application and its database in Docker containers, ensuring SSL/TLS encryption and automatic update on each repository push.

Registered the application within the internal DNS so that it’s accessible from the domain under a custom URL (www.[nesto].arm.com).

This setup simulates a real-world enterprise environment where on-premise services and cloud infrastructure work together, and showcases skills in network administration, cloud configuration, DevOps (Docker, Terraform, GitLab CI/CD) and security practices.
