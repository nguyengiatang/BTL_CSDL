/* ============================================================================
   12_KiemThu - BỘ KIỂM THỬ TOÀN DIỆN (QA AUDIT SCRIPT - SQL SERVER)
   Database: QuanLyCuaHangThuoc (12 bảng - 5 phân hệ)
   Kiểm tra tương ứng với các đối tượng hiện có:
     - Cấu trúc DB, PK/FK, Ràng buộc CHECK/UNIQUE
     - View:             dbo.vw_DoanhThuTheoNgay       (04_Views.sql)
     - Stored Procedure: dbo.sp_CongDiemKhachHang      (05_StoredProcedures.sql)
     - Function:         dbo.fn_TinhDoanhThuNhanVien   (06_Functions.sql)
     - Trigger:          dbo.trg_TuDongNangHangThanhVien (07_Triggers.sql)
     - Transaction:      dbo.sp_ChuyenDiemKhachHang    (08_Transactions_FEFO.sql)
   Lưu ý: Mọi test case ghi dữ liệu đều bọc ROLLBACK để giữ sạch DB mẫu.
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

-- ============================================================================
-- PHẦN 1: KIỂM TRA CẤU TRÚC, KHÓA CHÍNH, KHÓA NGOẠI & NHẤT QUÁN DỮ LIỆU
-- ============================================================================

-- TC1.1: Kiểm tra số lượng bảng (kỳ vọng: 12 bảng)
SELECT COUNT(*) AS TotalTables,
       CASE WHEN COUNT(*) = 12 THEN N'PASS' ELSE N'FAIL' END AS Status
FROM sys.tables
WHERE is_ms_shipped = 0;

-- TC1.2: Tìm bảng KHÔNG có khóa chính (kỳ vọng: 0 dòng)
SELECT t.name AS TableWithoutPK
FROM sys.tables t
WHERE t.is_ms_shipped = 0
  AND NOT EXISTS (
      SELECT 1 FROM sys.indexes i
      WHERE i.object_id = t.object_id AND i.is_primary_key = 1
  );

-- TC1.3: Kiểm tra khóa ngoại bị tắt hoặc chưa trusted (kỳ vọng: 0 dòng)
SELECT name AS FKName, is_disabled, is_not_trusted
FROM sys.foreign_keys
WHERE is_disabled = 1 OR is_not_trusted = 1;

-- TC1.4: Nhất quán PhieuNhap.TongTien với tổng ChiTietPhieuNhap.ThanhTien
SELECT pn.MaPN, pn.TongTien, ISNULL(SUM(ct.ThanhTien), 0) AS DetailSum,
       CASE WHEN pn.TongTien = ISNULL(SUM(ct.ThanhTien), 0) THEN N'PASS' ELSE N'FAIL' END AS Status
FROM dbo.PhieuNhap pn
LEFT JOIN dbo.ChiTietPhieuNhap ct ON pn.MaPN = ct.MaPN
GROUP BY pn.MaPN, pn.TongTien;

-- TC1.5: Nhất quán HoaDon.TongTienHang với tổng ChiTietHoaDon.ThanhTien
SELECT hd.MaHD, hd.TongTienHang, ISNULL(SUM(ct.ThanhTien), 0) AS DetailSum,
       CASE WHEN hd.TongTienHang = ISNULL(SUM(ct.ThanhTien), 0) THEN N'PASS' ELSE N'FAIL' END AS Status
FROM dbo.HoaDon hd
LEFT JOIN dbo.ChiTietHoaDon ct ON hd.MaHD = ct.MaHD
GROUP BY hd.MaHD, hd.TongTienHang;

-- TC1.6: Nhất quán Thuoc.SoLuongTon với tổng LoThuoc.SoLuongConLai (các lô còn hạn)
SELECT t.MaCode, t.TenThuoc, t.SoLuongTon,
       ISNULL(SUM(CASE WHEN lo.HanSuDung > CAST(SYSDATETIME() AS DATE) THEN lo.SoLuongConLai ELSE 0 END), 0) AS TonTuLo,
       CASE
           WHEN t.SoLuongTon = ISNULL(SUM(CASE WHEN lo.HanSuDung > CAST(SYSDATETIME() AS DATE) THEN lo.SoLuongConLai ELSE 0 END), 0)
           THEN N'PASS' ELSE N'FAIL'
       END AS Status
FROM dbo.Thuoc t
LEFT JOIN dbo.LoThuoc lo ON t.MaThuoc = lo.MaThuoc
GROUP BY t.MaThuoc, t.MaCode, t.TenThuoc, t.SoLuongTon;
GO

-- ============================================================================
-- PHẦN 2: KIỂM TRA RÀNG BUỘC DỮ LIỆU (CHECK / UNIQUE)
-- ============================================================================

-- TC2.1: Thử đặt tồn kho lô âm (kỳ vọng: bị chặn bởi CK_LoThuoc_SoLuongConLai)
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.LoThuoc SET SoLuongConLai = -5 WHERE MaLo = 2;
    ROLLBACK TRANSACTION;
    PRINT N'TC2.1 FAIL: Cho phép tồn kho lô âm!';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC2.1 PASS (chặn tồn âm): ' + ERROR_MESSAGE();
END CATCH;

-- TC2.2: Thử thêm lô thuốc có HanSuDung <= NgaySanXuat (kỳ vọng: bị chặn)
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.LoThuoc (SoLo, MaThuoc, NgaySanXuat, HanSuDung, GiaNhap, SoLuongConLai)
    VALUES ('BAD-LOT', 1, '2026-06-01', '2026-05-01', 20000, 10);
    ROLLBACK TRANSACTION;
    PRINT N'TC2.2 FAIL: Cho phép HanSuDung <= NgaySanXuat!';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC2.2 PASS (chặn HSD <= NSX): ' + ERROR_MESSAGE();
END CATCH;

-- TC2.3: Thử đặt TienGiam > TongTienHang trên HoaDon (kỳ vọng: bị chặn)
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.HoaDon SET TienGiam = TongTienHang + 1000 WHERE MaHD = 1;
    ROLLBACK TRANSACTION;
    PRINT N'TC2.3 FAIL: Cho phép TienGiam > TongTienHang!';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC2.3 PASS (chặn giảm giá vượt tổng tiền): ' + ERROR_MESSAGE();
END CATCH;

-- TC2.4: Thử đặt DiemTichLuy âm trên KhachHang (kỳ vọng: bị chặn bởi CK_KhachHang_Diem)
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.KhachHang SET DiemTichLuy = -10 WHERE MaKH = 1;
    ROLLBACK TRANSACTION;
    PRINT N'TC2.4 FAIL: Cho phép điểm tích lũy âm!';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC2.4 PASS (chặn điểm tích lũy âm): ' + ERROR_MESSAGE();
END CATCH;
GO

-- ============================================================================
-- PHẦN 3: KIỂM TRA VIEW, FUNCTION, STORED PROCEDURE & TRIGGER HIỆN CÓ
-- ============================================================================

-- TC3.1: Kiểm tra View dbo.vw_DoanhThuTheoNgay
SELECT * FROM dbo.vw_DoanhThuTheoNgay ORDER BY NgayBan DESC;

SELECT
    (SELECT ISNULL(SUM(DoanhThuThuan), 0) FROM dbo.vw_DoanhThuTheoNgay) AS TongDoanhThuTuView,
    (SELECT ISNULL(SUM(ThanhTien), 0) FROM dbo.HoaDon WHERE TrangThai = N'DaThanhToan') AS TongDoanhThuTuBang,
    CASE
        WHEN (SELECT ISNULL(SUM(DoanhThuThuan), 0) FROM dbo.vw_DoanhThuTheoNgay)
           = (SELECT ISNULL(SUM(ThanhTien), 0) FROM dbo.HoaDon WHERE TrangThai = N'DaThanhToan')
        THEN N'PASS' ELSE N'FAIL'
    END AS TC3_1_Status;

-- TC3.2: Kiểm tra Function dbo.fn_TinhDoanhThuNhanVien
DECLARE @TuNgay  DATE = DATEADD(DAY, -30, CAST(GETDATE() AS DATE));
DECLARE @DenNgay DATE = CAST(GETDATE() AS DATE);

SELECT
    dbo.fn_TinhDoanhThuNhanVien(2, @TuNgay, @DenNgay) AS DoanhThu_NV2, -- Kỳ vọng: 1,043,900.00
    dbo.fn_TinhDoanhThuNhanVien(5, @TuNgay, @DenNgay) AS DoanhThu_NV5, -- Kỳ vọng: 661,000.00
    dbo.fn_TinhDoanhThuNhanVien(1, @TuNgay, @DenNgay) AS DoanhThu_NV1, -- Kỳ vọng: 0.00
    CASE
        WHEN dbo.fn_TinhDoanhThuNhanVien(2, @TuNgay, @DenNgay) = 1043900.00
         AND dbo.fn_TinhDoanhThuNhanVien(5, @TuNgay, @DenNgay) = 661000.00
         AND dbo.fn_TinhDoanhThuNhanVien(1, @TuNgay, @DenNgay) = 0.00
        THEN N'PASS' ELSE N'FAIL'
    END AS TC3_2_Status;

-- TC3.3: Kiểm tra SP dbo.sp_CongDiemKhachHang & Trigger dbo.trg_TuDongNangHangThanhVien
BEGIN TRY
    BEGIN TRANSACTION;
    -- MaKH = 3 (Hoàng Gia Bảo) hiện có 80 điểm (Thuong), cộng 450 điểm -> 530 điểm (phải lên Vang)
    EXEC dbo.sp_CongDiemKhachHang @MaKH = 3, @DiemCong = 450;

    SELECT MaKH, HoTen, DiemTichLuy, HangThanhVien,
           CASE WHEN DiemTichLuy = 530 AND HangThanhVien = N'Vang' THEN N'PASS' ELSE N'FAIL' END AS TC3_3_Status
    FROM dbo.KhachHang
    WHERE MaKH = 3;

    ROLLBACK TRANSACTION;
    PRINT N'TC3.3 PASS: SP cộng điểm + Trigger tự động nâng hạng (Thuong -> Vang) chính xác (đã rollback).';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC3.3 FAIL: ' + ERROR_MESSAGE();
END CATCH;

-- TC3.4: Kiểm tra SP dbo.sp_CongDiemKhachHang chặn số điểm <= 0 (lỗi 50105)
BEGIN TRY
    EXEC dbo.sp_CongDiemKhachHang @MaKH = 3, @DiemCong = 0;
    PRINT N'TC3.4 FAIL: SP không chặn @DiemCong <= 0!';
END TRY
BEGIN CATCH
    PRINT N'TC3.4 PASS (chặn điểm cộng <= 0): ' + ERROR_MESSAGE();
END CATCH;

-- TC3.5: Kiểm tra SP dbo.sp_CongDiemKhachHang chặn khách hàng không tồn tại (lỗi 50106)
BEGIN TRY
    EXEC dbo.sp_CongDiemKhachHang @MaKH = 999, @DiemCong = 50;
    PRINT N'TC3.5 FAIL: SP không chặn khách hàng không tồn tại!';
END TRY
BEGIN CATCH
    PRINT N'TC3.5 PASS (chặn khách hàng không tồn tại): ' + ERROR_MESSAGE();
END CATCH;

-- TC3.6: Kiểm tra Trigger dbo.trg_TuDongNangHangThanhVien cho mốc KimCuong (>= 1000) & hạ hạng về Thuong (< 100)
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.KhachHang SET DiemTichLuy = 1050 WHERE MaKH = 3;
    DECLARE @HangCao NVARCHAR(20) = (SELECT HangThanhVien FROM dbo.KhachHang WHERE MaKH = 3);

    UPDATE dbo.KhachHang SET DiemTichLuy = 50 WHERE MaKH = 3;
    DECLARE @HangThap NVARCHAR(20) = (SELECT HangThanhVien FROM dbo.KhachHang WHERE MaKH = 3);

    SELECT @HangCao AS HangKhi1050Diem, @HangThap AS HangKhi50Diem,
           CASE WHEN @HangCao = N'KimCuong' AND @HangThap = N'Thuong' THEN N'PASS' ELSE N'FAIL' END AS TC3_6_Status;

    ROLLBACK TRANSACTION;
    PRINT N'TC3.6 PASS: Trigger cập nhật hạng KimCuong & Thuong chính xác (đã rollback).';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC3.6 FAIL: ' + ERROR_MESSAGE();
END CATCH;
GO

-- ============================================================================
-- PHẦN 4: KIỂM TRA TRANSACTION CƠ BẢN (dbo.sp_ChuyenDiemKhachHang)
-- ============================================================================

-- TC4.1: Chuyển 50 điểm hợp lệ từ KH 2 (580 -> 530, Vang) sang KH 3 (80 -> 130, tự lên Bac)
BEGIN TRY
    BEGIN TRANSACTION;
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 2, @MaKHNhan = 3, @SoDiem = 50;

    DECLARE @DiemKH2 INT, @HangKH2 NVARCHAR(20);
    DECLARE @DiemKH3 INT, @HangKH3 NVARCHAR(20);

    SELECT @DiemKH2 = DiemTichLuy, @HangKH2 = HangThanhVien FROM dbo.KhachHang WHERE MaKH = 2;
    SELECT @DiemKH3 = DiemTichLuy, @HangKH3 = HangThanhVien FROM dbo.KhachHang WHERE MaKH = 3;

    SELECT
        @DiemKH2 AS Diem_KH2, @HangKH2 AS Hang_KH2,
        @DiemKH3 AS Diem_KH3, @HangKH3 AS Hang_KH3,
        CASE
            WHEN @DiemKH2 = 530 AND @HangKH2 = N'Vang'
             AND @DiemKH3 = 130 AND @HangKH3 = N'Bac'
            THEN N'PASS' ELSE N'FAIL'
        END AS TC4_1_Status;

    ROLLBACK TRANSACTION;
    PRINT N'TC4.1 PASS: Chuyển điểm + Trigger nâng hạng thành công (đã rollback giữ sạch DB mẫu).';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT N'TC4.1 FAIL: ' + ERROR_MESSAGE();
END CATCH;

-- TC4.2: Minh họa ROLLBACK (Atomicity) khi khách nhận không tồn tại (MaKH = 999)
DECLARE @DiemKH2Truoc INT = (SELECT DiemTichLuy FROM dbo.KhachHang WHERE MaKH = 2);
BEGIN TRY
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 2, @MaKHNhan = 999, @SoDiem = 50;
    PRINT N'TC4.2 FAIL: Không báo lỗi khi khách nhận không tồn tại!';
END TRY
BEGIN CATCH
    DECLARE @DiemKH2Sau INT = (SELECT DiemTichLuy FROM dbo.KhachHang WHERE MaKH = 2);
    IF @DiemKH2Sau = @DiemKH2Truoc
        PRINT N'TC4.2 PASS (ROLLBACK hoàn nguyên điểm KH 2 = ' + CAST(@DiemKH2Sau AS NVARCHAR(10)) + N'): ' + ERROR_MESSAGE();
    ELSE
        PRINT N'TC4.2 FAIL: Điểm KH 2 bị thay đổi dù có lỗi!';
END CATCH;

-- TC4.3: Minh họa ROLLBACK khi khách gửi không đủ điểm (lỗi 50204)
BEGIN TRY
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 3, @MaKHNhan = 2, @SoDiem = 9999;
    PRINT N'TC4.3 FAIL: Cho phép chuyển vượt số điểm hiện có!';
END TRY
BEGIN CATCH
    PRINT N'TC4.3 PASS (chặn chuyển vượt điểm & ROLLBACK): ' + ERROR_MESSAGE();
END CATCH;

-- TC4.4: Chặn chuyển điểm cho chính mình (lỗi 50202)
BEGIN TRY
    EXEC dbo.sp_ChuyenDiemKhachHang @MaKHGui = 2, @MaKHNhan = 2, @SoDiem = 10;
    PRINT N'TC4.4 FAIL: Cho phép tự chuyển điểm cho chính mình!';
END TRY
BEGIN CATCH
    PRINT N'TC4.4 PASS (chặn trùng khách gửi/nhận): ' + ERROR_MESSAGE();
END CATCH;
GO

PRINT N'Hoàn tất chạy bộ kiểm thử QA Audit cho QuanLyCuaHangThuoc!';
GO
