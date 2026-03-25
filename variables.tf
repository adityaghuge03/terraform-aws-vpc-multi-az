/*
Region variable allows deployment in different AWS regions
without modifying infrastructure code.
*/
variable "region" {
  description = "AWS deployment region"
  type        = string
  default     = "ap-south-1"
}

/*
Availability zones list used for creating subnets across multiple AZs.
Supports high availability architecture.
*/

variable "azs" {
  description = "Availability zones for subnet deployment"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

