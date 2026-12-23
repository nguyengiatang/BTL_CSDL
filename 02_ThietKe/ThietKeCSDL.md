# Thiết kế Cơ sở dữ liệu SQL Server (`QuanLyCuaHangThuoc`)

Tổng cộng **12 bảng**, chuẩn hóa đến **3NF**, phân chia cân đối thành **5 phân hệ cho nhóm 5 thành viên**.

## 1. Phân nhóm 12 bảng theo 5 phân hệ
- **Phân hệ 1 – Nhân sự & Phân quyền (2 bảng):** `ChucVu`, `NhanVien`
- **Phân hệ 2 – Danh mục thuốc & Nhà cung cấp (3 bảng):** `DanhMucThuoc`, `NhaCungCap`, `Thuoc`
- **Phân hệ 3 – Nhập kho & Quản lý Lô thuốc (3 bảng):** `LoThuoc`, `PhieuNhap`, `ChiTietPhieuNhap`
- **Phân hệ 4 – Khách hàng & Khuyến mãi (2 bảng):** `KhachHang`, `KhuyenMai`
- **Phân hệ 5 – Bán hàng & Báo cáo doanh thu (2 bảng):** `HoaDon`, `ChiTietHoaDon`

> Chi tiết kiểu dữ liệu, ràng buộc `CHECK`, `UNIQUE`, Filtered Unique Index và Non-clustered Index nằm trong [01_CreateDatabase.sql](../03_Database/01_CreateDatabase.sql).

## 2. Sơ đồ ERD (Mermaid)

```mermaid
erDiagram
    ChucVu ||--o{ NhanVien : "phan_cong"

    DanhMucThuoc ||--o{ Thuoc : "phan_loai"
    NhaCungCap ||--o{ Thuoc : "cung_cap_mac_dinh"
    Thuoc ||--o{ LoThuoc : "gom_cac_lo"

    NhaCungCap ||--o{ PhieuNhap : "cung_cap"
    NhanVien ||--o{ PhieuNhap : "lap_phieu"
    PhieuNhap ||--|{ ChiTietPhieuNhap : "co_chi_tiet"
    LoThuoc ||--o{ ChiTietPhieuNhap : "nhap_vao_lo"

    NhanVien ||--o{ HoaDon : "ban_hang"
    KhachHang ||--o{ HoaDon : "mua_hang"
    KhuyenMai ||--o{ HoaDon : "ap_dung"
    HoaDon ||--|{ ChiTietHoaDon : "co_chi_tiet"
    LoThuoc ||--o{ ChiTietHoaDon : "xuat_ban_FEFO"
```

## 3. Mã DBML (dán trực tiếp vào `dbdiagram.io`)

```dbml
Table ChucVu {
  MaChucVu int [pk, increment]
  TenChucVu nvarchar(100) [not null, unique]
  MoTa nvarchar(255) [null]
}

Table NhanVien {
  MaNV int [pk, increment]
  HoTen nvarchar(150) [not null]
  GioiTinh nvarchar(10) [not null]
  NgaySinh date [not null]
  SDT varchar(15) [not null, unique]
  Email varchar(150) [not null, unique]
  DiaChi nvarchar(255) [null]
  MaChucVu int [not null]
  LuongCoBan decimal(12,2) [not null, default: 0]
  NgayVaoLam date [not null]
  TrangThai nvarchar(20) [not null, default: 'DangLam']
  TenDangNhap varchar(50) [not null, unique]
  MatKhau varchar(255) [not null]
}

Table DanhMucThuoc {
  MaDanhMuc int [pk, increment]
  TenDanhMuc nvarchar(150) [not null, unique]
  MoTa nvarchar(500) [null]
}

Table NhaCungCap {
  MaNCC int [pk, increment]
  TenNCC nvarchar(200) [not null]
  SDT varchar(15) [not null]
  Email varchar(150) [null]
  DiaChi nvarchar(255) [null]
  MaSoThue varchar(20) [null]
  TrangThai nvarchar(20) [not null, default: 'HoatDong']
}

Table Thuoc {
  MaThuoc int [pk, increment]
  MaCode varchar(50) [not null, unique]
  TenThuoc nvarchar(200) [not null]
  HoatChat nvarchar(200) [null]
  DonViTinh nvarchar(50) [not null]
  GiaBan decimal(12,2) [not null]
  SoLuongTon int [not null, default: 0]
  TonToiThieu int [not null, default: 10]
  CanKeDon bit [not null, default: 0]
  MaDanhMuc int [not null]
  MaNCC int [null]
  TrangThai nvarchar(20) [not null, default: 'DangBan']
}

Table LoThuoc {
  MaLo int [pk, increment]
  SoLo varchar(50) [not null]
  MaThuoc int [not null]
  NgaySanXuat date [not null]
  HanSuDung date [not null]
  GiaNhap decimal(12,2) [not null]
  SoLuongConLai int [not null, default: 0]

  indexes {
    (MaThuoc, SoLo) [unique]
  }
}

Table PhieuNhap {
  MaPN int [pk, increment]
  NgayNhap datetime [not null]
  MaNCC int [not null]
  MaNV int [not null]
  TongTien decimal(14,2) [not null, default: 0]
  TrangThai nvarchar(20) [not null, default: 'DaNhap']
  GhiChu nvarchar(500) [null]
}

Table ChiTietPhieuNhap {
  MaPN int [not null]
  MaLo int [not null]
  SoLuongNhap int [not null]
  DonGiaNhap decimal(12,2) [not null]
  ThanhTien decimal(14,2) [not null]

  indexes {
    (MaPN, MaLo) [pk]
  }
}

Table KhachHang {
  MaKH int [pk, increment]
  HoTen nvarchar(150) [not null]
  GioiTinh nvarchar(10) [null]
  NgaySinh date [null]
  SDT varchar(15) [not null, unique]
  DiaChi nvarchar(255) [null]
  DiemTichLuy int [not null, default: 0]
  HangThanhVien nvarchar(20) [not null, default: 'Thuong']
  NgayDangKy date [not null]
}

Table KhuyenMai {
  MaKM int [pk, increment]
  MaCodeKM varchar(50) [not null, unique]
  TenKM nvarchar(200) [not null]
  PhanTramGiam decimal(5,2) [not null]
  GiamToiDa decimal(12,2) [not null, default: 0]
  DonToiThieu decimal(12,2) [not null, default: 0]
  NgayBatDau date [not null]
  NgayKetThuc date [not null]
  SoLuongToiDa int [not null, default: 100]
  DaSuDung int [not null, default: 0]
  TrangThai nvarchar(20) [not null, default: 'HoatDong']
}

Table HoaDon {
  MaHD int [pk, increment]
  NgayLap datetime [not null]
  MaNV int [not null]
  MaKH int [null]
  MaKM int [null]
  TongTienHang decimal(14,2) [not null, default: 0]
  TienGiam decimal(14,2) [not null, default: 0]
  ThanhTien decimal(14,2) [not null, default: 0]
  PhuongThucTT nvarchar(20) [not null, default: 'TienMat']
  TrangThai nvarchar(20) [not null, default: 'DaThanhToan']
  GhiChu nvarchar(500) [null]
}

Table ChiTietHoaDon {
  MaHD int [not null]
  MaLo int [not null]
  SoLuong int [not null]
  DonGiaBan decimal(12,2) [not null]
  ThanhTien decimal(14,2) [not null]

  indexes {
    (MaHD, MaLo) [pk]
  }
}

Ref: NhanVien.MaChucVu > ChucVu.MaChucVu
Ref: Thuoc.MaDanhMuc > DanhMucThuoc.MaDanhMuc
Ref: Thuoc.MaNCC > NhaCungCap.MaNCC
Ref: LoThuoc.MaThuoc > Thuoc.MaThuoc
Ref: PhieuNhap.MaNCC > NhaCungCap.MaNCC
Ref: PhieuNhap.MaNV > NhanVien.MaNV
Ref: ChiTietPhieuNhap.MaPN > PhieuNhap.MaPN
Ref: ChiTietPhieuNhap.MaLo > LoThuoc.MaLo
Ref: HoaDon.MaNV > NhanVien.MaNV
Ref: HoaDon.MaKH > KhachHang.MaKH
Ref: HoaDon.MaKM > KhuyenMai.MaKM
Ref: ChiTietHoaDon.MaHD > HoaDon.MaHD
Ref: ChiTietHoaDon.MaLo > LoThuoc.MaLo
```

## 4. Đánh giá chuẩn hóa 3NF
- **1NF:** Mọi thuộc tính đều mang giá trị nguyên tử, không có nhóm cột lặp.
- **2NF:** Mọi thuộc tính không khóa trên các bảng có khóa phức hợp (`ChiTietPhieuNhap(MaPN, MaLo)`, `ChiTietHoaDon(MaHD, MaLo)`) đều phụ thuộc đầy đủ vào toàn bộ khóa chính.
- **3NF:** Tách `ChucVu` khỏi `NhanVien`, tách `DanhMucThuoc` và `NhaCungCap` khỏi `Thuoc`, tách `KhachHang` và `KhuyenMai` khỏi `HoaDon`. Bảng `ChiTietPhieuNhap` và `ChiTietHoaDon` chỉ tham chiếu `MaLo` (không lặp `MaThuoc`).
- **Phi chuẩn hóa có kiểm soát:**
  - `DonGiaNhap`, `DonGiaBan` lưu snapshot giá tại thời điểm giao dịch để bảo toàn lịch sử tài chính khi bảng giá thay đổi.
  - `Thuoc.SoLuongTon`, `PhieuNhap.TongTien`, `HoaDon.TongTienHang`, `HoaDon.ThanhTien` giúp tăng tốc báo cáo và được đồng bộ tự động qua Trigger / Stored Procedure.
  - Cột `ThanhTien` trên `ChiTietPhieuNhap` và `ChiTietHoaDon` dùng **Computed Column `PERSISTED`**.
