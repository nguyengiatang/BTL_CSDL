/* ============================================================================
   HỆ THỐNG QUẢN LÝ CỬA HÀNG THUỐC - SCRIPT TẠO CƠ SỞ DỮ LIỆU (SQL SERVER / T-SQL)
   Database: QuanLyCuaHangThuoc (12 bảng - 5 phân hệ cho nhóm 5 thành viên)
   Phiên bản: SQL Server 2016+
   Lưu ý: Chạy trực tiếp trên SSMS. Toàn bộ khóa ngoại dùng NO ACTION để tránh
          xóa cứng dữ liệu đã phát sinh giao dịch và tránh lỗi multiple cascade paths.
   ============================================================================ */

-- ============================================================================
-- PHẦN 0: TẠO DATABASE
-- ============================================================================
USE master;
GO

IF DB_ID(N'QuanLyCuaHangThuoc') IS NULL
BEGIN
    CREATE DATABASE [QuanLyCuaHangThuoc];
END
GO

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- PHÂN HỆ 1 (TV 1): NHÂN SỰ & PHÂN QUYỀN (2 BẢNG)
-- ============================================================================

-- 1. Chức vụ
CREATE TABLE dbo.ChucVu (
    MaChucVu  INT IDENTITY(1,1) NOT NULL,
    TenChucVu NVARCHAR(100)     NOT NULL,
    MoTa      NVARCHAR(255)     NULL,
    CONSTRAINT PK_ChucVu PRIMARY KEY (MaChucVu),
    CONSTRAINT UQ_ChucVu_Ten UNIQUE (TenChucVu)
);
GO

-- 2. Nhân viên
CREATE TABLE dbo.NhanVien (
    MaNV        INT IDENTITY(1,1) NOT NULL,
    HoTen       NVARCHAR(150)     NOT NULL,
    GioiTinh    NVARCHAR(10)      NOT NULL,
    NgaySinh    DATE              NOT NULL,
    SDT         VARCHAR(15)       NOT NULL,
    Email       VARCHAR(150)      NOT NULL,
    DiaChi      NVARCHAR(255)     NULL,
    MaChucVu    INT               NOT NULL,
    LuongCoBan  DECIMAL(12, 2)    NOT NULL CONSTRAINT DF_NhanVien_Luong DEFAULT (0),
    NgayVaoLam  DATE              NOT NULL CONSTRAINT DF_NhanVien_NgayVaoLam DEFAULT (CAST(SYSDATETIME() AS DATE)),
    TrangThai   NVARCHAR(20)      NOT NULL CONSTRAINT DF_NhanVien_TrangThai DEFAULT (N'DangLam'),
    TenDangNhap VARCHAR(50)       NOT NULL,
    MatKhau     VARCHAR(255)      NOT NULL,
    CONSTRAINT PK_NhanVien PRIMARY KEY (MaNV),
    CONSTRAINT UQ_NhanVien_SDT UNIQUE (SDT),
    CONSTRAINT UQ_NhanVien_Email UNIQUE (Email),
    CONSTRAINT UQ_NhanVien_TenDangNhap UNIQUE (TenDangNhap),
    CONSTRAINT FK_NhanVien_ChucVu FOREIGN KEY (MaChucVu) REFERENCES dbo.ChucVu(MaChucVu),
    CONSTRAINT CK_NhanVien_GioiTinh CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    CONSTRAINT CK_NhanVien_NgaySinh CHECK (NgaySinh < NgayVaoLam),
    CONSTRAINT CK_NhanVien_Luong CHECK (LuongCoBan >= 0),
    CONSTRAINT CK_NhanVien_TrangThai CHECK (TrangThai IN (N'DangLam', N'NghiViec'))
);
GO

-- ============================================================================
-- PHÂN HỆ 2 (TV 2): DANH MỤC THUỐC & NHÀ CUNG CẤP (3 BẢNG)
-- ============================================================================

-- 3. Danh mục thuốc
CREATE TABLE dbo.DanhMucThuoc (
    MaDanhMuc  INT IDENTITY(1,1) NOT NULL,
    TenDanhMuc NVARCHAR(150)     NOT NULL,
    MoTa       NVARCHAR(500)     NULL,
    CONSTRAINT PK_DanhMucThuoc PRIMARY KEY (MaDanhMuc),
    CONSTRAINT UQ_DanhMucThuoc_Ten UNIQUE (TenDanhMuc)
);
GO

-- 4. Nhà cung cấp
CREATE TABLE dbo.NhaCungCap (
    MaNCC     INT IDENTITY(1,1) NOT NULL,
    TenNCC    NVARCHAR(200)     NOT NULL,
    SDT       VARCHAR(15)       NOT NULL,
    Email     VARCHAR(150)      NULL,
    DiaChi    NVARCHAR(255)     NULL,
    MaSoThue  VARCHAR(20)       NULL,
    TrangThai NVARCHAR(20)      NOT NULL CONSTRAINT DF_NhaCungCap_TrangThai DEFAULT (N'HoatDong'),
    CONSTRAINT PK_NhaCungCap PRIMARY KEY (MaNCC),
    CONSTRAINT CK_NhaCungCap_TrangThai CHECK (TrangThai IN (N'HoatDong', N'NgungHopTac'))
);
GO

-- Filtered Unique Index cho MaSoThue (cho phép nhiều NULL nhưng giá trị khác NULL không trùng)
CREATE UNIQUE NONCLUSTERED INDEX UX_NhaCungCap_MaSoThue
    ON dbo.NhaCungCap (MaSoThue)
    WHERE MaSoThue IS NOT NULL;
GO

-- 5. Thuốc
CREATE TABLE dbo.Thuoc (
    MaThuoc     INT IDENTITY(1,1) NOT NULL,
    MaCode      VARCHAR(50)       NOT NULL,
    TenThuoc    NVARCHAR(200)     NOT NULL,
    HoatChat    NVARCHAR(200)     NULL,
    DonViTinh   NVARCHAR(50)      NOT NULL,
    GiaBan      DECIMAL(12, 2)    NOT NULL,
    SoLuongTon  INT               NOT NULL CONSTRAINT DF_Thuoc_SoLuongTon DEFAULT (0),
    TonToiThieu INT               NOT NULL CONSTRAINT DF_Thuoc_TonToiThieu DEFAULT (10),
    CanKeDon    BIT               NOT NULL CONSTRAINT DF_Thuoc_CanKeDon DEFAULT (0),
    MaDanhMuc   INT               NOT NULL,
    MaNCC       INT               NULL,
    TrangThai   NVARCHAR(20)      NOT NULL CONSTRAINT DF_Thuoc_TrangThai DEFAULT (N'DangBan'),
    CONSTRAINT PK_Thuoc PRIMARY KEY (MaThuoc),
    CONSTRAINT UQ_Thuoc_MaCode UNIQUE (MaCode),
    CONSTRAINT FK_Thuoc_DanhMucThuoc FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMucThuoc(MaDanhMuc),
    CONSTRAINT FK_Thuoc_NhaCungCap FOREIGN KEY (MaNCC) REFERENCES dbo.NhaCungCap(MaNCC),
    CONSTRAINT CK_Thuoc_GiaBan CHECK (GiaBan >= 0),
    CONSTRAINT CK_Thuoc_SoLuongTon CHECK (SoLuongTon >= 0),
    CONSTRAINT CK_Thuoc_TonToiThieu CHECK (TonToiThieu >= 0),
    CONSTRAINT CK_Thuoc_TrangThai CHECK (TrangThai IN (N'DangBan', N'NgungBan'))
);
GO

-- ============================================================================
-- PHÂN HỆ 3 (TV 3): NHẬP KHO & QUẢN LÝ LÔ THUỐC (3 BẢNG)
-- ============================================================================

-- 6. Lô thuốc (Quản lý tồn kho & hạn sử dụng theo từng lô)
CREATE TABLE dbo.LoThuoc (
    MaLo          INT IDENTITY(1,1) NOT NULL,
    SoLo          VARCHAR(50)       NOT NULL,
    MaThuoc       INT               NOT NULL,
    NgaySanXuat   DATE              NOT NULL,
    HanSuDung     DATE              NOT NULL,
    GiaNhap       DECIMAL(12, 2)    NOT NULL,
    SoLuongConLai INT               NOT NULL CONSTRAINT DF_LoThuoc_SoLuongConLai DEFAULT (0),
    CONSTRAINT PK_LoThuoc PRIMARY KEY (MaLo),
    CONSTRAINT UQ_LoThuoc_MaThuoc_SoLo UNIQUE (MaThuoc, SoLo),
    CONSTRAINT FK_LoThuoc_Thuoc FOREIGN KEY (MaThuoc) REFERENCES dbo.Thuoc(MaThuoc),
    CONSTRAINT CK_LoThuoc_HanSuDung CHECK (HanSuDung > NgaySanXuat),
    CONSTRAINT CK_LoThuoc_GiaNhap CHECK (GiaNhap >= 0),
    CONSTRAINT CK_LoThuoc_SoLuongConLai CHECK (SoLuongConLai >= 0)
);
GO

-- 7. Phiếu nhập kho
CREATE TABLE dbo.PhieuNhap (
    MaPN      INT IDENTITY(1,1) NOT NULL,
    NgayNhap  DATETIME          NOT NULL CONSTRAINT DF_PhieuNhap_NgayNhap DEFAULT (GETDATE()),
    MaNCC     INT               NOT NULL,
    MaNV      INT               NOT NULL,
    TongTien  DECIMAL(14, 2)    NOT NULL CONSTRAINT DF_PhieuNhap_TongTien DEFAULT (0),
    TrangThai NVARCHAR(20)      NOT NULL CONSTRAINT DF_PhieuNhap_TrangThai DEFAULT (N'DaNhap'),
    GhiChu    NVARCHAR(500)     NULL,
    CONSTRAINT PK_PhieuNhap PRIMARY KEY (MaPN),
    CONSTRAINT FK_PhieuNhap_NhaCungCap FOREIGN KEY (MaNCC) REFERENCES dbo.NhaCungCap(MaNCC),
    CONSTRAINT FK_PhieuNhap_NhanVien FOREIGN KEY (MaNV) REFERENCES dbo.NhanVien(MaNV),
    CONSTRAINT CK_PhieuNhap_TongTien CHECK (TongTien >= 0),
    CONSTRAINT CK_PhieuNhap_TrangThai CHECK (TrangThai IN (N'ChoDuyet', N'DaNhap', N'DaHuy'))
);
GO

-- 8. Chi tiết phiếu nhập
CREATE TABLE dbo.ChiTietPhieuNhap (
    MaPN        INT            NOT NULL,
    MaLo        INT            NOT NULL,
    SoLuongNhap INT            NOT NULL,
    DonGiaNhap  DECIMAL(12, 2) NOT NULL,
    ThanhTien   AS (CAST(SoLuongNhap * DonGiaNhap AS DECIMAL(14, 2))) PERSISTED,
    CONSTRAINT PK_ChiTietPhieuNhap PRIMARY KEY (MaPN, MaLo),
    CONSTRAINT FK_CTPN_PhieuNhap FOREIGN KEY (MaPN) REFERENCES dbo.PhieuNhap(MaPN),
    CONSTRAINT FK_CTPN_LoThuoc FOREIGN KEY (MaLo) REFERENCES dbo.LoThuoc(MaLo),
    CONSTRAINT CK_CTPN_SoLuong CHECK (SoLuongNhap > 0),
    CONSTRAINT CK_CTPN_DonGia CHECK (DonGiaNhap >= 0)
);
GO

-- ============================================================================
-- PHÂN HỆ 4 (TV 4): KHÁCH HÀNG & KHUYẾN MÃI (2 BẢNG)
-- ============================================================================

-- 9. Khách hàng thành viên
CREATE TABLE dbo.KhachHang (
    MaKH          INT IDENTITY(1,1) NOT NULL,
    HoTen         NVARCHAR(150)     NOT NULL,
    GioiTinh      NVARCHAR(10)      NULL,
    NgaySinh      DATE              NULL,
    SDT           VARCHAR(15)       NOT NULL,
    DiaChi        NVARCHAR(255)     NULL,
    DiemTichLuy   INT               NOT NULL CONSTRAINT DF_KhachHang_Diem DEFAULT (0),
    HangThanhVien NVARCHAR(20)      NOT NULL CONSTRAINT DF_KhachHang_Hang DEFAULT (N'Thuong'),
    NgayDangKy    DATE              NOT NULL CONSTRAINT DF_KhachHang_NgayDK DEFAULT (CAST(SYSDATETIME() AS DATE)),
    CONSTRAINT PK_KhachHang PRIMARY KEY (MaKH),
    CONSTRAINT UQ_KhachHang_SDT UNIQUE (SDT),
    CONSTRAINT CK_KhachHang_GioiTinh CHECK (GioiTinh IS NULL OR GioiTinh IN (N'Nam', N'Nữ', N'Khác')),
    CONSTRAINT CK_KhachHang_Diem CHECK (DiemTichLuy >= 0),
    CONSTRAINT CK_KhachHang_Hang CHECK (HangThanhVien IN (N'Thuong', N'Bac', N'Vang', N'KimCuong'))
);
GO

-- 10. Khuyến mãi / Mã giảm giá
CREATE TABLE dbo.KhuyenMai (
    MaKM         INT IDENTITY(1,1) NOT NULL,
    MaCodeKM     VARCHAR(50)       NOT NULL,
    TenKM        NVARCHAR(200)     NOT NULL,
    PhanTramGiam DECIMAL(5, 2)     NOT NULL,
    GiamToiDa    DECIMAL(12, 2)    NOT NULL CONSTRAINT DF_KM_GiamToiDa DEFAULT (0),
    DonToiThieu  DECIMAL(12, 2)    NOT NULL CONSTRAINT DF_KM_DonToiThieu DEFAULT (0),
    NgayBatDau   DATE              NOT NULL,
    NgayKetThuc  DATE              NOT NULL,
    SoLuongToiDa INT               NOT NULL CONSTRAINT DF_KM_SoLuong DEFAULT (100),
    DaSuDung     INT               NOT NULL CONSTRAINT DF_KM_DaSuDung DEFAULT (0),
    TrangThai    NVARCHAR(20)      NOT NULL CONSTRAINT DF_KM_TrangThai DEFAULT (N'HoatDong'),
    CONSTRAINT PK_KhuyenMai PRIMARY KEY (MaKM),
    CONSTRAINT UQ_KhuyenMai_Code UNIQUE (MaCodeKM),
    CONSTRAINT CK_KM_PhanTram CHECK (PhanTramGiam > 0 AND PhanTramGiam <= 100),
    CONSTRAINT CK_KM_GiamToiDa CHECK (GiamToiDa >= 0),
    CONSTRAINT CK_KM_DonToiThieu CHECK (DonToiThieu >= 0),
    CONSTRAINT CK_KM_Ngay CHECK (NgayKetThuc >= NgayBatDau),
    CONSTRAINT CK_KM_SoLuong CHECK (SoLuongToiDa >= 0 AND DaSuDung >= 0 AND DaSuDung <= SoLuongToiDa),
    CONSTRAINT CK_KM_TrangThai CHECK (TrangThai IN (N'HoatDong', N'TamDung', N'HetHan'))
);
GO

-- ============================================================================
-- PHÂN HỆ 5 (TV 5): BÁN HÀNG & DOANH THU (2 BẢNG)
-- ============================================================================

-- 11. Hóa đơn bán thuốc
CREATE TABLE dbo.HoaDon (
    MaHD         INT IDENTITY(1,1) NOT NULL,
    NgayLap      DATETIME          NOT NULL CONSTRAINT DF_HoaDon_NgayLap DEFAULT (GETDATE()),
    MaNV         INT               NOT NULL,
    MaKH         INT               NULL, -- NULL nếu là khách lẻ
    MaKM         INT               NULL,
    TongTienHang DECIMAL(14, 2)    NOT NULL CONSTRAINT DF_HoaDon_TongTien DEFAULT (0),
    TienGiam     DECIMAL(14, 2)    NOT NULL CONSTRAINT DF_HoaDon_TienGiam DEFAULT (0),
    ThanhTien    DECIMAL(14, 2)    NOT NULL CONSTRAINT DF_HoaDon_ThanhTien DEFAULT (0),
    PhuongThucTT NVARCHAR(20)      NOT NULL CONSTRAINT DF_HoaDon_PTTT DEFAULT (N'TienMat'),
    TrangThai    NVARCHAR(20)      NOT NULL CONSTRAINT DF_HoaDon_TrangThai DEFAULT (N'DaThanhToan'),
    GhiChu       NVARCHAR(500)     NULL,
    CONSTRAINT PK_HoaDon PRIMARY KEY (MaHD),
    CONSTRAINT FK_HoaDon_NhanVien FOREIGN KEY (MaNV) REFERENCES dbo.NhanVien(MaNV),
    CONSTRAINT FK_HoaDon_KhachHang FOREIGN KEY (MaKH) REFERENCES dbo.KhachHang(MaKH),
    CONSTRAINT FK_HoaDon_KhuyenMai FOREIGN KEY (MaKM) REFERENCES dbo.KhuyenMai(MaKM),
    CONSTRAINT CK_HoaDon_Tien CHECK (TongTienHang >= 0 AND TienGiam >= 0 AND TienGiam <= TongTienHang AND ThanhTien >= 0),
    CONSTRAINT CK_HoaDon_PTTT CHECK (PhuongThucTT IN (N'TienMat', N'ChuyenKhoan', N'The')),
    CONSTRAINT CK_HoaDon_TrangThai CHECK (TrangThai IN (N'DaThanhToan', N'DaHuy'))
);
GO

-- 12. Chi tiết hóa đơn (bán theo từng lô để quản lý FEFO & tính lãi gộp chính xác)
CREATE TABLE dbo.ChiTietHoaDon (
    MaHD      INT            NOT NULL,
    MaLo      INT            NOT NULL,
    SoLuong   INT            NOT NULL,
    DonGiaBan DECIMAL(12, 2) NOT NULL,
    ThanhTien AS (CAST(SoLuong * DonGiaBan AS DECIMAL(14, 2))) PERSISTED,
    CONSTRAINT PK_ChiTietHoaDon PRIMARY KEY (MaHD, MaLo),
    CONSTRAINT FK_CTHD_HoaDon FOREIGN KEY (MaHD) REFERENCES dbo.HoaDon(MaHD),
    CONSTRAINT FK_CTHD_LoThuoc FOREIGN KEY (MaLo) REFERENCES dbo.LoThuoc(MaLo),
    CONSTRAINT CK_CTHD_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTHD_DonGia CHECK (DonGiaBan >= 0)
);
GO

-- ============================================================================
-- PHẦN 6: INDEX TỐI ƯU HIỆU NĂNG TRUY VẤN NGHIỆP VỤ
-- ============================================================================

-- Tối ưu tìm lô xuất theo nguyên tắc FEFO (Hạn dùng gần nhất trước)
CREATE NONCLUSTERED INDEX IX_LoThuoc_FEFO
    ON dbo.LoThuoc (MaThuoc, HanSuDung ASC)
    INCLUDE (SoLo, SoLuongConLai, GiaNhap);
GO

-- Tối ưu báo cáo doanh thu theo ngày & trạng thái hóa đơn
CREATE NONCLUSTERED INDEX IX_HoaDon_NgayLap_TrangThai
    ON dbo.HoaDon (NgayLap, TrangThai)
    INCLUDE (MaNV, MaKH, TongTienHang, TienGiam, ThanhTien);
GO

-- Tối ưu thống kê nhập hàng theo ngày & nhà cung cấp
CREATE NONCLUSTERED INDEX IX_PhieuNhap_NgayNhap_TrangThai
    ON dbo.PhieuNhap (NgayNhap, TrangThai)
    INCLUDE (MaNCC, MaNV, TongTien);
GO

-- Tối ưu tra cứu thuốc theo tên & hoạt chất
CREATE NONCLUSTERED INDEX IX_Thuoc_Search
    ON dbo.Thuoc (TenThuoc, HoatChat)
    INCLUDE (MaCode, GiaBan, SoLuongTon, CanKeDon, TrangThai);
GO

PRINT N'Tạo cơ sở dữ liệu QuanLyCuaHangThuoc (12 bảng - 5 phân hệ) thành công!';
GO
