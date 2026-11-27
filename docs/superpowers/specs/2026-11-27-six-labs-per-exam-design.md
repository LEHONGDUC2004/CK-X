# Thiết kế: 6 đề cho mỗi kỳ thi CKAD, CKA, CKS

Ngày: 2026-11-27 · Thay cho cách làm ở `2026-11-27-real-exam-checklist-design.md` (mục 2, 5, 7). Checklist C1–C11 trong file đó vẫn là chuẩn chất lượng tối thiểu.

## 1. Mục đích

Sen muốn ít đề hơn nhưng mỗi đề có chất lượng cao nhất có thể, sát đề thi thật hoặc khó hơn. Áp dụng cho CKAD, CKA và CKS.

Hiện có 33 đề cho ba kỳ thi (CKAD 27, CKA 4, CKS 2), chất lượng không đều. Nhiều đề CKAD lặp chủ đề với nhau.

## 2. Sen đã quyết

- **Mỗi kỳ thi 6 đề**, tổng 18 đề.
- **Viết mới theo mẫu**, không chọn lọc rồi vá đề cũ. Ý tưởng câu hay trong đề cũ vẫn được dùng lại.
- **Độ khó:** đề 1–4 ngang đề thật, đề 5–6 khó hơn đề thật.
- **Đề bị bỏ thì xoá khỏi repo**: gỡ khỏi `labs.json` và xoá thư mục. Lịch sử git vẫn giữ, nên khôi phục được. Report cũ không bị ảnh hưởng vì mỗi report có bản câu hỏi riêng.

## 3. Các cách đã cân nhắc

| Cách | Đánh đổi | Kết quả |
|---|---|---|
| **Viết mới 15 đề theo mẫu, giữ 3 đề mẫu** | Chất lượng và độ phủ đều; nhiều công nhất | **Chọn** |
| Chọn đề cũ tốt nhất rồi sửa theo checklist | Ít công; đề dojo và đề upstream mỗi đề một kiểu, phủ chương trình không đều | Loại |
| Rà cả 35 đề theo checklist (thiết kế trước) | Giữ số lượng; không giải quyết việc lặp chủ đề | Thay thế bởi thiết kế này |

## 4. Bộ đề mới

| Kỳ thi | Mẫu (giữ) | Viết mới | Đề khó hơn | Xoá |
|---|---|---|---|---|
| CKAD | ckad-002 (đang viết lại) | ckad-001, 003, 004, 005, 006 | 005, 006 | ckad-007 … ckad-027 |
| CKA | cka-004 (kubeadm v1.35, 3 cluster) | cka-001, 002, 003, 005, 006 | 005, 006 | (không còn đề thừa) |
| CKS | cks-002 (kubeadm v1.35, 3 cluster) | cks-001, 003, 004, 005, 006 | 005, 006 | (không còn đề thừa) |

- Đề viết mới thay nội dung của id cũ cùng số (ckad-001, cka-001…003, cks-001). Như vậy id luôn chạy từ 001 đến 006.
- cka-004 và cks-002 được rà theo checklist C1–C11 và sửa chỗ vi phạm. Không viết lại.
- docker-001 và helm-001 giữ nguyên, nằm ngoài phạm vi này.
- **Tên trong `labs.json`:** `NN · <CAT> Real-Exam Simulation N · [Hard] · ✦ Claude gen`. Đề 5–6 dùng `[Very Hard]`.

## 5. Chuẩn của mỗi đề

Mọi đề đáp ứng checklist C1–C11. Ngoài ra:

**Đề 1–4 (ngang đề thật)**
- 120 phút, 16–19 câu.
- Phủ đủ các mảng của chương trình, đúng tỷ trọng:
  - CKAD: Design & Build 20, Deployment 20, Observability 15, Env/Config/Security 25, Networking 20.
  - CKA: Troubleshooting 30, Cluster Architecture 25, Services & Networking 20, Workloads & Scheduling 15, Storage 10.
  - CKS: Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Microservice Vulnerabilities 20, Supply Chain 20, Runtime Security 20.
- Mỗi câu ghi host và trọng số %, cách hỏi như đề thật.

**Đề 5–6 (khó hơn đề thật)**
- Vẫn 120 phút và đúng tỷ trọng, nhưng 20–22 câu.
- Ít nhất 40% trọng số là câu sửa lỗi nhiều bước: trạng thái dựng sẵn hỏng ở nhiều chỗ, phải tự tìm ra.
- Không gợi ý lệnh. Câu nhiều bước phụ thuộc nhau, như killer.sh.

**Giữa 6 đề của một kỳ thi**
- Mỗi đề kèm một bảng câu theo mẫu ckad-002 mục 5 (host, mảng, %, trạng thái ban đầu, thí sinh phải làm gì, cách chấm).
- Mỗi kỳ thi có một **ma trận phủ**: mỗi kỹ năng của chương trình xuất hiện ít nhất 2 lần trong 6 đề.
- Không có hai câu cùng kịch bản, tức cùng trạng thái ban đầu và cùng yêu cầu.

**Hạ tầng**
- CKAD giữ k3d như ckad-002: có Traefik, local-path, metrics-server, NetworkPolicy được thực thi.
- CKA và CKS dùng kind/kubeadm v1.35 như cka-004/cks-002, vì cần vào node: etcd, kubelet, kubeadm, AppArmor, audit, Falco.
- Câu nào cần thứ hạ tầng không có thì ghi rõ trong bảng câu, không giả lập nửa vời (checklist §6).

## 6. Quy trình

1. **Thiết kế theo họ đề:** một file gồm bảng câu của mọi đề mới trong họ, cộng ma trận phủ. Sen duyệt một lần cho cả họ.
2. **Viết từng đề** theo vòng của ckad-002: chưa làm gì = 0 điểm; đáp án = 100%; lỗi điển hình mất đúng phần điểm; dạng làm khác vẫn đủ điểm; setup chạy lại được.
3. **Test end-to-end từng đề** trên stack: build lại facilitator, tạo exam, chấm khi chưa làm gì (≤2%), áp đáp án (100%).
4. **Commit từng đề** trên nhánh `feat/real-exam-labs`.
5. **Xoá đề cũ của họ** khi đủ 6 đề mới của họ đó. Như vậy lúc nào cũng còn đề để luyện.

## 7. Thứ tự

1. Hoàn thành ckad-002 theo kế hoạch đã duyệt (`docs/superpowers/plans/2026-11-27-ckad-002-real-exam.md`).
2. Họ CKAD: thiết kế 5 đề mới → Sen duyệt → viết và test → xoá ckad-007…027.
3. Họ CKA: rà cka-004 + thiết kế 5 đề mới → Sen duyệt → viết và test.
4. Họ CKS: rà cks-002 + thiết kế 5 đề mới → Sen duyệt → viết và test.

CKAD đi trước vì Sen đang luyện CKAD.

## 8. Ràng buộc

- **Stack chỉ chạy một exam mỗi lúc**, nên test luôn tuần tự.
  - Một đề khoảng 18 câu, mỗi câu thử 4 lần, cộng một lượt end-to-end.
  - Cả chương trình kéo dài nhiều session.
  - Viết đề song song được, test thì không.
- Mỗi lần Terminate xoá cluster đang chạy. Exam tạm dùng để phát triển thì report của nó được chuyển sang `CK-X-backups/…/dev-runs/`.
- Ghi nhớ về đặt tên lab (`ckx-lab-naming`) phải cập nhật sau khi xoá đề, vì danh sách đề dojo/upstream trong đó sẽ không còn đúng.

## 9. Để người làm tự quyết

- Kịch bản và tên cụ thể của từng câu, miễn là đúng chuẩn mục 5.
- Câu cũ nào đáng lấy ý tưởng.
- Cách chia câu theo server trong mỗi đề (mỗi server 5–8 câu, xen kẽ).
