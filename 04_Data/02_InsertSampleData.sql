/* ============================================================================
   HỆ THỐNG QUẢN LÝ CỬA HÀNG THUỐC - SCRIPT NẠP DỮ LIỆU MẪU (SQL SERVER / T-SQL)
   Yêu cầu: Chạy sau file 01_CreateDatabase.sql.
   Lưu ý:
     - Dữ liệu hạn sử dụng (NSX/HSD) và ngày giao dịch dùng ngày động theo
       SYSDATETIME() nên luôn đảm bảo có lô CÒN HẠN, CẬN HẠN và ĐÃ HẾT HẠN.
     - Không INSERT vào cột tính toán ThanhTien (COMPUTED PERSISTED).
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

DECLARE @Today DATE = CAST(SYSDATETIME() AS DATE);

-- ============================================================================
-- 1. ChucVu (4 chức vụ)
-- ============================================================================
INSERT INTO dbo.ChucVu (TenChucVu, MoTa)
VALUES
    (N'Quản lý',          N'Quản trị hệ thống, phân quyền, quản lý nhân sự và xem báo cáo tài chính'),
    (N'Dược sĩ bán hàng', N'Tư vấn sử dụng thuốc, bán hàng tại quầy (Rx/OTC) và chăm sóc khách hàng'),
    (N'Quản lý kho',      N'Quản lý nhà cung cấp, nhập kho theo lô, kiểm soát tồn kho và hạn sử dụng'),
    (N'Thu ngân',         N'Thu tiền, xuất hóa đơn và đối soát phương thức thanh toán cuối ca');

-- ============================================================================
-- 2. NhanVien (5 nhân viên - mật khẩu băm SHA-256 minh họa)
-- ============================================================================
INSERT INTO dbo.NhanVien (HoTen, GioiTinh, NgaySinh, SDT, Email, DiaChi, MaChucVu, LuongCoBan, NgayVaoLam, TrangThai, TenDangNhap, MatKhau)
VALUES
    (N'Nguyễn Minh Quân',  N'Nam', '1988-04-12', '0901112233', 'quan.nm@nhathuoc.vn',  N'12 Nguyễn Trãi, Q.1, TP.HCM',       1, 18000000, '2021-01-15', N'DangLam', 'admin_quan',    CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', N'Admin@123'), 2)),
    (N'Trần Thị Thu Hà',   N'Nữ',  '1995-08-23', '0912223344', 'ha.ttt@nhathuoc.vn',   N'45 Lê Lợi, Q.3, TP.HCM',            2, 12000000, '2022-06-01', N'DangLam', 'ds_thuha',      CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', N'DsHa@123'), 2)),
    (N'Lê Hoàng Phúc',     N'Nam', '1993-11-05', '0923334455', 'phuc.lh@nhathuoc.vn',  N'88 Hai Bà Trưng, Q.1, TP.HCM',      3, 11500000, '2022-09-10', N'DangLam', 'kho_hoangphuc', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', N'KhoPhuc@123'), 2)),
    (N'Phạm Ngọc Lan',     N'Nữ',  '1997-02-19', '0934445566', 'lan.pn@nhathuoc.vn',   N'102 Cách Mạng Tháng 8, Q.3, TP.HCM',3, 10000000, '2023-03-20', N'DangLam', 'kho_ngoclan',   CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', N'KhoLan@123'), 2)),
    (N'Vũ Đức Anh',        N'Nam', '1996-07-30', '0945556677', 'anh.vd@nhathuoc.vn',   N'27 Phan Xích Long, Phú Nhuận',      2, 11000000, '2024-02-01', N'DangLam', 'ds_ducanh',     CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', N'DsAnh@123'), 2));

-- ============================================================================
-- 3. DanhMucThuoc (6 danh mục)
-- ============================================================================
INSERT INTO dbo.DanhMucThuoc (TenDanhMuc, MoTa)
VALUES
    (N'Giảm đau - Hạ sốt',      N'Các loại thuốc giảm đau thông thường và hạ sốt khi cảm cúm'),
    (N'Kháng sinh',             N'Thuốc kháng sinh kê đơn (Rx) điều trị nhiễm khuẩn'),
    (N'Tiêu hóa - Dạ dày',      N'Thuốc hỗ trợ tiêu hóa, trào ngược dạ dày, cầm tiêu chảy'),
    (N'Hô hấp - Trị ho',        N'Thuốc giảm ho, long đờm, thông mũi và điều trị đường hô hấp'),
    (N'Vitamin & Khoáng chất',  N'Bổ sung vi chất dinh dưỡng, tăng sức đề kháng'),
    (N'Tim mạch & Huyết áp',    N'Thuốc kiểm soát huyết áp và dự phòng bệnh lý tim mạch');

-- ============================================================================
-- 4. NhaCungCap (5 nhà cung cấp - 1 NCC có MaSoThue = NULL kiểm chứng Filtered Index)
-- ============================================================================
INSERT INTO dbo.NhaCungCap (TenNCC, SDT, Email, DiaChi, MaSoThue, TrangThai)
VALUES
    (N'Công ty CP Dược Hậu Giang (DHG Pharma)', '02923891433', 'sales@dhgpharma.com.vn',  N'288 Bis Nguyễn Văn Cừ, TP. Cần Thơ',        '1800156801', N'HoatDong'),
    (N'Công ty TNHH Sanofi-Aventis Việt Nam',   '02838298526', 'contact.vn@sanofi.com',   N'Khu Công Nghệ Cao, TP. Thủ Đức, TP.HCM',    '0301234567', N'HoatDong'),
    (N'Công ty CP Traphaco',                    '18006612',    'info@traphaco.com.vn',    N'75 Yên Ninh, Ba Đình, TP. Hà Nội',          '0100108656', N'HoatDong'),
    (N'Công ty CP Dược phẩm Imexpharm',         '02773851941', 'imp@imexpharm.com',       N'Số 4 Đường 30/4, TP. Cao Lãnh, Đồng Tháp',  '1400384433', N'HoatDong'),
    (N'Nhà phân phối Dược phẩm Minh Tâm',       '02839112233', 'minhtam.pharma@gmail.com',N'19 Tô Hiến Thành, Q.10, TP.HCM',            NULL,         N'HoatDong');

-- ============================================================================
-- 5. Thuoc (12 loại thuốc - SoLuongTon khớp tổng SoLuongConLai các lô còn hạn)
-- ============================================================================
INSERT INTO dbo.Thuoc (MaCode, TenThuoc, HoatChat, DonViTinh, GiaBan, SoLuongTon, TonToiThieu, CanKeDon, MaDanhMuc, MaNCC, TrangThai)
VALUES
    ('PARA500',  N'Paracetamol 500mg',             N'Paracetamol',                  N'Hộp',   35000, 125, 20, 0, 1, 1, N'DangBan'), -- 1
    ('PANEXT',   N'Panadol Extra Đỏ',              N'Paracetamol + Caffeine',       N'Hộp',   52000,  80, 15, 0, 1, 2, N'DangBan'), -- 2
    ('AMOX500',  N'Amoxicillin 500mg',             N'Amoxicillin',                  N'Vỉ',    28000,  18, 20, 1, 2, 4, N'DangBan'), -- 3 (Rx, tồn thấp)
    ('AUG1G',    N'Augmentin 1g',                  N'Amoxicillin + Acid Clavulanic',N'Hộp',  185000,  12, 15, 1, 2, 4, N'DangBan'), -- 4 (Rx, tồn thấp)
    ('BERB100',  N'Berberin 100mg',                N'Berberin clorid',              N'Lọ',    18000, 150, 30, 0, 3, 3, N'DangBan'), -- 5
    ('SMECTA3',  N'Smecta 3g',                     N'Diosmectit',                   N'Hộp',  115000,  60, 20, 0, 3, 2, N'DangBan'), -- 6
    ('GAVISD',   N'Gaviscon Dual Action',          N'Natri alginat + Calci carbonat',N'Hộp', 145000,   6, 10, 0, 3, 2, N'DangBan'), -- 7 (tồn thấp)
    ('DECOLF',   N'Decolgen Forte',                N'Paracetamol + Phenylephrin',   N'Vỉ',    15000, 140, 30, 0, 4, 1, N'DangBan'), -- 8
    ('EUGICARD', N'Eugica Đỏ viên nang mềm',       N'Eucalyptol + Tinh dầu tràm',   N'Hộp',   65000,  75, 15, 0, 4, 1, N'DangBan'), -- 9
    ('BEROCCA',  N'Berocca Performance Hương Cam', N'Vitamin nhóm B + Vitamin C',   N'Tuýp',  88000,  50, 15, 0, 5, 2, N'DangBan'), -- 10
    ('SALONP',   N'Salonpas Pain Relief Patch',    N'Methyl salicylat + L-Menthol', N'Gói',   22000,  90, 20, 0, 1, 3, N'DangBan'), -- 11
    ('AMLO5',    N'Amlodipin 5mg',                 N'Amlodipin besilat',            N'Hộp',   45000,  40, 15, 1, 6, 4, N'DangBan'); -- 12 (Rx)

-- ============================================================================
-- 6. LoThuoc (18 lô: còn hạn, cận hạn <= 30 ngày, đã hết hạn và 1 lô chờ duyệt)
-- ============================================================================
INSERT INTO dbo.LoThuoc (SoLo, MaThuoc, NgaySanXuat, HanSuDung, GiaNhap, SoLuongConLai)
VALUES
    -- MaLo 1: CẬN HẠN (+18 ngày) - Paracetamol
    ('PARA-25Z',  1, DATEADD(DAY, -345, @Today), DATEADD(DAY,   18, @Today),  24000,  25),
    -- MaLo 2: CÒN HẠN (+420 ngày) - Paracetamol
    ('PARA-26A',  1, DATEADD(DAY,  -90, @Today), DATEADD(DAY,  420, @Today),  25000, 100),
    -- MaLo 3: CÒN HẠN (+360 ngày) - Panadol Extra
    ('PANE-26A',  2, DATEADD(DAY,  -80, @Today), DATEADD(DAY,  360, @Today),  38000,  80),
    -- MaLo 4: CẬN HẠN (+12 ngày) - Amoxicillin
    ('AMOX-25Z',  3, DATEADD(DAY, -350, @Today), DATEADD(DAY,   12, @Today),  18000,   8),
    -- MaLo 5: CÒN HẠN (+300 ngày) - Amoxicillin
    ('AMOX-26A',  3, DATEADD(DAY,  -60, @Today), DATEADD(DAY,  300, @Today),  19000,  10),
    -- MaLo 6: CẬN HẠN (+20 ngày) - Augmentin
    ('AUGM-25Z',  4, DATEADD(DAY, -340, @Today), DATEADD(DAY,   20, @Today), 140000,  12),
    -- MaLo 7: CÒN HẠN (+500 ngày) - Berberin
    ('BERB-26A',  5, DATEADD(DAY, -100, @Today), DATEADD(DAY,  500, @Today),  11000, 150),
    -- MaLo 8: CÒN HẠN (+380 ngày) - Smecta
    ('SMEC-26A',  6, DATEADD(DAY,  -70, @Today), DATEADD(DAY,  380, @Today),  85000,  60),
    -- MaLo 9: CÒN HẠN (+240 ngày) - Gaviscon
    ('GAVI-26A',  7, DATEADD(DAY,  -90, @Today), DATEADD(DAY,  240, @Today), 110000,   6),
    -- MaLo 10: CÒN HẠN (+400 ngày) - Decolgen
    ('DECO-26A',  8, DATEADD(DAY,  -85, @Today), DATEADD(DAY,  400, @Today),   9000, 140),
    -- MaLo 11: CÒN HẠN (+320 ngày) - Eugica
    ('EUGI-26A',  9, DATEADD(DAY,  -75, @Today), DATEADD(DAY,  320, @Today),  45000,  75),
    -- MaLo 12: CÒN HẠN (+350 ngày) - Berocca
    ('BERO-26A', 10, DATEADD(DAY,  -65, @Today), DATEADD(DAY,  350, @Today),  64000,  50),
    -- MaLo 13: CẬN HẠN (+25 ngày) - Salonpas
    ('SALO-25Z', 11, DATEADD(DAY, -340, @Today), DATEADD(DAY,   25, @Today),  14000,  90),
    -- MaLo 14: CÒN HẠN (+450 ngày) - Amlodipin
    ('AMLO-26A', 12, DATEADD(DAY,  -95, @Today), DATEADD(DAY,  450, @Today),  30000,  40),
    -- MaLo 15: ĐÃ HẾT HẠN (-30 ngày) - Paracetamol
    ('PARA-25X',  1, DATEADD(DAY, -760, @Today), DATEADD(DAY,  -30, @Today),  22000,  15),
    -- MaLo 16: ĐÃ HẾT HẠN (-45 ngày) - Amoxicillin
    ('AMOX-25E',  3, DATEADD(DAY, -775, @Today), DATEADD(DAY,  -45, @Today),  17000,  10),
    -- MaLo 17: ĐÃ HẾT HẠN (-15 ngày) - Augmentin
    ('AUGM-25E',  4, DATEADD(DAY, -745, @Today), DATEADD(DAY,  -15, @Today), 135000,   5),
    -- MaLo 18: Lô mới thuộc phiếu nhập ChoDuyet (MaPN = 5, chưa cộng tồn)
    ('PARA-26D',  1, DATEADD(DAY,  -10, @Today), DATEADD(DAY,  700, @Today),  25000,   0);

-- ============================================================================
-- 7. PhieuNhap (5 phiếu nhập: 4 DaNhap, 1 ChoDuyet để kiểm thử sp_DuyetPhieuNhap)
-- ============================================================================
INSERT INTO dbo.PhieuNhap (NgayNhap, MaNCC, MaNV, TongTien, TrangThai, GhiChu)
VALUES
    (DATEADD(DAY, -30, SYSDATETIME()), 1, 3,  7950000, N'DaNhap',   N'Nhập hàng định kỳ tháng từ DHG Pharma'),
    (DATEADD(DAY, -20, SYSDATETIME()), 2, 3, 14690000, N'DaNhap',   N'Nhập thuốc tiêu hóa & vitamin từ Sanofi'),
    (DATEADD(DAY, -12, SYSDATETIME()), 3, 4,  3160000, N'DaNhap',   N'Nhập hàng đông dược & cao dán từ Traphaco'),
    (DATEADD(DAY,  -6, SYSDATETIME()), 4, 3,  4870000, N'DaNhap',   N'Nhập kháng sinh & tim mạch từ Imexpharm'),
    (DATEADD(DAY,  -1, SYSDATETIME()), 1, 4,  1250000, N'ChoDuyet', N'Phiếu nhập bổ sung Paracetamol chờ thủ kho duyệt');

-- ============================================================================
-- 8. ChiTietPhieuNhap (13 dòng - tổng ThanhTien khớp 100% PhieuNhap.TongTien)
-- ============================================================================
INSERT INTO dbo.ChiTietPhieuNhap (MaPN, MaLo, SoLuongNhap, DonGiaNhap)
VALUES
    -- MaPN 1 (Tổng = 7,950,000)
    (1,  2, 120,  25000),
    (1, 10, 150,   9000),
    (1, 11,  80,  45000),
    -- MaPN 2 (Tổng = 14,690,000)
    (2,  3, 100,  38000),
    (2,  8,  70,  85000),
    (2,  9,  10, 110000),
    (2, 12,  60,  64000),
    -- MaPN 3 (Tổng = 3,160,000)
    (3,  7, 160,  11000),
    (3, 13, 100,  14000),
    -- MaPN 4 (Tổng = 4,870,000)
    (4,  5,  30,  19000),
    (4,  6,  20, 140000),
    (4, 14,  50,  30000),
    -- MaPN 5 (ChoDuyet, Tổng = 1,250,000)
    (5, 18,  50,  25000);

-- ============================================================================
-- 9. KhachHang (8 khách hàng: đủ 4 hạng thành viên, 2 khách chưa mua hàng)
-- ============================================================================
INSERT INTO dbo.KhachHang (HoTen, GioiTinh, NgaySinh, SDT, DiaChi, DiemTichLuy, HangThanhVien, NgayDangKy)
VALUES
    (N'Đặng Văn Hùng',    N'Nam', '1985-03-14', '0981000001', N'15 Võ Văn Tần, Q.3, TP.HCM',       120, N'Bac',      DATEADD(DAY, -180, @Today)),
    (N'Nguyễn Thị Mai',   N'Nữ',  '1990-10-08', '0981000002', N'22 Điện Biên Phủ, Bình Thạnh',     580, N'Vang',     DATEADD(DAY, -240, @Today)),
    (N'Hoàng Gia Bảo',    N'Nam', '1978-06-21', '0981000003', N'77 Nguyễn Đình Chiểu, Q.3, TP.HCM', 80, N'Thuong',   DATEADD(DAY,  -90, @Today)),
    (N'Bùi Thị Lan Anh',  N'Nữ',  '1965-12-02', '0981000004', N'91 Trần Hưng Đạo, Q.5, TP.HCM',   1250, N'KimCuong', DATEADD(DAY, -365, @Today)),
    (N'Phạm Quốc Trung',  N'Nam', '2000-01-17', '0981000005', N'34 Lý Thường Kiệt, Q.10, TP.HCM',   45, N'Thuong',   DATEADD(DAY,  -60, @Today)),
    (N'Trịnh Mỹ Duyên',   N'Nữ',  '1994-09-29', '0981000006', N'56 Sư Vạn Hạnh, Q.10, TP.HCM',     210, N'Bac',      DATEADD(DAY, -120, @Today)),
    (N'Lê Văn Khải',      N'Nam', '1992-05-11', '0981000007', N'108 Cộng Hòa, Tân Bình, TP.HCM',     0, N'Thuong',   DATEADD(DAY,  -15, @Today)),
    (N'Ngô Thị Hồng',     N'Nữ',  '1989-11-25', '0981000008', N'64 Nguyễn Oanh, Gò Vấp, TP.HCM',    15, N'Thuong',   DATEADD(DAY,  -10, @Today));

-- ============================================================================
-- 10. KhuyenMai (4 chương trình khuyến mãi)
-- ============================================================================
INSERT INTO dbo.KhuyenMai (MaCodeKM, TenKM, PhanTramGiam, GiamToiDa, DonToiThieu, NgayBatDau, NgayKetThuc, SoLuongToiDa, DaSuDung, TrangThai)
VALUES
    ('GIAM10',  N'Giảm 10% cho đơn từ 150.000đ',           10.00,  50000, 150000, DATEADD(DAY, -15, @Today), DATEADD(DAY,  45, @Today), 100, 2, N'HoatDong'),
    ('VIP15',   N'Ưu đãi thành viên 15% đơn từ 300.000đ',  15.00, 100000, 300000, DATEADD(DAY, -10, @Today), DATEADD(DAY,  60, @Today),  50, 1, N'HoatDong'),
    ('TET2025', N'Khuyến mãi đầu năm (đã hết hạn)',        12.00,  80000, 200000, DATEADD(DAY, -90, @Today), DATEADD(DAY, -30, @Today), 200, 45, N'HetHan'),
    ('FLASH20', N'Flash Sale tạm ngưng',                   20.00, 100000, 250000, DATEADD(DAY,  -5, @Today), DATEADD(DAY,  15, @Today),  30, 0, N'TamDung');

-- ============================================================================
-- 11. HoaDon (8 hóa đơn: thành viên, khách lẻ, áp mã KM, bán tách lô FEFO)
-- ============================================================================
INSERT INTO dbo.HoaDon (NgayLap, MaNV, MaKH, MaKM, TongTienHang, TienGiam, ThanhTien, PhuongThucTT, TrangThai, GhiChu)
VALUES
    (DATEADD(DAY,  -7, SYSDATETIME()), 2,    1, NULL, 158000,     0, 158000, N'TienMat',     N'DaThanhToan', N'Uống sau ăn no'),
    (DATEADD(DAY,  -6, SYSDATETIME()), 2,    2,    1, 426000, 42600, 383400, N'ChuyenKhoan', N'DaThanhToan', N'Đơn thuốc kháng sinh kê đơn (Rx)'),
    (DATEADD(DAY,  -5, SYSDATETIME()), 5, NULL, NULL, 148000,     0, 148000, N'TienMat',     N'DaThanhToan', N'Khách vãng lai mua giảm đau'),
    (DATEADD(DAY,  -4, SYSDATETIME()), 2,    3,    1, 175000, 17500, 157500, N'The',         N'DaThanhToan', N'Minh họa xuất tách 2 lô Paracetamol theo FEFO'),
    (DATEADD(DAY,  -3, SYSDATETIME()), 5,    4,    2, 380000, 57000, 323000, N'ChuyenKhoan', N'DaThanhToan', N'Khách VIP Kim Cương áp mã VIP15'),
    (DATEADD(DAY,  -2, SYSDATETIME()), 2,    5, NULL, 169000,     0, 169000, N'TienMat',     N'DaThanhToan', N'Thuốc tiêu hóa'),
    (DATEADD(DAY,  -1, SYSDATETIME()), 5,    6, NULL, 190000,     0, 190000, N'ChuyenKhoan', N'DaThanhToan', N'Thuốc trị ho và cảm cúm'),
    (DATEADD(HOUR, -3, SYSDATETIME()), 2, NULL, NULL, 176000,     0, 176000, N'TienMat',     N'DaThanhToan', N'Khách lẻ mua Berocca');

-- ============================================================================
-- 12. ChiTietHoaDon (15 dòng - tổng ThanhTien khớp 100% HoaDon.TongTienHang)
-- ============================================================================
INSERT INTO dbo.ChiTietHoaDon (MaHD, MaLo, SoLuong, DonGiaBan)
VALUES
    -- MaHD 1 (158,000)
    (1,  2, 2,  35000),
    (1, 12, 1,  88000),
    -- MaHD 2 (426,000)
    (2,  5, 2,  28000),
    (2,  6, 2, 185000),
    -- MaHD 3 (148,000)
    (3,  3, 2,  52000),
    (3, 13, 2,  22000),
    -- MaHD 4 (175,000 - tách 2 lô Paracetamol theo FEFO)
    (4,  1, 2,  35000),
    (4,  2, 3,  35000),
    -- MaHD 5 (380,000)
    (5,  9, 2, 145000),
    (5, 14, 2,  45000),
    -- MaHD 6 (169,000)
    (6,  7, 3,  18000),
    (6,  8, 1, 115000),
    -- MaHD 7 (190,000)
    (7, 10, 4,  15000),
    (7, 11, 2,  65000),
    -- MaHD 8 (176,000)
    (8, 12, 2,  88000);
GO

PRINT N'Nạp dữ liệu mẫu thành công cho toàn bộ 12 bảng của QuanLyCuaHangThuoc!';
GO
