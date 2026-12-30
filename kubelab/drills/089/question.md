# Dừng lịch

Namespace cka-drills

CronJob batch. Nửa đêm mỗi ngày, tạm dừng lịch. Container task dùng busybox:1.37, command ["echo","done"], restartPolicy Never.
