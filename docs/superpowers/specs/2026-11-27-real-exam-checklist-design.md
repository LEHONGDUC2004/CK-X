# Thiết kế: sửa 35 bộ đề CK-X theo checklist đề thật

> **Cách làm (mục 2, 5, 7) đã được thay bằng `2026-11-27-six-labs-per-exam-design.md`.** Checklist C1–C11 (mục 3) vẫn là chuẩn chất lượng tối thiểu cho mọi đề.

Ngày: 2026-11-27 · Phạm vi: mọi lab trong `facilitator/assets/exams/labs.json` (35 lab, 631 câu)

## 1. Mục đích

Điểm luyện ở bất kỳ bộ nào cũng phải dự báo được điểm thi thật (CKAD/CKA/CKS). Bài ckad-002 cho thấy điểm có thể sai lệch vì những lý do sau:
- Đề mơ hồ.
- Yêu cầu tự mâu thuẫn.
- Script chấm chỉ nhận một dạng làm đúng.
- Có điểm cho không.
- Câu phụ thuộc internet.

Những lỗi này nằm ở cách viết đề và cách chấm, không nằm ở chủ đề.

## 2. Cách làm (Sen chọn: sửa theo checklist)

| Cách | Đánh đổi | Kết quả |
|---|---|---|
| **Rà mọi bộ theo checklist (mục 3) và sửa chỗ vi phạm.** Mỗi bộ giữ chủ đề riêng. Chỉ viết lại hẳn các bộ lệch xa đề thật | Sửa đúng thứ làm điểm sai lệch, công sức tỷ lệ với lỗi | **Chọn** |
| Viết lại cả 631 câu thành bài mô phỏng đầy đủ | Sát nhất, nhưng 27 bộ CKAD lặp chủ đề rất nhiều, công gấp nhiều lần | Loại |
| Gộp thành ít bộ hơn (ví dụ CKAD 6, CKA 4, CKS 3) | Ít bộ, chất lượng đều | Loại: mất lượng bài luyện |

**Viết lại hẳn** (lệch xa đề thật: đề tạo-từ-đầu, thời lượng hoặc số câu không giống kỳ thi):
- ckad-002: thiết kế riêng ở `2026-11-27-ckad-002-real-exam-design.md`, làm mẫu.
- ckad-001.
- cka-001 (10 câu, 60 phút, Easy).
- cka-002.
- cks-001 (single-server).

Mỗi bộ viết lại phủ curriculum hiện hành của kỳ thi tương ứng, đúng tỷ trọng:
- **CKAD:** Design & Build 20, Deployment 20, Observability 15, Env/Config/Security 25, Networking 20.
- **CKA:** Troubleshooting 30, Cluster Architecture 25, Services & Networking 20, Workloads & Scheduling 15, Storage 10.
- **CKS:** Cluster Setup 15, Cluster Hardening 15, System Hardening 10, Microservice Vulnerabilities 20, Supply Chain 20, Runtime Security 20.

**Chỉ sửa theo checklist:** ckad-003…027, cka-003, cka-004, cks-002, docker-001, helm-001.
- docker và helm không có kỳ thi thật, nên không áp C1 và C10.
- ckad-027 là bài drill 60 phút và vẫn giữ là drill.

## 3. Checklist

| # | Tiêu chí | Cách kiểm |
|---|---|---|
| C1 | Mỗi câu ghi host `ssh <server>` (với lab nhiều server). Không ghi `Task weight` (đề thật bỏ trọng số từ 2024). Điểm vẫn tính từ tổng weightage các check của câu; `totalMarks` bằng tổng thật | script so `totalMarks` với tổng weightage; đọc đề |
| C2 | Mọi tên đều nêu rõ: tài nguyên, container, namespace, file, port, label | đọc đề; check không được đòi tên mà đề không nêu |
| C3 | Làm đúng y đề thì ra trạng thái chạy được. Ngoại lệ: câu mà đề bảo chẩn đoán lỗi | chạy lời giải tham chiếu, mọi pod liên quan Ready |
| C4 | Không có điểm cho không: chấm khi chưa làm gì tối đa 2% (chỉ check "tài nguyên dựng sẵn vẫn còn") | chấm bài vừa tạo |
| C5 | Nhận mọi cách làm hợp lệ: chấm kết quả hoặc spec đã chuẩn hoá, không grep một dạng YAML. Ví dụ: preStop `sleep`/`exec`; env `valueFrom`/`envFrom` khi đề không chỉ định; securityContext ở pod/container; sidecar thường/native | đọc script chấm; thử dạng thay thế |
| C6 | Chấm trạng thái chạy khi đề ngụ ý phải chạy: Ready, rollout xong, endpoints, kết nối thật | đọc script chấm |
| C7 | Trong giờ thi không cần internet, trừ kéo image: repo/URL/chart có sẵn trong lab hoặc ghi trong đề | đọc đề và setup |
| C8 | Có tài nguyên dựng sẵn để sửa, hoặc file ở `/opt/course/<n>/`, ở những câu mà đề thật cũng làm vậy. Không ép mọi câu | đọc đề |
| C9 | Namespace do setup tạo; bỏ câu "Ensure the namespace exists" và bỏ check chấm điểm việc tạo namespace (vì sẽ thành điểm cho không) | đọc đề và check |
| C10 | Bộ viết lại phủ curriculum đúng tỷ trọng (mục 2); bộ khác giữ chủ đề | bảng chủ đề trong thiết kế của bộ |
| C11 | Đề tiếng Anh, giọng đề thật; `answers.md` có lời giải đạt 100% và một dòng "bẫy thường gặp" mỗi câu | chạy lời giải |

## 4. Quy trình mỗi bộ

1. Rà theo checklist: ghi danh sách vi phạm theo câu.
2. Sửa đề, setup, check, đáp án.
3. Test end-to-end trên stack local:
   - Tạo exam và chờ READY.
   - Chấm khi chưa làm gì: tối đa 2%.
   - Áp đáp án rồi chấm lại: 100%.
   - Với C5: thử ít nhất một dạng làm thay thế.
4. Commit theo từng họ đề (CKAD, CKA, CKS, docker+helm) trên nhánh riêng.

## 5. Thứ tự

1. ckad-002 (mẫu).
2. ckad-001.
3. ckad-003…027.
4. cka-001, cka-002 (viết lại).
5. cka-003, cka-004.
6. cks-001 (viết lại).
7. cks-002.
8. docker-001, helm-001.

## 6. Ràng buộc

- Stack chỉ chạy một exam mỗi lúc, nên test phải tuần tự, khoảng 10–15 phút mỗi bộ (6–9 giờ cho cả 35 bộ).
  - Viết đề có thể chia song song theo họ đề (mỗi họ một session/worktree).
  - `labs.json` dùng chung nên sửa ở bước cuối mỗi họ.
- Muốn đổi assets có hiệu lực phải build lại facilitator.
- Mỗi lần Terminate xoá cluster đang chạy. Bài `6fa77271` phải được Terminate (Sen đồng ý) **trước** lần build đầu tiên, để report của nó lưu đúng đề cũ.
- Lab CKA/CKS có quyền vào node (cka-004, cks-002) chạy trên kind/kubeadm. Câu nào cần hạ tầng mà lab không có thì ghi rõ trong thiết kế của bộ đó, không giả lập nửa vời.

## 7. Để người làm tự quyết

- Câu cụ thể nào cần dựng sẵn trạng thái (C8).
- Cách viết lại từng câu vi phạm C2–C7.
- Chi tiết thiết kế của từng bộ viết lại: mỗi bộ có một file thiết kế ngắn theo mẫu của ckad-002, đưa Sen duyệt trước khi viết.
