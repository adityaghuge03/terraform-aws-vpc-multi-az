/*
locals block stores reusable internal values.
Improves readability and avoids hardcoding CIDR repeatedly.
*/
locals {
  vpc_cidr              = "10.0.0.0/16"
  public_subnet_offset  = 0
  private_subnet_offset = 3
}
/*locals improve maintainability
avoid repeating CIDR values
support scalable subnet planning*/