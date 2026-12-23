# Đề cương Báo cáo Bài tập lớn Hệ quản trị CSDL (Nhóm 5 thành viên)

## Bố cục báo cáo
1. **Chương 1: Tổng quan & Phân tích yêu cầu** → lấy nội dung từ `01_PhanTich/PhanTichHeThong.md` (kèm bảng phân công 5 thành viên).
2. **Chương 2: Thiết kế Cơ sở dữ liệu (12 bảng — chuẩn hóa 3NF)** → lấy nội dung từ `02_ThietKe/ThietKeCSDL.md` (kèm ảnh chụp sơ đồ ERD từ `dbdiagram.io` / SSMS Database Diagram và bảng từ điển dữ liệu).
3. **Chương 3: Cài đặt Cơ sở dữ liệu & Dữ liệu mẫu** → trích dẫn `03_Database/01_CreateDatabase.sql` và `04_Data/02_InsertSampleData.sql`.
4. **Chương 4: Khai thác dữ liệu & Lập trình T-SQL**
   - 16 Truy vấn nghiệp vụ (`05_Queries/03_BusinessQueries.sql`)
   - 6 Views (`06_Views/04_Views.sql`)
   - 5 Stored Procedures (`07_StoredProcedures/05_StoredProcedures.sql`)
   - 5 Functions (`08_Functions/06_Functions.sql`)
   - 5 Triggers (`09_Triggers/07_Triggers.sql`)
   - Transactions FEFO (`10_Transactions/08_Transactions_FEFO.sql`)
5. **Chương 5: Phân quyền & Kiểm thử hệ thống** → ảnh chụp kết quả chạy `11_PhanQuyen/09_Security_Roles.sql` và `12_KiemThu/10_TestCases.sql`.
6. **Chương 6: Kết luận & Hướng phát triển** (tích hợp ứng dụng web/desktop, sao lưu phục hồi tự động Backup/Restore, báo cáo BI).

## Checklist phân công bảo vệ (5 thành viên)
- **Thành viên 1:** Trình bày phân hệ Nhân sự (`ChucVu`, `NhanVien`), Trigger kiểm tra tuổi, SP đăng nhập/đổi mật khẩu và toàn bộ phần Phân quyền (`LOGIN/USER/ROLE`, `GRANT/DENY/REVOKE`).
- **Thành viên 2:** Trình bày phân hệ Danh mục thuốc & NCC (`DanhMucThuoc`, `NhaCungCap`, `Thuoc`), View tồn kho, Function giá trị tồn kho, SP tìm kiếm thuốc và Index tối ưu.
- **Thành viên 3:** Trình bày phân hệ Nhập kho & Lô thuốc (`LoThuoc`, `PhieuNhap`, `ChiTietPhieuNhap`), View lô cận hạn/hết hạn, Trigger đồng bộ tồn kho nhập và SP duyệt phiếu nhập có `TRANSACTION`.
- **Thành viên 4:** Trình bày phân hệ Khách hàng & Khuyến mãi (`KhachHang`, `KhuyenMai`), Trigger tự động nâng hạng thành viên, Function kiểm tra/tính tiền giảm KM, View khách hàng VIP và SP cộng/trừ điểm.
- **Thành viên 5:** Trình bày phân hệ Bán hàng & Doanh thu (`HoaDon`, `ChiTietHoaDon`), Trigger chặn bán lô hết hạn/thiếu tồn, Transaction bán hàng tách lô FEFO (`sp_BanThuoc_FEFO`), SP hủy hóa đơn hoàn kho và View báo cáo doanh thu/lợi nhuận.
