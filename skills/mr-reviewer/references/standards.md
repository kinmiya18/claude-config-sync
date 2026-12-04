# Tiêu chuẩn dự án

## Điều kiện kết luận

- **Request changes:** có ít nhất một finding Critical đã xác nhận, hoặc Important có ảnh hưởng thật.
- **Approve with nits:** chỉ còn Nit.
- **Approve:** không có finding đã xác nhận.

## Critical

- **Thiếu test:** test cũ bị xóa mà không thay thế, hoặc hành vi phức tạp được thêm vào mà không có unit test hay integration test.
- **Bảo mật:**
  - Bí mật, API key, token hardcode.
  - Phân tích base64 hoặc PEM sai, đặc biệt thiếu xử lý header và footer.
  - Cấu hình SSL/TLS không an toàn.
- **Lỗi logic:** rủi ro null pointer, lỗi lazy-loading, race condition, xử lý đồng thời sai.
- **Breaking change:** thay đổi API hoặc contract làm hỏng tương thích ngược mà không có version hay hướng dẫn migration.

## Important

- Thiếu xử lý lỗi hoặc edge case với null, rỗng, giá trị biên.
- Đường đi mới khác biệt chưa được test. Không đòi test trùng lặp.

## Nit

- Import không dùng, dead code, logic dài dòng, code bị comment.
- Naming không nhất quán.
- Thiếu tài liệu cho API public, chỉ khi dự án có yêu cầu.

## Build

- Dependency SNAPSHOT còn trong nhánh sẵn sàng release (kiểm tra `pom.xml`).

## Quy tắc theo loại file

Các quy tắc riêng theo loại file được thêm vào đây khi cần, ví dụ:

- `pom.xml`: phiên bản dependency, SNAPSHOT.
- `*.properties`: giá trị nhạy cảm không được hardcode.
- `*.java`: xử lý null ở biên public API.

## Điểm tích cực

- Refactor gọn hơn, giảm độ phức tạp thật sự.
- Dùng pattern phù hợp, ví dụ double-checked locking khi có lý do rõ ràng.
- Dọn dẹp kỹ thuật nợ có ý nghĩa.
- Test bao phủ đúng hành vi quan trọng.
