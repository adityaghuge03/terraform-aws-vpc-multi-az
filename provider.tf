/*
Provider block configures connection between Terraform and AWS.
Region value comes from variables.tf for flexibility.
*/
provider "aws" {
  region = var.region
}

/* Separates provider configuration from infrastructure resources
Allows region reuse across environments
Improves modularity */