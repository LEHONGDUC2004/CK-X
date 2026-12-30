# Không chồng lịch

Namespace cka-drills

CronJob batch. Mỗi giờ vào phút 0, cấm chạy chồng. Container task dùng busybox:1.37, command ["echo","done"], restartPolicy Never.
