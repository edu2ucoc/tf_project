# ─────────────────────────────────────────────
# Namespace : 리소스 분리 (클러스터 내부에서 각각 앱별로 분리)
# ─────────────────────────────────────────────
apiVersion: v1
kind: Namespace
metadata:
  name: ${APP_NAMESPACE}
---

# ─────────────────────────────────────────────
# IngressClassParams : ALB 상세 옵션
# EKS ALB의 기본 옵션 설정
# ─────────────────────────────────────────────
apiVersion: eks.amazonaws.com/v1
kind: IngressClassParams                          # 쿠버네티스가 생성할 리소스 유형
metadata:
  name: alb                                       # 리소스 이름
spec:
  scheme: internet-facing                         # 인터넷에서 접근 가능한 PUBLIC ALB 구성
---

# ─────────────────────────────────────────────
# IngressClass : 컨트롤러 지정
# Ingress를 AWS ALB와 연결하는 클레스 설정
# ─────────────────────────────────────────────
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: alb
  annotations:
    ingressclass.kubernetes.io/is-default-class: "true"
spec:
  controller: eks.amazonaws.com/alb
  parameters:                                             # IngressClass 리소스는 IngressClassParams 연결(리소스참조)
    apiGroup: eks.amazonaws.com
    kind: IngressClassParams
    name: alb                                             # 참조 대상 이름
---

# ─────────────────────────────────────────────
# Ingress : 외부 요청 전달 규칙 
# 트레픽흐름: 인터넷 <-> ALB <-> Ingress <-> Web Service <-> Web Pod(continer)'s <-> Was Service <-> Was Pod(continer)'s <-> rds
# 외부에서 들어온 요청을 public alb를 통해 Web Service에게 전달
# ─────────────────────────────────────────────
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: public-alb                                # 리소스 최종 이름
  namespace: ${APP_NAMESPACE}                     # 소속되는 이름 공간
spec:
  ingressClassName: alb                           # ingressClassName 지정 => alb => 연결
  rules:                                          # 규칙 -> 트레픽의 통과 (HTTP, 80포트,.)
    - http:                                       # http
        paths:
          - path: /                               # url 경로
            pathType: Prefix                      # 기준 경로를 기준으로 하위 경로까지 매칭
            backend:                              # Ingress 뒤로 어디로 전달
              service:                            # 서비스를 지정
                name: web-service                 # 서비스의 이름이 web-service임
                port:                             # 포트 지정
                  number: 80                      # 80포트
---

# 아래처럼 선언 => 상태로 관리 => 쿠버네티스의 컨트롤 플레인은 이 상태를 유지할려고 한다 => 오케스트레이션이 됨
# ─────────────────────────────────────────────
# Web Service : Pod 접근 및 연결
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Web Deployment : Web Pod 생성, 복구, 배포,..관리
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Web PodDisruptionBudget : 자발적 중단 시 가용성 보호
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Web HorizontalPodAutoscaler : 부하에 따른 Pod 수 조절
# ─────────────────────────────────────────────


# ─────────────────────────────────────────────
# Was Service : Pod 접근 및 연결
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was Deployment : Was Pod 생성, 복구, 배포,..관리
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was PodDisruptionBudget : 자발적 중단 시 가용성 보호
# ─────────────────────────────────────────────

# ─────────────────────────────────────────────
# Was HorizontalPodAutoscaler : 부하에 따른 Pod 수 조절
# ─────────────────────────────────────────────