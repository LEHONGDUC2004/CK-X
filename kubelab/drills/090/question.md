# Giữ lịch sử

Namespace cka-drills

CronJob batch. Mỗi ngày 02:30 UTC, lưu 2 lần thành công và 1 lần lỗi. Container task dùng busybox:1.37, command ["echo","done"], restartPolicy Never.
