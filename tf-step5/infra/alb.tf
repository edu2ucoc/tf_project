####################################
# public ALB : internet <-> ALB <-> WEB ASG
####################################

# 1. LB 생성
resource "aws_lb" "public" {
    load_balancer_type  = "application"
    name                = "${local.project}-public-alb"
    internal            = false # 인터넷 경계, 인터넷 경계 트레픽
    # 보안그룹
    security_groups     = [ aws_security_group.public_alb.id ] 
    # 관련 서브넷 -> 서브넷의 id는 리소스가 생성된후 확인 가능하므로, 하드코딩 불가함
    # 반복문을 이용하여 표기 -> 전체는 [] 로 감싸서 자료구조 맞춤
    subnets             = [ for subnet in aws_subnet.public: subnet.id ] 
    tags = {
      Name = "${local.project}-public-ALB"
    }
}
# 2. LB가 주기적으로 대상 web EC2의 상태를 체크하는 설정
resource "aws_lb_target_group" "web" {
    # 기본정보
    name        = "${local.project}-web-tg"
    port        = 80
    protocol    = "HTTP"
    target_type = "instance"
    vpc_id      = aws_vpc.main.id

    # 주기적 점검 내용

    # 태그
    tags = {
      Name = "${local.project}-web-TG"
    }
}
# 3. 80요청->전달, 리슨너 구성
resource "aws_lb_listener" "public_http" {
}


####################################
# internal ALB : WEB ASG <-> internal ALB <-> WAS ASG
####################################

# 4. LB 생성
resource "aws_lb" "internal" {  
    load_balancer_type  = "application"
    name                = "${local.project}-intenal-alb"
    internal            = true # 내부용
    # 보안그룹
    security_groups     = [ aws_security_group.internal_alb.id ] 
    # 관련 서브넷 -> 서브넷의 id는 리소스가 생성된후 확인 가능하므로, 하드코딩 불가함
    # 반복문을 이용하여 표기 -> 전체는 [] 로 감싸서 자료구조 맞춤
    subnets             = [ for subnet in aws_subnet.app: subnet.id ] 
    tags = {
      Name = "${local.project}-intenal-ALB"
    }
}
# 5. LB가 주기적으로 대상 was EC2의 상태를 체크하는 설정
resource "aws_lb_target_group" "was" {
}
# 6. 8000요청->전달, 리슨너 구성
resource "aws_lb_listener" "internal_http" {
}