# Khởi động chậm

Namespace cka-drills

Deployment web · 1 replica. Cấu hình startupProbe bằng HTTP GET / cổng 80, 30 lần thất bại cách nhau 2 giây. Dùng selector và nhãn mẫu app=web, container app chạy nginx:alpine.
