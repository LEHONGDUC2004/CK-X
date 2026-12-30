# Kiểm tra tiến trình

Namespace cka-drills

Deployment web · 1 replica. Cấu hình livenessProbe bằng TCP cổng 80, chờ ban đầu 10 giây. Dùng selector và nhãn mẫu app=web, container app chạy nginx:alpine.
