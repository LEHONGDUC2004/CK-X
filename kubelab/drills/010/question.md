# Native sidecar

Namespace cka-drills

Tạo Pod web với app dùng nginx:alpine. Thêm sidecar tên audit dùng busybox:1.37, command sleep 3600. Dùng init container khởi động lại liên tục.
