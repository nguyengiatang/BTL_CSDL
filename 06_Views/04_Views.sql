/* ============================================================================
   06_Views - CÁC VIEW BÁO CÁO NGHIỆP VỤ (SQL SERVER / T-SQL)
   Chạy sau: 01_CreateDatabase.sql & 02_InsertSampleData.sql
   ============================================================================ */

USE [QuanLyCuaHangThuoc];


GO

-- 5. (TV 5) View báo cáo doanh thu theo ngày
CREATE OR ALTER VIEW dbo.vw_DoanhThuTheoNgay
AS
SELECT
    CAST(NgayLap AS DATE) AS NgayBan,
    COUNT(MaHD) AS SoHoaDon,
    SUM(TongTienHang) AS TongTienHang,
    SUM(TienGiam) AS TongTienGiam,
    SUM(ThanhTien) AS DoanhThuThuan
FROM dbo.HoaDon
WHERE TrangThai = N'DaThanhToan'
GROUP BY CAST(NgayLap AS DATE);
GO


PRINT N'Tạo 1 Views thành công!';
GO
select * from vw_DoanhThuTheoNgay