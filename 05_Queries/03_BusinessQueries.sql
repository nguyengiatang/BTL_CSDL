/* ============================================================================
   HỆ THỐNG QUẢN LÝ CỬA HÀNG THUỐC - BỘ CÂU TRUY VẤN SQL NGHIỆP VỤ (SQL SERVER)
   Yêu cầu: Chạy sau 01_CreateDatabase.sql và 02_InsertSampleData.sql.
   Cấu trúc: 8 nhóm nghiệp vụ, 16 truy vấn thực tế tương thích 100% schema 12 bảng.
   ============================================================================ */

USE [QuanLyCuaHangThuoc];
GO

-- ============================================================================
-- NHÓM 1: TRUY VẤN CƠ BẢN
-- ============================================================================

-- Q1.1: Liệt kê các thuốc kê đơn (Rx) đang kinh doanh
SELECT
    MaCode,
    TenThuoc,
    HoatChat,
    DonViTinh,
    GiaBan,
    SoLuongTon,
    TonToiThieu
FROM dbo.Thuoc
WHERE CanKeDon = 1
  AND TrangThai = N'DangBan'
ORDER BY TenThuoc ASC;
GO

-- Q1.2: Danh sách khách hàng thành viên hạng Bạc trở lên (ưu tiên điểm cao)
SELECT
    MaKH,
    HoTen,
    SDT,
    HangThanhVien,
    DiemTichLuy,
    NgayDangKy
FROM dbo.KhachHang
WHERE HangThanhVien IN (N'Bac', N'Vang', N'KimCuong')
ORDER BY DiemTichLuy DESC;
GO

-- ============================================================================
-- NHÓM 2: TRUY VẤN JOIN NHIỀU BẢNG
-- ============================================================================

-- Q2.1: Thông tin đầy đủ danh mục thuốc kèm nhóm thuốc & nhà cung cấp mặc định
SELECT
    t.MaCode,
    t.TenThuoc,
    t.HoatChat,
    dm.TenDanhMuc,
    ISNULL(ncc.TenNCC, N'Chưa gán NCC') AS NhaCungCap,
    t.DonViTinh,
    t.GiaBan,
    t.SoLuongTon,
    CASE WHEN t.CanKeDon = 1 THEN N'Kê đơn (Rx)' ELSE N'Không kê đơn (OTC)' END AS LoaiThuoc
FROM dbo.Thuoc t
INNER JOIN dbo.DanhMucThuoc dm ON t.MaDanhMuc = dm.MaDanhMuc
LEFT JOIN dbo.NhaCungCap ncc   ON t.MaNCC = ncc.MaNCC
WHERE t.TrangThai = N'DangBan'
ORDER BY dm.TenDanhMuc, t.TenThuoc;
GO

-- Q2.2: Xem chi tiết hóa đơn bán hàng MaHD = 2 (kèm thuốc, số lô, nhân viên, khách hàng, mã KM)
SELECT
    hd.MaHD,
    hd.NgayLap,
    ISNULL(kh.HoTen, N'Khách lẻ') AS TenKhachHang,
    nv.HoTen AS NhanVienBan,
    ISNULL(km.MaCodeKM, N'Không áp dụng') AS MaKhuyenMai,
    t.TenThuoc,
    lo.SoLo,
    lo.HanSuDung,
    ct.SoLuong,
    ct.DonGiaBan,
    ct.ThanhTien AS ThanhTienDong,
    hd.TienGiam,
    hd.ThanhTien AS TongThanhToan
FROM dbo.HoaDon hd
INNER JOIN dbo.NhanVien nv      ON hd.MaNV = nv.MaNV
LEFT JOIN dbo.KhachHang kh      ON hd.MaKH = kh.MaKH
LEFT JOIN dbo.KhuyenMai km      ON hd.MaKM = km.MaKM
INNER JOIN dbo.ChiTietHoaDon ct ON hd.MaHD = ct.MaHD
INNER JOIN dbo.LoThuoc lo       ON ct.MaLo = lo.MaLo
INNER JOIN dbo.Thuoc t          ON lo.MaThuoc = t.MaThuoc
WHERE hd.MaHD = 2;
GO

-- ============================================================================
-- NHÓM 3: TRUY VẤN GROUP BY VÀ HAVING
-- ============================================================================

-- Q3.1: Thống kê doanh thu theo nhân viên (chỉ lấy nhân viên có doanh thu >= 500.000đ)
SELECT
    nv.MaNV,
    nv.HoTen,
    cv.TenChucVu,
    COUNT(hd.MaHD) AS SoHoaDon,
    SUM(hd.ThanhTien) AS TongDoanhThu
FROM dbo.NhanVien nv
INNER JOIN dbo.ChucVu cv ON nv.MaChucVu = cv.MaChucVu
INNER JOIN dbo.HoaDon hd ON nv.MaNV = hd.MaNV
WHERE hd.TrangThai = N'DaThanhToan'
GROUP BY nv.MaNV, nv.HoTen, cv.TenChucVu
HAVING SUM(hd.ThanhTien) >= 500000
ORDER BY TongDoanhThu DESC;
GO

-- Q3.2: Thống kê tổng giá trị nhập hàng theo nhà cung cấp (chỉ lấy NCC nhập >= 4.000.000đ)
SELECT
    ncc.MaNCC,
    ncc.TenNCC,
    COUNT(pn.MaPN) AS SoPhieuNhap,
    SUM(pn.TongTien) AS TongGiaTriNhap
FROM dbo.NhaCungCap ncc
INNER JOIN dbo.PhieuNhap pn ON ncc.MaNCC = pn.MaNCC
WHERE pn.TrangThai = N'DaNhap'
GROUP BY ncc.MaNCC, ncc.TenNCC
HAVING SUM(pn.TongTien) >= 4000000
ORDER BY TongGiaTriNhap DESC;
GO

-- ============================================================================
-- NHÓM 4: TRUY VẤN SỬ DỤNG SUBQUERY
-- ============================================================================

-- Q4.1: Các thuốc có giá bán cao hơn giá bán trung bình của toàn cửa hàng
SELECT
    t.MaCode,
    t.TenThuoc,
    dm.TenDanhMuc,
    t.DonViTinh,
    t.GiaBan
FROM dbo.Thuoc t
INNER JOIN dbo.DanhMucThuoc dm ON t.MaDanhMuc = dm.MaDanhMuc
WHERE t.TrangThai = N'DangBan'
  AND t.GiaBan > (
      SELECT AVG(GiaBan)
      FROM dbo.Thuoc
      WHERE TrangThai = N'DangBan'
  )
ORDER BY t.GiaBan DESC;
GO

-- Q4.2: Các khách hàng đã đăng ký nhưng chưa từng mua hàng (dùng NOT EXISTS)
SELECT
    kh.MaKH,
    kh.HoTen,
    kh.SDT,
    kh.DiemTichLuy,
    kh.NgayDangKy
FROM dbo.KhachHang kh
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.HoaDon hd
    WHERE hd.MaKH = kh.MaKH
);
GO

-- ============================================================================
-- NHÓM 5: TRUY VẤN THỐNG KÊ DOANH THU & LỢI NHUẬN
-- ============================================================================

-- Q5.1: Báo cáo doanh thu theo ngày (chỉ tính hóa đơn DaThanhToan)
SELECT
    CAST(NgayLap AS DATE) AS NgayBan,
    COUNT(MaHD) AS SoHoaDon,
    SUM(TongTienHang) AS TongTienHang,
    SUM(TienGiam) AS TongTienGiam,
    SUM(ThanhTien) AS DoanhThuThuan
FROM dbo.HoaDon
WHERE TrangThai = N'DaThanhToan'
GROUP BY CAST(NgayLap AS DATE)
ORDER BY NgayBan DESC;
GO

-- Q5.2: Báo cáo lợi nhuận gộp theo từng loại thuốc (tính theo giá nhập của đúng lô đã bán)
SELECT
    t.MaCode,
    t.TenThuoc,
    SUM(ct.SoLuong) AS TongSoLuongBan,
    SUM(ct.ThanhTien) AS DoanhThuGop,
    CAST(SUM(ct.SoLuong * lo.GiaNhap) AS DECIMAL(14, 2)) AS GiaVonHangBan,
    CAST(SUM(ct.ThanhTien) - SUM(ct.SoLuong * lo.GiaNhap) AS DECIMAL(14, 2)) AS LoiNhuanGop
FROM dbo.ChiTietHoaDon ct
INNER JOIN dbo.HoaDon hd  ON ct.MaHD = hd.MaHD
INNER JOIN dbo.LoThuoc lo ON ct.MaLo = lo.MaLo
INNER JOIN dbo.Thuoc t    ON lo.MaThuoc = t.MaThuoc
WHERE hd.TrangThai = N'DaThanhToan'
GROUP BY t.MaCode, t.TenThuoc
ORDER BY LoiNhuanGop DESC;
GO

-- ============================================================================
-- NHÓM 6: TRUY VẤN QUẢN LÝ TỒN KHO
-- ============================================================================

-- Q6.1: Cảnh báo thuốc có tồn kho khả dụng (lô còn hạn) <= định mức TonToiThieu
SELECT
    t.MaCode,
    t.TenThuoc,
    t.DonViTinh,
    t.TonToiThieu,
    ISNULL(SUM(
        CASE
            WHEN lo.HanSuDung > CAST(SYSDATETIME() AS DATE) THEN lo.SoLuongConLai
            ELSE 0
        END
    ), 0) AS TonKhaDung
FROM dbo.Thuoc t
LEFT JOIN dbo.LoThuoc lo ON t.MaThuoc = lo.MaThuoc
WHERE t.TrangThai = N'DangBan'
GROUP BY t.MaCode, t.TenThuoc, t.DonViTinh, t.TonToiThieu
HAVING ISNULL(SUM(
    CASE
        WHEN lo.HanSuDung > CAST(SYSDATETIME() AS DATE) THEN lo.SoLuongConLai
        ELSE 0
    END
), 0) <= t.TonToiThieu
ORDER BY TonKhaDung ASC;
GO

-- Q6.2: Gợi ý thứ tự xuất lô theo nguyên tắc FEFO cho 'Paracetamol 500mg'
SELECT
    ROW_NUMBER() OVER (ORDER BY lo.HanSuDung ASC, lo.MaLo ASC) AS ThuTuXuat,
    t.MaCode,
    t.TenThuoc,
    lo.SoLo,
    lo.HanSuDung,
    DATEDIFF(DAY, CAST(SYSDATETIME() AS DATE), lo.HanSuDung) AS SoNgayConLai,
    lo.SoLuongConLai,
    t.DonViTinh
FROM dbo.LoThuoc lo
INNER JOIN dbo.Thuoc t ON lo.MaThuoc = t.MaThuoc
WHERE t.TenThuoc = N'Paracetamol 500mg'
  AND lo.SoLuongConLai > 0
  AND lo.HanSuDung > CAST(SYSDATETIME() AS DATE)
ORDER BY lo.HanSuDung ASC, lo.MaLo ASC;
GO

-- ============================================================================
-- NHÓM 7: TRUY VẤN QUẢN LÝ THUỐC HẾT HẠN
-- ============================================================================

-- Q7.1: Danh sách lô thuốc ĐÃ HẾT HẠN nhưng vẫn còn tồn kho (ước tính giá trị thiệt hại)
SELECT
    t.MaCode,
    t.TenThuoc,
    lo.SoLo,
    lo.HanSuDung,
    ABS(DATEDIFF(DAY, CAST(SYSDATETIME() AS DATE), lo.HanSuDung)) AS SoNgayQuaHan,
    lo.SoLuongConLai,
    lo.GiaNhap,
    CAST(lo.SoLuongConLai * lo.GiaNhap AS DECIMAL(14, 2)) AS GiaTriThietHai
FROM dbo.LoThuoc lo
INNER JOIN dbo.Thuoc t ON lo.MaThuoc = t.MaThuoc
WHERE lo.SoLuongConLai > 0
  AND lo.HanSuDung <= CAST(SYSDATETIME() AS DATE)
ORDER BY lo.HanSuDung ASC;
GO

-- Q7.2: Danh sách lô thuốc SẮP HẾT HẠN trong vòng 30 ngày tới (còn tồn > 0)
SELECT
    t.MaCode,
    t.TenThuoc,
    lo.SoLo,
    lo.HanSuDung,
    DATEDIFF(DAY, CAST(SYSDATETIME() AS DATE), lo.HanSuDung) AS SoNgayConLai,
    lo.SoLuongConLai
FROM dbo.LoThuoc lo
INNER JOIN dbo.Thuoc t ON lo.MaThuoc = t.MaThuoc
WHERE lo.SoLuongConLai > 0
  AND lo.HanSuDung > CAST(SYSDATETIME() AS DATE)
  AND lo.HanSuDung <= DATEADD(DAY, 30, CAST(SYSDATETIME() AS DATE))
ORDER BY lo.HanSuDung ASC;
GO

-- ============================================================================
-- NHÓM 8: TRUY VẤN TÌM KIẾM VÀ LỌC DỮ LIỆU
-- ============================================================================

-- Q8.1: Tìm kiếm thuốc đa điều kiện (từ khóa tên/hoạt chất, danh mục, kê đơn)
DECLARE @TuKhoa    NVARCHAR(100) = N'Paracetamol'; -- NULL để bỏ qua
DECLARE @MaDanhMuc INT           = NULL;           -- NULL để bỏ qua
DECLARE @CanKeDon  BIT           = NULL;           -- NULL để bỏ qua

SELECT
    t.MaCode,
    t.TenThuoc,
    t.HoatChat,
    dm.TenDanhMuc,
    t.GiaBan,
    CASE WHEN t.CanKeDon = 1 THEN N'Rx' ELSE N'OTC' END AS LoaiThuoc,
    ISNULL(SUM(
        CASE
            WHEN lo.HanSuDung > CAST(SYSDATETIME() AS DATE) THEN lo.SoLuongConLai
            ELSE 0
        END
    ), 0) AS TonKhaDung
FROM dbo.Thuoc t
INNER JOIN dbo.DanhMucThuoc dm ON t.MaDanhMuc = dm.MaDanhMuc
LEFT JOIN dbo.LoThuoc lo       ON t.MaThuoc = lo.MaThuoc
WHERE t.TrangThai = N'DangBan'
  AND (@TuKhoa IS NULL OR t.TenThuoc LIKE N'%' + @TuKhoa + N'%' OR t.HoatChat LIKE N'%' + @TuKhoa + N'%')
  AND (@MaDanhMuc IS NULL OR t.MaDanhMuc = @MaDanhMuc)
  AND (@CanKeDon IS NULL OR t.CanKeDon = @CanKeDon)
GROUP BY t.MaCode, t.TenThuoc, t.HoatChat, dm.TenDanhMuc, t.GiaBan, t.CanKeDon
ORDER BY t.TenThuoc;
GO

-- Q8.2: Tra cứu các hóa đơn có áp dụng mã khuyến mãi trong 30 ngày gần nhất
SELECT
    hd.MaHD,
    hd.NgayLap,
    ISNULL(kh.HoTen, N'Khách lẻ') AS TenKhachHang,
    nv.HoTen AS NhanVienBan,
    km.MaCodeKM,
    km.TenKM,
    hd.TongTienHang,
    hd.TienGiam,
    hd.ThanhTien
FROM dbo.HoaDon hd
INNER JOIN dbo.KhuyenMai km ON hd.MaKM = km.MaKM
INNER JOIN dbo.NhanVien nv  ON hd.MaNV = nv.MaNV
LEFT JOIN dbo.KhachHang kh  ON hd.MaKH = kh.MaKH
WHERE hd.TrangThai = N'DaThanhToan'
  AND hd.NgayLap >= DATEADD(DAY, -30, SYSDATETIME())
ORDER BY hd.NgayLap DESC;
GO

PRINT N'Chạy hoàn tất bộ 16 câu truy vấn nghiệp vụ!';
GO
