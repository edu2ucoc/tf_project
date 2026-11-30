data "aws_vpc" "default" {
  default = true
}
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
resource "aws_security_group" "ai-cp2-15-sg" {
  name        = "ai-cp2-15-sg"
  description = "ai-cp2-15 security group"
  vpc_id      = data.aws_vpc.default.id
  ingress {
    protocol    = "tcp"
    from_port   = 22 # 허용할 포트 범위의 시작 번호
    to_port     = 22 # 허용할 포트 범위의 끝 번호
    cidr_blocks = ["222.108.125.33/32"]
    description = "SSH"
  }
  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"] # 전세계로 개방
    description = "HTTP"
  }
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
resource "aws_instance" "ai-cp2-15-ec2" {
  tags = {
    # 리소스별 고유한 이름 부여
    Name = "ai-cp2-15-ec2-${count.index+1}"
  }
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name
  subnet_id     = data.aws_subnets.default.ids[0] # a,b,c,d중 첫번재
  vpc_security_group_ids = [
    aws_security_group.ai-cp2-15-sg.id
  ]
  # 동일 스펙의 ec2를 N개 구성하고 싶다면 count=n
  count = 2
}
# 서울 리전의 쿼터 수 고려하여 배제
# resource "aws_eip" "ai-cp2-15-eip" {
#   instance = aws_instance.ai-cp2-15-ec2.id
#   domain   = "vpc"
# }