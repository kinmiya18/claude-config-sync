---
name: mr-reviewer
description: Automated code review for GitLab merge requests using glab. Use when asked to review an MR, check an MR, inspect a GitLab merge request URL, fetch diffs, analyze changes against project standards, or post structured MR feedback.
---

# MR Reviewer

Review merge request GitLab bằng `glab` và git. Mặc định chỉ in kết quả review cho người dùng. Chỉ đăng lên MR khi người dùng yêu cầu rõ.

## Quy trình

1. **Xác định MR.** Lấy id và đường dẫn repo. Nếu thiếu, dùng `glab mr list` hoặc ngữ cảnh repo local để tìm MR đang hoạt động.

2. **Lấy thông tin MR.** Chạy `glab mr view <id> -R <repo>` để lấy title, mô tả, sourceBranch và targetBranch.

3. **Đọc ngữ cảnh.** Đọc mô tả MR và comment cũ. Nếu không có spec hay plan, mô tả MR là nguồn duy nhất về mục tiêu. Nếu mô tả trống hoặc quá ngắn để hiểu mục tiêu, ghi rõ điều này trong review. Không tự suy ra yêu cầu từ code.

4. **Fetch nhánh.** Chạy `git fetch origin <targetBranch> <sourceBranch>`.

5. **Lấy diff.** Dùng `git diff origin/<targetBranch>...origin/<sourceBranch>`.
   - Chỉ đánh giá dòng được thêm mới.
   - Dòng bị xóa chỉ dùng làm ngữ cảnh.
   - Không nhận xét code không đổi.
   - Không nhận xét comment, annotation sinh tự động (như `@Generated`) hay metadata.

6. **Finding ban đầu (tùy chọn).** Nếu lệnh `ocr` đã có sẵn và đã cấu hình LLM, chạy:
   ```
   ocr review --audience agent --from origin/<targetBranch> --to origin/<sourceBranch> --background-file <file mô tả MR>
   ```
   - Dùng `-f json` và chuyển hướng ra file. Cờ `--output` không có trong v1.13.
   - Nếu OCR không khả dụng, bỏ bước này và review thủ công.
   - Finding của OCR chỉ là đầu vào. Vẫn phải qua bước kiểm chứng.

7. **Chấm từng file theo năm trục.**
   - **Correctness:** code có đúng với mục tiêu trong mô tả MR không. Xử lý null, rỗng, biên, lỗi.
   - **Security:** input, bí mật trong code, phân quyền, SQL, XSS, dữ liệu ngoài.
   - **Architecture:** đúng pattern có sẵn, ranh giới module, trùng lặp.
   - **Readability:** tên rõ, luồng điều khiển đơn giản, không dead code.
   - **Performance:** N+1, vòng lặp không giới hạn, thao tác đồng bộ không cần thiết.
   - **Test:** có test cho hành vi mới không. Test có bắt được lỗi không. Có thể đảo một điều kiện để kiểm tra.

8. **Kiểm chứng từng finding trước khi báo.**
   - Đối chiếu với caller, guard và test liên quan.
   - Nếu bằng chứng loại trừ được finding, bỏ đi.
   - Nếu chưa đủ bằng chứng để loại, giữ lại.
   - Phân biệt lỗi đã có sẵn trong base với lỗi do change gây ra.

9. **Áp dụng tiêu chí dự án.** Đọc `references/standards.md` và áp dụng các quy tắc riêng của dự án.

10. **Viết review.** Theo định dạng bên dưới.

## Mức độ nghiêm trọng

- 🔴 **Critical:** lỗi logic, lỗ hổng bảo mật, mất dữ liệu, breaking change không có kế hoạch, thiếu test cho hành vi phức tạp.
- 🟡 **Important:** edge case, thiếu xử lý lỗi, rủi ro race hoặc performance có thật.
- 🔵 **Nit:** naming, style. Chỉ viết khi có đề xuất sửa cụ thể.
- ❓ **Question:** câu hỏi thật sự, không phải gợi ý.

## Định dạng comment

Mỗi finding một dòng:

```
<file>:L<dòng>: <nhãn> <vấn đề>. <cách sửa>.
```

Ví dụ:

```
src/main/java/.../PaymentService.java:L42: 🔴 Critical: `user` có thể null sau `findById`. Thêm guard trước khi gọi `.getEmail()`.
```

## Kết luận

Chọn một trong ba:

- **Approve:** không có finding đã xác nhận.
- **Approve with nits:** chỉ còn Nit.
- **Request changes:** còn Critical hoặc Important đã xác nhận.

Không dùng điểm số.

## Điểm tích cực

Luôn có ít nhất một điểm tích cực dựa trên diff thực tế, như refactor gọn hơn, xử lý lỗi tốt, hoặc test bao phủ tốt.

## Quy tắc

- Không bịa lỗi. Không có finding nào là kết quả hợp lệ.
- Không đề xuất test chỉ đổi input của constructor khi test hiện có đã bao phủ hành vi đó.
- Chỉ đề xuất test khi nó kiểm tra một đường đi khác biệt hoặc một edge case.
- Duyệt khi change cải thiện sức khỏe code, không chờ hoàn hảo.
- Viết comment và review bằng tiếng Việt có dấu.
- Không đăng lên GitLab nếu người dùng không yêu cầu. Khi được yêu cầu, dùng `glab mr note <id> -R <repo> -m "<nội dung>"`.
- Không sửa code trừ khi người dùng yêu cầu.

## Tiêu chí dự án

Trước khi chấm điểm hay đăng, đọc `references/standards.md` và áp dụng đầy đủ.
