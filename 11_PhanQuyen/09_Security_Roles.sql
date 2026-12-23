/* ============================================================================
   11_PhanQuyen - HỆ THỐNG PHÂN QUYỀN SQL SERVER (LOGIN, USER, ROLE)
   Phân hệ 1 (TV 1): Gồm 3 vai trò Admin, Dược sĩ (DuocSi), Quản lý kho (QuanLyKho)
   Chạy bằng tài khoản sysadmin (sa / Windows Auth admin) trên SSMS.
   Lưu ý: Chạy sau 01_CreateDatabase.sql, 04_Views.sql, 05_StoredProcedures.sql,
          06_Functions.sql và 08_Transactions_FEFO.sql.
   ============================================================================ */

-- ============================================================================
-- PHẦN 1: TẠO SERVER-LEVEL LOGIN (trên database master)
-- ============================================================================
USE master;
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'lg_thuoc_admin')
    CREATE LOGIN lg_thuoc_admin WITH PASSWORD = N'Thuoc@Admin2026!', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'lg_thuoc_duocsi')
    CREATE LOGIN lg_thuoc_duocsi WITH PASSWORD = N'Thuoc@Ds2026!', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'lg_thuoc_kho')
    CREATE LOGIN lg_thuoc_kho WITH PASSWORD = N'Thuoc@Kho2026!', CHECK_POLICY = ON, CHECK_EXPIRATION = OFF;
GO

-- ============================================================================
-- PHẦN 2: TẠO DATABASE USER & DATABASE ROLE (trên QuanLyCuaHangThuoc)
-- ============================================================================
USE [QuanLyCuaHangThuoc];
GO

IF DATABASE_PRINCIPAL_ID('usr_thuoc_admin') IS NULL
    CREATE USER usr_thuoc_admin FOR LOGIN lg_thuoc_admin;

IF DATABASE_PRINCIPAL_ID('usr_thuoc_duocsi') IS NULL
    CREATE USER usr_thuoc_duocsi FOR LOGIN lg_thuoc_duocsi;

IF DATABASE_PRINCIPAL_ID('usr_thuoc_kho') IS NULL
    CREATE USER usr_thuoc_kho FOR LOGIN lg_thuoc_kho;
GO

IF DATABASE_PRINCIPAL_ID('rl_Admin') IS NULL      CREATE ROLE rl_Admin;
IF DATABASE_PRINCIPAL_ID('rl_DuocSi') IS NULL     CREATE ROLE rl_DuocSi;
IF DATABASE_PRINCIPAL_ID('rl_QuanLyKho') IS NULL  CREATE ROLE rl_QuanLyKho;
GO

IF IS_ROLEMEMBER('rl_Admin', 'usr_thuoc_admin') = 0
    ALTER ROLE rl_Admin ADD MEMBER usr_thuoc_admin;

IF IS_ROLEMEMBER('rl_DuocSi', 'usr_thuoc_duocsi') = 0
    ALTER ROLE rl_DuocSi ADD MEMBER usr_thuoc_duocsi;

IF IS_ROLEMEMBER('rl_QuanLyKho', 'usr_thuoc_kho') = 0
    ALTER ROLE rl_QuanLyKho ADD MEMBER usr_thuoc_kho;
GO

-- ============================================================================
-- PHẦN 3: PHÂN QUYỀN BẰNG GRANT, DENY, REVOKE
-- ============================================================================

-- 3.1. Vai trò Admin (Quản lý): Toàn quyền trên schema dbo (chặn xóa cứng hóa đơn)
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::dbo TO rl_Admin;
DENY DELETE ON dbo.HoaDon TO rl_Admin; -- Bảo vệ chứng từ hóa đơn bán hàng (BR11)
GO

-- 3.2. Vai trò DuocSi (Dược sĩ bán hàng)
-- Quyền đọc danh mục thuốc, lô thuốc, nhà cung cấp, khuyến mãi
GRANT SELECT ON dbo.DanhMucThuoc TO rl_DuocSi;
GRANT SELECT ON dbo.NhaCungCap TO rl_DuocSi;
GRANT SELECT ON dbo.Thuoc TO rl_DuocSi;
GRANT SELECT ON dbo.LoThuoc TO rl_DuocSi;
GRANT SELECT ON dbo.KhuyenMai TO rl_DuocSi;

-- Quyền quản lý khách hàng và bán hàng
GRANT SELECT, INSERT, UPDATE ON dbo.KhachHang TO rl_DuocSi;
GRANT SELECT, INSERT, UPDATE ON dbo.HoaDon TO rl_DuocSi;
GRANT SELECT, INSERT ON dbo.ChiTietHoaDon TO rl_DuocSi;

-- Quyền xem Views & chạy SP/Function phục vụ bán hàng
IF OBJECT_ID('dbo.vw_TonKhoKhaDung', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_TonKhoKhaDung TO rl_DuocSi;
IF OBJECT_ID('dbo.vw_LoThuocSapHetHan30Ngay', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_LoThuocSapHetHan30Ngay TO rl_DuocSi;
IF OBJECT_ID('dbo.vw_KhachHangVIP', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_KhachHangVIP TO rl_DuocSi;
IF OBJECT_ID('dbo.sp_TimKiemThuoc', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_TimKiemThuoc TO rl_DuocSi;
IF OBJECT_ID('dbo.sp_CongDiemKhachHang', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_CongDiemKhachHang TO rl_DuocSi;
IF OBJECT_ID('dbo.sp_BanThuoc_FEFO', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_BanThuoc_FEFO TO rl_DuocSi;
IF OBJECT_ID('dbo.sp_HuyHoaDonHoanKho', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_HuyHoaDonHoanKho TO rl_DuocSi;
IF OBJECT_ID('dbo.fn_GetTonKhaDung', 'FN') IS NOT NULL
    GRANT EXECUTE ON dbo.fn_GetTonKhaDung TO rl_DuocSi;
IF OBJECT_ID('dbo.fn_TinhTienGiamKhuyenMai', 'FN') IS NOT NULL
    GRANT EXECUTE ON dbo.fn_TinhTienGiamKhuyenMai TO rl_DuocSi;
IF OBJECT_ID('dbo.fn_GoiYLo_FEFO', 'IF') IS NOT NULL
    GRANT SELECT ON dbo.fn_GoiYLo_FEFO TO rl_DuocSi;

-- Minh họa REVOKE: giả sử từng cấp quyền UPDATE bảng Thuoc rồi thu hồi
GRANT UPDATE ON dbo.Thuoc TO rl_DuocSi;
REVOKE UPDATE ON dbo.Thuoc FROM rl_DuocSi;

-- DENY tuyệt đối các thao tác nhạy cảm
DENY DELETE ON dbo.Thuoc TO rl_DuocSi;
DENY DELETE ON dbo.HoaDon TO rl_DuocSi;
DENY INSERT, UPDATE, DELETE ON dbo.PhieuNhap TO rl_DuocSi;
DENY INSERT, UPDATE, DELETE ON dbo.ChiTietPhieuNhap TO rl_DuocSi;
DENY SELECT ON dbo.NhanVien TO rl_DuocSi; -- Bảo mật thông tin lương & mật khẩu nhân viên
GO

-- 3.3. Vai trò QuanLyKho (Quản lý kho)
-- Quyền xem & cập nhật danh mục thuốc, NCC, lô thuốc và phiếu nhập
GRANT SELECT, INSERT, UPDATE ON dbo.DanhMucThuoc TO rl_QuanLyKho;
GRANT SELECT, INSERT, UPDATE ON dbo.NhaCungCap TO rl_QuanLyKho;
GRANT SELECT, INSERT, UPDATE ON dbo.Thuoc TO rl_QuanLyKho;
GRANT SELECT, INSERT, UPDATE ON dbo.LoThuoc TO rl_QuanLyKho;
GRANT SELECT, INSERT, UPDATE ON dbo.PhieuNhap TO rl_QuanLyKho;
GRANT SELECT, INSERT, UPDATE ON dbo.ChiTietPhieuNhap TO rl_QuanLyKho;

-- Quyền xem Views & chạy SP/Function phục vụ quản lý kho
IF OBJECT_ID('dbo.vw_TonKhoKhaDung', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_TonKhoKhaDung TO rl_QuanLyKho;
IF OBJECT_ID('dbo.vw_LoThuocSapHetHan30Ngay', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_LoThuocSapHetHan30Ngay TO rl_QuanLyKho;
IF OBJECT_ID('dbo.vw_LoThuocDaHetHan', 'V') IS NOT NULL
    GRANT SELECT ON dbo.vw_LoThuocDaHetHan TO rl_QuanLyKho;
IF OBJECT_ID('dbo.sp_TimKiemThuoc', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_TimKiemThuoc TO rl_QuanLyKho;
IF OBJECT_ID('dbo.sp_DuyetPhieuNhap', 'P') IS NOT NULL
    GRANT EXECUTE ON dbo.sp_DuyetPhieuNhap TO rl_QuanLyKho;
IF OBJECT_ID('dbo.fn_GetTonKhaDung', 'FN') IS NOT NULL
    GRANT EXECUTE ON dbo.fn_GetTonKhaDung TO rl_QuanLyKho;
IF OBJECT_ID('dbo.fn_TinhGiaTriTonKhoDanhMuc', 'FN') IS NOT NULL
    GRANT EXECUTE ON dbo.fn_TinhGiaTriTonKhoDanhMuc TO rl_QuanLyKho;

-- DENY quyền bán hàng, xóa dữ liệu kho và xem bảng lương nhân viên
DENY INSERT, UPDATE, DELETE ON dbo.HoaDon TO rl_QuanLyKho;
DENY INSERT, UPDATE, DELETE ON dbo.ChiTietHoaDon TO rl_QuanLyKho;
DENY DELETE ON dbo.LoThuoc TO rl_QuanLyKho;
DENY DELETE ON dbo.PhieuNhap TO rl_QuanLyKho;
DENY SELECT ON dbo.NhanVien TO rl_QuanLyKho;
GO

-- ============================================================================
-- PHẦN 4: KIỂM TRA QUYỀN CỦA TỪNG TÀI KHOẢN (CHẠY TỪ TÀI KHOẢN ADMIN/SA)
-- ============================================================================

-- 4.1. Liệt kê toàn bộ quyền đã cấp/từ chối cho 3 Role
SELECT
    rp.name AS RoleName,
    dp.state_desc AS PermissionState,
    dp.permission_name AS PermissionName,
    OBJECT_SCHEMA_NAME(dp.major_id) AS SchemaName,
    ISNULL(OBJECT_NAME(dp.major_id), N'[SCHEMA]') AS ObjectName
FROM sys.database_permissions dp
INNER JOIN sys.database_principals rp ON dp.grantee_principal_id = rp.principal_id
WHERE rp.name IN ('rl_Admin', 'rl_DuocSi', 'rl_QuanLyKho')
ORDER BY rp.name, dp.state_desc, ObjectName;
GO

-- 4.2. Kiểm thử thực tế dưới quyền DuocSi (Dược sĩ)
EXECUTE AS USER = 'usr_thuoc_duocsi';
    -- Kỳ vọng: THÀNH CÔNG
    SELECT TOP 3 MaCode, TenThuoc, GiaBan FROM dbo.Thuoc;

    -- Kỳ vọng: THẤT BẠI (bị DENY SELECT trên NhanVien)
    BEGIN TRY
        SELECT TOP 1 * FROM dbo.NhanVien;
        PRINT N'[DuocSi] FAIL: Đọc được bảng NhanVien!';
    END TRY
    BEGIN CATCH
        PRINT N'[DuocSi] PASS (bị chặn SELECT NhanVien): ' + ERROR_MESSAGE();
    END CATCH;

    -- Kỳ vọng: THẤT BẠI (bị DENY DELETE trên HoaDon)
    BEGIN TRY
        DELETE FROM dbo.HoaDon WHERE MaHD = 99999;
        PRINT N'[DuocSi] FAIL: Có quyền DELETE HoaDon!';
    END TRY
    BEGIN CATCH
        PRINT N'[DuocSi] PASS (bị chặn DELETE HoaDon): ' + ERROR_MESSAGE();
    END CATCH;
REVERT;
GO

-- 4.3. Kiểm thử thực tế dưới quyền QuanLyKho (Quản lý kho)
EXECUTE AS USER = 'usr_thuoc_kho';
    -- Kỳ vọng: THÀNH CÔNG
    SELECT TOP 3 MaNCC, TenNCC FROM dbo.NhaCungCap;

    -- Kỳ vọng: THẤT BẠI (bị DENY INSERT trên HoaDon)
    BEGIN TRY
        INSERT INTO dbo.HoaDon (MaNV, TongTienHang, TienGiam, ThanhTien, PhuongThucTT)
        VALUES (3, 0, 0, 0, N'TienMat');
        PRINT N'[QuanLyKho] FAIL: Tạo được HoaDon!';
    END TRY
    BEGIN CATCH
        PRINT N'[QuanLyKho] PASS (bị chặn INSERT HoaDon): ' + ERROR_MESSAGE();
    END CATCH;
REVERT;
GO

-- 4.4. Kiểm thử thực tế dưới quyền Admin
EXECUTE AS USER = 'usr_thuoc_admin';
    -- Kỳ vọng: THÀNH CÔNG
    SELECT TOP 3 MaNV, HoTen, TenDangNhap FROM dbo.NhanVien;

    -- Kỳ vọng: THẤT BẠI (bị DENY DELETE trên HoaDon)
    BEGIN TRY
        DELETE FROM dbo.HoaDon WHERE MaHD = 99999;
        PRINT N'[Admin] FAIL: Xóa cứng được HoaDon!';
    END TRY
    BEGIN CATCH
        PRINT N'[Admin] PASS (bị chặn DELETE HoaDon): ' + ERROR_MESSAGE();
    END CATCH;
REVERT;
GO

PRINT N'Thiết lập & kiểm thử phân quyền cho 3 vai trò hoàn tất!';
GO
