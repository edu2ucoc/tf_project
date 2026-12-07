# ───────────────────────────
# VPC
# ───────────────────────────
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${local.cluster_name}-vpc"
  }
}

# ───────────────────────────
# IGW
# ───────────────────────────
resource "aws_internet_gateway" "public" {
  tags = {
    Name = "${local.cluster_name}-igw"
  }
  vpc_id = aws_vpc.main.id
}

# ───────────────────────────
# subet
# ───────────────────────────
resource "aws_subnet" "public" {
  # 멀티 az (2개)
  for_each          = local.public_subnets
  availability_zone = each.value.az
  cidr_block        = each.value.cidr
  vpc_id            = aws_vpc.main.id
  map_public_ip_on_launch = true # public
  tags = {
    Name = "${local.cluster_name}-public-${upper(each.key)}"
    # 커스텀 태그 표시 -> 쿠버네티스 식별
    "kubernetes.io/role/alb" = "1"
  }
}
resource "aws_subnet" "app" {
  for_each          = local.app_subnets
  availability_zone = each.value.az
  cidr_block              = each.value.cidr
  vpc_id                  = aws_vpc.main.id  
  map_public_ip_on_launch = false # private
  tags = {
    Name = "${local.cluster_name}-app-${upper(each.key)}"
    # 커스텀 태그 표시 -> 쿠버네티스 식별
    "kubernetes.io/role/internal-alb" = "1"
  }  
}
resource "aws_subnet" "db" {
  for_each          = local.db_subnets
  availability_zone = each.value.az
  cidr_block              = each.value.cidr
  vpc_id                  = aws_vpc.main.id  
  map_public_ip_on_launch = false # private
  tags = {
    Name = "${local.cluster_name}-db-${upper(each.key)}"
  }  
}

# ───────────────────────────
# nat gatway
# ───────────────────────────

# ───────────────────────────
# route table/association
# ───────────────────────────