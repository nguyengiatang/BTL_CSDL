# Hệ thống Quản lý Cửa hàng Thuốc — SQL Server (`QuanLyCuaHangThuoc`)

Bài tập lớn môn **Hệ quản trị Cơ sở dữ liệu (SQL Server / T-SQL)** thiết kế cho nhóm **5 thành viên**, gồm **12 bảng chuẩn hóa 3NF** chia thành **5 phân hệ**.

## Phân công 5 thành viên

| Thành viên | Phân hệ | Bảng phụ trách |
| :--- | :--- | :--- |
| **Thành viên 1** | Nhân sự & Phân quyền | `ChucVu`, `NhanVien` |
| **Thành viên 2** | Danh mục thuốc & Nhà cung cấp | `DanhMucThuoc`, `NhaCungCap`, `Thuoc` |
| **Thành viên 3** | Nhập kho & Quản lý Lô thuốc | `LoThuoc`, `PhieuNhap`, `ChiTietPhieuNhap` |
| **Thành viên 4** | Khách hàng & Khuyến mãi | `KhachHang`, `KhuyenMai` |
| **Thành viên 5** | Bán hàng & Báo cáo doanh thu | `HoaDon`, `ChiTietHoaDon` |

## Cấu trúc thư mục

| Thư mục | Nội dung |
| :--- | :--- |
| `01_PhanTich/` | Phân tích mục tiêu, đối tượng sử dụng, 5 phân hệ nghiệp vụ và quy tắc nghiệp vụ (BR01–BR12). |
| `02_ThietKe/` | Thiết kế 12 bảng chuẩn hóa 3NF, khóa chính/ngoại, ràng buộc, sơ đồ ERD (Mermaid + DBML). |
| `03_Database/` | Script `01_CreateDatabase.sql` tạo database `QuanLyCuaHangThuoc`, 12 bảng, ràng buộc và index. |
| `04_Data/` | Script `02_InsertSampleData.sql` nạp dữ liệu mẫu tiếng Việt (ngày động theo `SYSDATETIME()`). |
| `05_Queries/` | Script `03_BusinessQueries.sql` gồm 16 truy vấn nghiệp vụ chia theo 8 nhóm. |
| `06_Views/` | Script `04_Views.sql` tạo 6 View báo cáo tồn kho, cận hạn, hết hạn, khách hàng VIP và doanh thu/lợi nhuận. |
| `07_StoredProcedures/` | Script `05_StoredProcedures.sql` tạo 5 thủ tục cho 5 phân hệ (tìm kiếm thuốc, duyệt phiếu nhập, đăng nhập/đổi mật khẩu, cộng điểm, hủy hóa đơn hoàn kho). |
| `08_Functions/` | Script `06_Functions.sql` tạo 5 hàm (tồn khả dụng, giá trị tồn theo danh mục, tính tiền giảm khuyến mãi, tính doanh thu nhân viên, gợi ý lô FEFO). |
| `09_Triggers/` | Script `07_Triggers.sql` tạo 5 Trigger toàn vẹn nghiệp vụ (kiểm tra tuổi nhân viên, chặn bán lô hết hạn/không đủ tồn, tự động nâng hạng thành viên, đồng bộ tồn kho khi nhập/bán). |
| `10_Transactions/` | Script `08_Transactions_FEFO.sql` minh họa giao dịch nguyên tử (`BEGIN TRAN` / `COMMIT` / `ROLLBACK`) khi bán hàng tách lô FEFO kèm áp mã khuyến mãi & tích điểm. |
| `11_PhanQuyen/` | Script `09_Security_Roles.sql` tạo LOGIN, USER, ROLE (`rl_Admin`, `rl_DuocSi`, `rl_QuanLyKho`), phân quyền `GRANT`/`DENY`/`REVOKE` và kiểm thử bằng `EXECUTE AS USER`. |
| `12_KiemThu/` | Script `10_TestCases.sql` kiểm thử cấu trúc, ràng buộc, View, Function, SP, Trigger và Transaction FEFO. |
| `13_BaoCao/` | Đề cương và hướng dẫn hoàn thiện báo cáo cho nhóm 5 thành viên. |

## Thứ tự chạy trên SSMS

1. `03_Database/01_CreateDatabase.sql`
2. `04_Data/02_InsertSampleData.sql`
3. `05_Queries/03_BusinessQueries.sql` *(tùy chọn xem kết quả)*
4. `06_Views/04_Views.sql`
5. `07_StoredProcedures/05_StoredProcedures.sql`
6. `08_Functions/06_Functions.sql`
7. `09_Triggers/07_Triggers.sql`
8. `10_Transactions/08_Transactions_FEFO.sql`
9. `11_PhanQuyen/09_Security_Roles.sql`
10. `12_KiemThu/10_TestCases.sql`
