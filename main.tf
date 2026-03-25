/*
Creates main VPC network container.
All subnets and routing components will exist inside this VPC.
*/

resource "aws_vpc" "main" {
  cidr_block = local.vpc_cidr
  tags = {
    Name = "multi-az-vpc"

    Environment = "dev"

    Project = "terraform-vpc-foundation"

    ManagedBy = "Terraform"
  }
}
/*
cidr_block defines IP range of VPC
tags help with resource identification and FinOps tracking
local.vpc_cidr improves maintainability
*/


/*
Creates three public subnets across multiple AZs.
map_public_ip_on_launch ensures instances receive public IP automatically.
*/

resource "aws_subnet" "public" {
  count      = 3
  vpc_id     = aws_vpc.main.id
  cidr_block = cidrsubnet(local.vpc_cidr, 8, count.index)

  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-${count.index}"
    type = "public"
  }
}

/*
count creates 3 subnets automatically
count.index distributes across AZs
cidrsubnet auto-generates subnet ranges
*/

/*
Creates private subnets across multiple AZs.
Private subnets do not receive public IP addresses.
Used for application layer or database layer deployment.
*/

resource "aws_subnet" "private" {
  count             = 3
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(local.vpc_cidr, 8, count.index + local.private_subnet_offset)
  availability_zone = var.azs[count.index]
  tags = {
    Name = "private-subnet-${count.index}"
    type = "private"
  }
}


/*
Internet Gateway enables internet connectivity for public subnets.
Required for resources that need outbound internet access.
*/
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name      = "main-igw"
    ManagedBy = "Terraform"
  }
}
/*
Internet Gateway connects VPC to the internet
Used by public subnets
Required before creating NAT Gateway
*/

/*
Elastic IP provides static public IP required for NAT Gateway.
Ensures private subnet instances can access internet securely.
*/
resource "aws_eip" "nat_eip" {
  domain = "vpc"
  tags = {
    Name = "Nat-Eip"
  }
}

/*
NAT Gateway requires Elastic IP
Elastic IP provides static outbound internet address
Used by private subnet routing
*/

/*
NAT Gateway allows private subnet resources to access internet
without exposing them publicly.
Placed inside public subnet.
*/
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public[0].id
  tags = {
    Name = "Main-Nat-Gateway"
  }
}

/*
NAT Gateway must always be placed inside public subnet
*/

/*
Public route table routes internet traffic via Internet Gateway.
Attached to all public subnets.
*/
resource "aws_route_table" "pulic_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id

  }
  tags = {
    Name = "public-route-table"
  }

}

/*
Associates public route table with all public subnets.
Uses count meta-argument for automation.
*/
resource "aws_route_table_association" "public_assoc" {
  count          = 3
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.pulic_rt.id
}

/*
count meta-argument
resource referencing with index
*/

/*
Private route table routes outbound internet traffic
through NAT Gateway instead of Internet Gateway.
*/
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat.id
  }
  tags = {
    Name = "private-route-table"
  }
}

resource "aws_route_table_association" "private_assoc" {
  count          = 3
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_rt.id
}
/*
Private subnet traffic routed through NAT Gateway
Instances remain private but still access internet
*/