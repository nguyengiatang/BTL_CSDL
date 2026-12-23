/* ============================================================================
   08_Functions - CÁC HÀM NGƯỜI DÙNG ĐỊNH NGHĨA (5 PHÂN HỆ - SQL SERVER / T-SQL)
   Chạy sau: 01_CreateDatabase.sql & 02_InsertSampleData.sql
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

-- 1. Scalar Function: Tính tổng doanh thu của 1 nhân viên trong khoảng ngày
CREATE OR ALTER FUNCTION dbo.fn_TinhDoanhThuNhanVien
(
    @MaNV    INT,
    @TuNgay  DATE,
    @DenNgay DATE
)
RETURNS DECIMAL(14, 2)
AS
BEGIN
    DECLARE @DoanhThu DECIMAL(14, 2);

    SELECT @DoanhThu = ISNULL(SUM(ThanhTien), 0)
    FROM dbo.HoaDon
    WHERE MaNV = @MaNV
      AND TrangThai = N'DaThanhToan'
      AND CAST(NgayLap AS DATE) BETWEEN @TuNgay AND @DenNgay;

    RETURN ISNULL(@DoanhThu, 0);
END;
GO

PRINT N'Tạo Functions thành công!';
GO
