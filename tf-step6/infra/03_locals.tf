# ───────────────────────────
# 반복, 상수값들, 조합 문자열등 구성
# ───────────────────────────
locals {
  # 쿠버네티스 > 데이터 플레인 > 클러스터명
  cluster_name  = "${var.project_name}-${var.environment}-ct"
  # 멀티 AZ (가용영역)
  az_keys       = ["a","c"]
  # 퍼블릭 subnet의 az와 cidr 블럭 구성 (반복)
  public_subnets= {
    for index, key in local.az_keys: key => {
        az   = 
        cidr = 
    }
  }
}   