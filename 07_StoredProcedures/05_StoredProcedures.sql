/* ============================================================================
   07_StoredProcedures - CÁC THỦ TỤC NGHIỆP VỤ (5 PHÂN HỆ - SQL SERVER / T-SQL)
   Chạy sau: 01_CreateDatabase.sql & 02_InsertSampleData.sql
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- 4. (TV 4 - Khách hàng & Khuyến mãi) Cộng điểm tích lũy cho khách hàng
--    (Trigger trg_TuDongNangHangThanhVien sẽ tự động cập nhật HangThanhVien)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_CongDiemKhachHang
    @MaKH     INT,
    @DiemCong INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @DiemCong <= 0
        THROW 50105, N'Số điểm cộng phải lớn hơn 0.', 1;

    IF NOT EXISTS (SELECT 1 FROM dbo.KhachHang WHERE MaKH = @MaKH)
        THROW 50106, N'Không tìm thấy khách hàng.', 1;

    UPDATE dbo.KhachHang
    SET DiemTichLuy = DiemTichLuy + @DiemCong
    WHERE MaKH = @MaKH;
END;
GO

PRINT N'Tạo  Stored Procedures thành công!';
GO
