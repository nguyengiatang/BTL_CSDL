/* ============================================================================
   10_Transactions - GIAO DỊCH CƠ BẢN TRÊN 1 BẢNG (dbo.KhachHang)
   Nghiệp vụ: Chuyển điểm tích lũy giữa 2 khách hàng
   Minh họa: BEGIN TRANSACTION / COMMIT / ROLLBACK, TRY...CATCH, XACT_ABORT
   Kết hợp sẵn:
     - Stored Procedure: dbo.sp_CongDiemKhachHang (05_StoredProcedures.sql)
     - Trigger:          dbo.trg_TuDongNangHangThanhVien (07_Triggers.sql)
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_ChuyenDiemKhachHang
    @MaKHGui  INT,
    @MaKHNhan INT,
    @SoDiem   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @SoDiem <= 0
        THROW 50201, N'Số điểm chuyển phải lớn hơn 0.', 1;

    IF @MaKHGui = @MaKHNhan
        THROW 50202, N'Khách hàng gửi và khách hàng nhận không được trùng nhau.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Kiểm tra khách hàng gửi và số điểm hiện có
        DECLARE @DiemHienTai INT;
        SELECT @DiemHienTai = DiemTichLuy
        FROM dbo.KhachHang WITH (UPDLOCK, HOLDLOCK)
        WHERE MaKH = @MaKHGui;

        IF @DiemHienTai IS NULL
            THROW 50203, N'Không tìm thấy khách hàng gửi điểm.', 1;

        IF @DiemHienTai < @SoDiem
            THROW 50204, N'Khách hàng gửi không đủ điểm để chuyển.', 1;

        -- 2. Trừ điểm của khách hàng gửi (Trigger tự cập nhật lại HangThanhVien)
        UPDATE dbo.KhachHang
        SET DiemTichLuy = DiemTichLuy - @SoDiem
        WHERE MaKH = @MaKHGui;

        -- 3. Cộng điểm cho khách hàng nhận bằng SP sẵn có
        --    (Nếu @MaKHNhan không tồn tại, SP báo lỗi 50106 -> ROLLBACK cả bước 2)
        EXEC dbo.sp_CongDiemKhachHang
            @MaKH     = @MaKHNhan,
            @DiemCong = @SoDiem;

        -- 4. Thành công cả 2 bước -> xác nhận giao dịch
        COMMIT TRANSACTION;
        PRINT N'Chuyển điểm thành công!';
    END TRY
    BEGIN CATCH
        -- Có bất kỳ lỗi nào -> hoàn tác toàn bộ thay đổi trên bảng KhachHang
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

PRINT N'Tạo giao dịch dbo.sp_ChuyenDiemKhachHang thành công!';
GO

/* ============================================================================
   CHẠY THỬ KIỂM CHỨNG (Bôi đen từng đoạn để chạy trên SSMS)
   ============================================================================

-- Xem điểm trước khi chuyển
SELECT MaKH, HoTen, DiemTichLuy, HangThanhVien
FROM dbo.KhachHang
WHERE MaKH IN (2, 3);

-- KỊCH BẢN 1 (COMMIT): Chuyển 50 điểm từ KH 2 (580 điểm) sang KH 3 (80 điểm -> 130 điểm, tự lên hạng Bac)
EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 2, @MaKHNhan = 3, @SoDiem = 50;

SELECT MaKH, HoTen, DiemTichLuy, HangThanhVien
FROM dbo.KhachHang
WHERE MaKH IN (2, 3);

-- KỊCH BẢN 2 (ROLLBACK): Khách nhận không tồn tại (MaKH = 999)
-- -> Bước trừ điểm KH 2 tự động bị ROLLBACK, số điểm KH 2 giữ nguyên
BEGIN TRY
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 2, @MaKHNhan = 999, @SoDiem = 50;
END TRY
BEGIN CATCH
    PRINT N'Đã ROLLBACK! Lỗi: ' + ERROR_MESSAGE();
END CATCH;

SELECT MaKH, HoTen, DiemTichLuy, HangThanhVien
FROM dbo.KhachHang
WHERE MaKH = 2;

-- KỊCH BẢN 3 (ROLLBACK): Không đủ điểm để chuyển
BEGIN TRY
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 3, @MaKHNhan = 2, @SoDiem = 9999;
END TRY
BEGIN CATCH
    PRINT N'Đã ROLLBACK! Lỗi: ' + ERROR_MESSAGE();
END CATCH;
*/
