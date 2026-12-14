resource "aws_vpc" "ecs_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.name_prefix}-ecs-vpc" 
    # Environment = var.environment
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.ecs_vpc.id
}

resource "aws_subnet" "ecs_public" {
  count                   = length(var.azs)
  vpc_id                  = aws_vpc.ecs_vpc.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = {

    Name = "${var.name_prefix}-public-${count.index + 1}"
  }
}

resource "aws_subnet" "ecs_private" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.ecs_vpc.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.name_prefix}-private-${count.index + 1}"
  }
}


resource "aws_eip" "ecs_eip" {
  count       = length(var.azs)
  domain      = "vpc"
  depends_on  = [ aws_internet_gateway.igw ]

  tags = {
    Name        = "${var.name_prefix}-ecs-vpc-${count.index +1}" 
    # Environment = var.environment
  }
}

resource "aws_nat_gateway" "ecs_nat" {
  count         = length(var.azs)
  allocation_id = aws_eip.ecs_eip[count.index].id
  
  depends_on = [ aws_internet_gateway.igw ] 
  
  tags = {
    Name        = "${var.name_prefix}-ecs-vpc-${count.index + 1}" 
    # Environment = var.environment
  }
}

resource "aws_route_table" "ecs_public" {
  count         = length(var.azs)

  vpc_id        = aws_vpc.ecs_vpc.id


  route {

    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  } 

  tags = {
    Name        = "${var.name_prefix}-ecs-vpc-${count.index + 1}" 
    # Environment = var.environment
  }
}


resource "aws_route_table_association" "ecs_public" {
  count          = length(var.azs)

  subnet_id      = aws_subnet.ecs_public[count.index].id
  route_table_id = aws_route_table.ecs_public[count.index].id 


}


resource "aws_route_table" "ecs_private" {
  count         = length(var.azs)

  vpc_id        = aws_vpc.ecs_vpc.id


  route {

    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ecs_nat[count.index].id
  } 

  tags = {
    Name        = "${var.name_prefix}-private-rt-${count.index + 1}" 
    # Environment = var.environment
  }
}


resource "aws_route_table_association" "ecs_private" {
  count          = length(var.azs)

  subnet_id      = aws_subnet.ecs_private[count.index].id
  route_table_id = aws_route_table.ecs_private[count.index].id 


}