# Rollout không gián đoạn

Namespace cka-drills

Deployment web · 1 replica. RollingUpdate với maxSurge 1 và maxUnavailable 0, nhập dạng số. Dùng selector và nhãn mẫu app=web, container app chạy nginx:alpine.
