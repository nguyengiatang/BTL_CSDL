/* ============================================================================
   09_Triggers - CÁC TRIGGER RÀNG BUỘC TOÀN VẸN NGHIỆP VỤ (SQL SERVER / T-SQL)
   Chạy sau: 01_CreateDatabase.sql & 02_InsertSampleData.sql
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

GO

-- 4.Tự động cập nhật hạng thành viên theo điểm tích lũy (BR10)
CREATE OR ALTER TRIGGER dbo.trg_TuDongNangHangThanhVien
ON dbo.KhachHang
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF TRIGGER_NESTLEVEL() > 1 RETURN;

    IF UPDATE(DiemTichLuy)
    BEGIN
        UPDATE kh
        SET kh.HangThanhVien = CASE
            WHEN kh.DiemTichLuy >= 1000 THEN N'KimCuong'
            WHEN kh.DiemTichLuy >= 500  THEN N'Vang'
            WHEN kh.DiemTichLuy >= 100  THEN N'Bac'
            ELSE N'Thuong'
        END
        FROM dbo.KhachHang kh
        INNER JOIN inserted i ON kh.MaKH = i.MaKH;
    END;
END;
GO


GO

PRINT N'Tạo  Triggers thành công!';
GO
