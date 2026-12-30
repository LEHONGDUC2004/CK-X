# Phân bố theo hostname

Namespace cka-drills

Deployment web · 1 replica. Dùng topologySpreadConstraints cho app=web, hostname, maxSkew 1, ScheduleAnyway. Dùng selector và nhãn mẫu app=web, container app chạy nginx:alpine.
