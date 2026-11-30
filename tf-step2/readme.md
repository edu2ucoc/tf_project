# 목표
- 테라폼 작성시 사용하는 주요 문법

# 구조
```
/tf-step2
L infra
    L version.tf    : 테라폼 작성시 사용되는 s/w의 버전, 필수
    L provider.tf   : aws 공급자에 대한 정보 기술, 필수
L readme.md         : 설명파일
```

# 실행(인프라 구성 절차)
- 현재위치 + 인프라 구성 파일의 경로에 따라 (-chdir) 옵션 사용할 수 있음
- 초기화
```
# ps
terraform "-chdir=./tf-step2/infra" init
terraform -chdir="C:\Users\Dell 3571\Desktop\workspaces\tf_project\tf-step2\infra" init

# cmd or mac terminal or git bash
terraform -chdir=./tf-step2/infra init
```
