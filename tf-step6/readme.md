# 목표
- v1 버전를 기반으로 쿠버네티스 도입 -> 리팩토리 진행(구조 전면 조정)
- 쿠버네티스
    - 구성
        - 디테일하게 직접 전체 구성
            - 온프레미스, 클라우드내 커스텀 구성 
        - [v] audo mode(관리파트)를 기반 + 데이터파트 직접 구성
            - EKS, ECR를 활용 + IaC 적용 구성

# 쿠버네티스
- 컨테이너를 여러 서버에 배치, 장애 발생시 복구, 트레픽에 따라 컨테이너 확장/감소하는 시스템
- 수많은 컨테이터화된 애플리케이션의 배포, 확장, 관리를 자동화 하는 오픈소스 기반의 `컨테이너 오케이스트레이션 표준 플랫폼`
- 클러스터 단위로 작동
    - aws eks에서 쿠버네티스 1개 생성 > 클러스터 하나 생성
        - 구성
            - 컨트롤 플레인 (마스터 노드) > 전체 클러스터의 두되 역활 > auto mode 사용시 자동구성
            - 데이터 플레인 (워커   노드) > 실제 컨테이너 어플리케이션 구동/실제 일을 하는 역활 > auto mode 사용시 집중적 커스텀 영역

# 쿠버네티스 구조
- 쿠버네티스 중심 기반 구성
![쿠버네티스 중심 기반 구성](./쿠버네티스구조_2.png)

- AWS EKS 중심 기반 구성
![AWS EKS 중심 기반 구성](./쿠버네티스구조_1.png)

# 트레픽 흐름도
```
                         Internet
                            │
                            ▼
                 AWS Application Load Balancer
                            │
                      Kubernetes Ingress
                            │
                            ▼
                    WEB Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WEB Pod 1                 WEB Pod 2
        Nginx Container           Nginx Container
                │
                └───────────┬───────────┘
                            │
                            ▼
                    WAS Service(ClusterIP)
                            │
                ┌───────────┴───────────┐
                ▼                       ▼
          WAS Pod 1                 WAS Pod 2
        FastAPI Container         FastAPI Container
                │                       │
                └───────────┬───────────┘
                            │
                            ▼
                     Amazon RDS MySQL
                      Multi-AZ 구성
```

# 개별 요소 역활
- Control Plane : 마스터 노드
- Data Plane : 워커 노드(Worker Node)

| Kubernetes      | AWS에서 실제 반영되는 대상          | 역할                   |
| --------------- | ------------------------- | -------------------- |
| 두뇌 - Control Plane  |  |  |
| Control Plane   | EKS 관리 영역                 | API, 스케줄링, 상태 관리     |
|    | API Server    | kubectl(CLI 명령어)·YAML(구성플랜) 요청(명령) 접수  |
|    | Scheduler     | Pod가 실행될 Node 결정 - 요청에 대한 처리 누가 할지 (노드 선택)  |
|    | Controller    | 원하는 상태와 실제 상태 비교 - 차이가 있으면 반영  |
|    | etcd          | 클러스터 선언·상태 저장  |
| Auto Mode       | EKS 관리 기능                 | Node 생성·축소와 네트워크 자동화, 컨트롤 플레인 역활 담당 |
| 클러스터 - Data Plane |  |  |
| Cluster         | Amazon EKS                | Kubernetes 전체 환경, 1개 클러스터 내에서 namespace로 쿠버네티스 프로젝트당 리소스 논리적 격기      |
|             | Ingress         | 외부 라우팅 규칙, Application Load Balancer         |
|             | Deployment         | Pod 개수·버전·복구 관리         |
|             | HPA · PDB         | 확장과 최소유지등 가용성 정책 <br>Kubernetes + Metrics, <br>Pod 수 자동 증가·감소 처리          |
|             | ConfigMap · Secret         | 설정과 민감정보 주입 <br> Kubernetes Secret, DB 계정 및 암호 전달         |
| Node            | Auto Mode 관리형 컴퓨팅         | Pod가 실행되는 물리적 서버, EKS에서는 EC2, AZ-a~d 까지 가용영역에 n개 배치됨         |
| Pod             | Node 내부 컨테이너              | Pod 안에는 통상 1개(필요시 n개) 컨테이너, <br/>Nginx, FastAPI 실행,<br/>Web Pod(내부에 nginx 컨테이너)    |
| Service         | Kubernetes 내부 네트워크        | 변경되는 WEB Pod를 하나의 고정 주소로 묶음 <br/>Pod 간 고정 접속 주소, WEB Service, WAS Service       |
| VPC 네트워크        | VPC/Subnet/ENI            | Node와 Pod 통신         |
| 기타 구성 | |  |
| Container Image | Amazon ECR                | WEB/WAS 이미지 저장       |
| Database        | Amazon RDS                | MySQL 데이터 저장         |

# 구조
```
/tf-step6
L apps                  : 컨테이너를 구성하는 이미지 작성용
    L web               : nginx 관련 
        L Dockerfile
        L index.html
        L nginx.conf
    L was               : fastapi 관련
        L Dockerfile
        L app.py
        L requirements.txt
L infra                 : 인프라 구성
    L [v]01_versions.tf    : 버전
    L [*]02_variables.tf   : 변수(필요시 외부 입력처리)
    L [v]03_locals.tf      : 반복, 상수, 공용
    L [v]04_providers.tf   : aws, 리전, 공용태그
    L [v]05_vpc.tf         : vpc, subnet, igw, nat(x), route table

    L [v]06_iam.tf         : eks cluster role, auto mode role 구성
    L [v]07_logging.tf     : eks 컨트롤 plane -> 발생 로그 -> cloud watch
    L [*]08_eks.tf         : 쿠버네티스 구성, Auto mode 기반

    L [v]09_security.tf    : 보안그룹
    L [v]10_ecr.tf         : web/was 이미지 저장소, 관리 정책 => ci/cd 연계
    L 11_rds.tf         : mysql, secrets manager
    L 12_output.tf      : 접속정보, 기타 정보 출력 -> 스크립트파일이 사용
    L terraform.tfvars
L k8s                   : 쿠버네티스 구성
    L app.yaml.tpl        : 인프라 구성후 참조할 리소스들 전달하기 위한 용도(템플릿) -> yaml에 전달되어 구성 완료됨

L scripts
    L apply-all.bat
    L apply-all.sh
    L destroy-all.bat
    L destroy-all.sh
    : 스크립트파일(bat|sh)    : 인프라 구성, 이미지 구성등 연계 작업용, 리소스 접속 정보등, 시작 ~> 끝까지 전체 구성 담당
```

# 쿠버네티스 도입 장점
    - 배포 표준화
        - web, was를 도커 이미지로 구성 -> 동일 이미지를 개발/테스트/운영 환경에 배포
        - 컨테이너를 사용함으로서 얻는 잇점
    - 자동 장애 복구
        - Pod가 종료(강제, 장애, 기타등등)되면 => Deployment가 새로운 Pod를 자동 생성 (`상태 유지`라는 관점)
        - Pod 내부에 컨테이너가 존재하므로, 컨테이너를 교체하는것과 같은 맥락
    - 빠른 확장
        - HPA가 트레픽, 자원 사용량 고려 => `Pod를 개수를 조절`
            - AWS 오토 스케일링 그룹의 정책 유사
    - 서비스 연결 단순화(트레픽 이동)
        - web pod 앞에 web service라는 고정 이름으로 접근
            - pod가 생성, 삭제 -> ip가 변경되더라고 web service다 앞에서 커버하여 전달
            - 오직, 대표 IP로만 접근 -> 하부는 알아서 처리(전달됨)
    - 무중단 업데이트
        - pod의 수가 항상 유지 -> 무중단
        - 업데이트 이휴, 교체 이슈 -> 무중단 구현
            - 업데이트 => 순차 교체를 진행
    - 고가용성
        - Pod가 여러개(분산) Node안에서 n개의 pod 존재가능, node가 m개 가능, multai az 구성
    - 선언형 관리
        - 서버에 직접 접속하여 관리 x
        - yaml(쿠버네티스 구성), tf(인프라구성)으로 원하는 상태(state)을 구성
        - 동적으로 세팅되는 값들이 필요하면 => 템플릿(tpl)을 사용하여 데이터 전달
    - ci/cd 연계
        - Github action, ECR, ArgoCD등 연계
        - 이미지 빌드, 배포등 전자동화 가능
    - 서비스 확장
        - web/was, db 1차 구성 => ci/cd 연계 => 모니터링기능 추가 : 동일한 방식으로 관리됨

# 절차
```
1. kubectl 설치 > C:\terraform\kubectl.exe (path 자동 설정됨)
```
    # 윈도우
    https://dl.k8s.io/release/v1.37.0/bin/windows/amd64/kubectl.exe
```
    - kubernetes control 
    - 클러스터 관리하고, 제어하기 위한 CLI 도구
    - pod/컨터이너 배포, 리소스 생성/삭제, 상태 조회, 로그 확인등 (외부에서 가능)
        ```
            kubectl(로컬PC->rest api 전달됨(https)) -> internet -> alb -> ingress -> api server(컨트롤플레인 소속) -> ...
        ```
    - 현재 스크립트에 명령어에 따른 작업들이 배치되어 있음
    - 큐브컨트롤, 큐브커틀, 쿠베씨티엘
    - k8s (k ubernete(8문자) s) -> 8글자 생략, kube(큐브)
    - 어원 => 조타수/향해사(그리스어)

2. 테라폼을 이용하여서 인프라 구성
3. 쿠버네티스 관련 app.yaml.tpl 작성
```

# 인프라 실행 점검
```
terraform -chdir=./tf-step6/infra init
terraform -chdir=./tf-step6/infra fmt
terraform -chdir=./tf-step6/infra validate
terraform -chdir=./tf-step6/infra plan
```

# iam 추가되는 권한
```
AmazonEKSClusterPolicy
AmazonEKSComputePolicy
AmazonEKSBlockStoragePolicyV2
AmazonEKSLoadBalancingPolicy
AmazonEKSNetworkingPolicy

AmazonEKSWorkerNodeMinimalPolicy
AmazonEC2ContainerRegistryPullOnly
```

# cloudwatch 로그기록
```
"api",               # API 요청
"audit",             # 누가 어떤 작업을 수행했는가 기록
"authenticator",     # AWS IAM 인증 처리        
"controllerManager", # Deployment, ReplicaSet 제어 > pod 수치/증감
"scheduler"          # Pod가 어떤 node에 배치되는가 기록
```

# ECR 저장소 rule (json 형식)
```
{
    # lifecycle 규칙 실행 우선순위
    rulePriority = 1
    # 설명
    description = "최신 이미지 10개만 유지"
    # 선택
    selection = {
        # 태그 존재여부 상관없다. 모든 이미지 대상
        tagStatus = "any"
        # 기준
        countNumber = 10
        # 저장된 이미지 개수가 기준을 초과하면 오래된 이미지를 제외->최신순
        countType = "imageCountMoreThan"
    }
    # 액선
    action = {
        # 오래된 이미지 만료시켜서 삭제
        type = "expire"
    }
}
```

# kubectl을 이용한 연결 정보 
```
# aws, kubectl를 이용하여 정보 획득
output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.main.name}"
}
```


# 실행
- docker desktop 가동
- 스크립트 실행
```
# 윈도우 (ps)
./tf-step6/apply-all-v2_test.bat

# 맥
./tf_step6/apply-all_test.sh
```