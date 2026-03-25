/*
This block defines required Terraform version and provider versions.
Helps avoid compatibility issues across environments.
Best practice in production infrastructure repositories.
*/
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

/* Locks Terraform version
Locks AWS provider version
Ensures consistent execution across teams and CI pipelines */
