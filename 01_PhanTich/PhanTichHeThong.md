# Phân tích Hệ thống Quản lý Cửa hàng Thuốc (`QuanLyCuaHangThuoc`)

## 1. Mục tiêu hệ thống
- Quản lý tập trung danh mục thuốc (nhóm thuốc, hoạt chất, đơn vị tính, giá bán, tồn tối thiểu, phân loại thuốc kê đơn `CanKeDon`).
- Kiểm soát tồn kho chính xác theo **Lô thuốc (`LoThuoc`) & Hạn sử dụng (`HanSuDung`)**, ưu tiên xuất bán theo nguyên tắc **FEFO (First Expired, First Out)**.
- Quản lý quy trình **Nhập kho – Bán hàng – Hủy hóa đơn hoàn kho – Tích điểm & Khuyến mãi**.
- Cảnh báo sớm lô thuốc **sắp hết hạn (≤ 30 ngày)**, **đã hết hạn còn tồn** và thuốc **dưới định mức tồn tối thiểu**.
- Hỗ trợ báo cáo doanh thu, lợi nhuận gộp theo lô, thống kê nhân viên, khách hàng VIP và phân quyền người dùng trên SQL Server.

## 2. Đối tượng sử dụng
| Đối tượng | Vai trò SQL Server | Quyền hạn cốt lõi |
| :--- | :--- | :--- |
| **Quản trị / Chủ nhà thuốc** | `rl_Admin` | Toàn quyền quản lý nhân sự, chức vụ, khuyến mãi, danh mục gốc, xem báo cáo doanh thu & lợi nhuận. |
| **Dược sĩ bán hàng** | `rl_DuocSi` | Tra cứu thuốc/lô FEFO, quản lý khách hàng, lập hóa đơn bán hàng, áp mã khuyến mãi, hủy hóa đơn. |
| **Quản lý kho / Thủ kho** | `rl_QuanLyKho` | Quản lý nhà cung cấp, cập nhật danh mục thuốc, lập & duyệt phiếu nhập theo lô, theo dõi tồn kho và hạn sử dụng. |
| **Khách hàng** *(dữ liệu)* | *(Không cấp login)* | Lưu thông tin liên hệ, điểm tích lũy, hạng thành viên (`Thuong`, `Bac`, `Vang`, `KimCuong`) và lịch sử mua hàng. |

## 3. Phân chia 5 phân hệ nghiệp vụ (Nhóm 5 thành viên)
1. **Phân hệ 1 – Nhân sự & Phân quyền (TV 1):** Quản lý `ChucVu`, `NhanVien`, kiểm tra điều kiện tuổi lao động, đăng nhập/đổi mật khẩu và thiết lập `LOGIN / USER / ROLE` trên SQL Server.
2. **Phân hệ 2 – Danh mục thuốc & Nhà cung cấp (TV 2):** Quản lý `DanhMucThuoc`, `NhaCungCap`, `Thuoc`, tra cứu thuốc đa điều kiện, cảnh báo tồn tối thiểu và đánh Index tối ưu tìm kiếm.
3. **Phân hệ 3 – Nhập kho & Quản lý Lô thuốc (TV 3):** Quản lý `LoThuoc`, `PhieuNhap`, `ChiTietPhieuNhap`, duyệt phiếu nhập có giao dịch nguyên tử, cập nhật tồn kho và thống kê lô cận hạn/hết hạn.
4. **Phân hệ 4 – Khách hàng & Khuyến mãi (TV 4):** Quản lý `KhachHang`, `KhuyenMai`, tự động nâng hạng thành viên theo điểm tích lũy, kiểm tra điều kiện áp mã và tính tiền giảm giá.
5. **Phân hệ 5 – Bán hàng & Báo cáo doanh thu (TV 5):** Quản lý `HoaDon`, `ChiTietHoaDon`, lập hóa đơn tách lô tự động theo FEFO trong `TRANSACTION`, hủy hóa đơn hoàn kho và thống kê doanh thu/lợi nhuận.

## 4. Quy tắc nghiệp vụ chính (BR01–BR12)
- **BR01:** Mã thuốc (`MaCode`), số điện thoại, email, tên đăng nhập nhân viên, SĐT khách hàng, mã khuyến mãi (`MaCodeKM`), cặp `(MaThuoc, SoLo)` và mã số thuế NCC (khi khác `NULL`) không trùng lặp.
- **BR02:** Nhân viên phải từ **18 tuổi trở lên** tính đến ngày vào làm (`NgayVaoLam`).
- **BR03:** Mọi giá bán, giá nhập, lương cơ bản, số lượng tồn, điểm tích lũy đều không âm (`>= 0`); số lượng nhập/bán trên chi tiết phiếu phải dương (`> 0`).
- **BR04:** Mỗi lô thuốc phải có `HanSuDung > NgaySanXuat`.
- **BR05:** Không bán âm kho (`SoLuongConLai >= 0`, `SoLuongTon >= 0`); không bán lô thuốc đã hết hạn (`HanSuDung <= ngày hiện tại`).
- **BR06:** Xuất bán ưu tiên theo nguyên tắc **FEFO** (lô có `HanSuDung` gần nhất còn tồn được xuất trước).
- **BR07:** Tổng `SoLuongTon` trên bảng `Thuoc` luôn được đồng bộ với tổng `SoLuongConLai` của các lô thuốc còn hạn.
- **BR08:** Khách lẻ không cần tạo tài khoản (`HoaDon.MaKH` có thể `NULL`).
- **BR09:** Mã khuyến mãi chỉ hợp lệ khi đang `HoatDong`, còn trong thời gian hiệu lực (`NgayBatDau <= ngày hiện tại <= NgayKetThuc`), chưa vượt `SoLuongToiDa` và đơn hàng đạt `DonToiThieu`.
- **BR10:** Hạng thành viên của khách hàng tự động nâng theo điểm tích lũy (`< 100`: Thường, `100–499`: Bạc, `500–999`: Vàng, `>= 1000`: Kim Cương).
- **BR11:** Không xóa cứng dữ liệu đã phát sinh giao dịch (khóa ngoại dùng `NO ACTION`, chỉ chuyển `TrangThai` sang ngừng hoạt động/đã hủy).
- **BR12:** Các nghiệp vụ cập nhật nhiều bảng (duyệt phiếu nhập, lập hóa đơn FEFO, hủy hóa đơn hoàn kho) phải thực thi trong `TRANSACTION` (`BEGIN TRAN` / `COMMIT` / `ROLLBACK`).
