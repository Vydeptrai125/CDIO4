-- ============================================================================
-- Script bổ sung:
--   1. Nguyên liệu còn thiếu & Định mức nguyên liệu (DinhMucKho) cho TẤT CẢ món trong Menu
--   2. 15 Đánh giá khách hàng mẫu (DanhGia) kèm phản hồi của quán
-- An toàn chạy lại nhiều lần (không xóa hay ghi đè dữ liệu hiện có).
-- Dùng được cho cả SQL Server Local / LocalDB và Somee (chọn đúng DB trước khi chạy).
-- ============================================================================
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

-- ============================================================================
-- PHẦN 1: BỔ SUNG NGUYÊN LIỆU CÒN THIẾU CHO TOPPING & NƯỚC UỐNG
-- ============================================================================
DECLARE @NguyenLieuBoSung TABLE (
    TenNguyenLieu NVARCHAR(150),
    DonViTinh     NVARCHAR(20),
    SoLuongTon    DECIMAL(18,3)
);

INSERT INTO @NguyenLieuBoSung (TenNguyenLieu, DonViTinh, SoLuongTon) VALUES
(N'Bún tươi',             N'kg',    100.000),
(N'Đậu hũ',               N'miếng', 200.000),
(N'Thịt chân giò/ba chỉ', N'kg',     50.000),
(N'Chả cốm',              N'kg',     30.000),
(N'Nem chua',             N'chục',   25.000),
(N'Dồi sụn',              N'kg',     30.000),
(N'Lòng non/lòng rán',    N'kg',     25.000),
(N'Rau sống các loại',    N'kg',     40.000),
(N'Mắm tôm',              N'lít',    15.000),
(N'Chả ram',              N'kg',     30.000),
(N'Chả ốc',               N'kg',     20.000),
(N'Chả cua',              N'kg',     20.000),
(N'Bánh tráng',           N'xấp',    80.000),
(N'Nước cốt sấu',         N'lít',    20.000),
(N'Nước cốt mơ',          N'lít',    20.000),
(N'Trà chanh / tắc',      N'lít',    40.000),
(N'Nước ngọt lon',        N'lon',   120.000),
(N'Bia Sài Gòn',          N'lon',   120.000);

INSERT INTO dbo.NguyenLieu (TenNguyenLieu, DonViTinh, SoLuongTon)
SELECT s.TenNguyenLieu, s.DonViTinh, s.SoLuongTon
FROM @NguyenLieuBoSung s
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.NguyenLieu nl
    WHERE LOWER(LTRIM(RTRIM(nl.TenNguyenLieu))) = LOWER(LTRIM(RTRIM(s.TenNguyenLieu)))
);

-- ============================================================================
-- PHẦN 2: ĐỊNH MỨC NGUYÊN LIỆU CHO TẤT CẢ CÁC MÓN TRONG MENU
-- ============================================================================
DECLARE @DinhMuc TABLE (
    TenMon        NVARCHAR(150),
    TenNguyenLieu NVARCHAR(150),
    SoLuong       DECIMAL(18,3)
);

INSERT INTO @DinhMuc (TenMon, TenNguyenLieu, SoLuong) VALUES
-- 1. Bún đậu thịt
(N'Bún đậu thịt', N'Bún tươi',             0.200),
(N'Bún đậu thịt', N'Đậu hũ',               2.000),
(N'Bún đậu thịt', N'Thịt chân giò/ba chỉ', 0.150),
(N'Bún đậu thịt', N'Rau sống các loại',    0.050),
(N'Bún đậu thịt', N'Mắm tôm',              0.030),

-- 2. Bún đậu nem chua
(N'Bún đậu nem chua', N'Bún tươi',          0.200),
(N'Bún đậu nem chua', N'Đậu hũ',            2.000),
(N'Bún đậu nem chua', N'Nem chua',          0.300),
(N'Bún đậu nem chua', N'Rau sống các loại', 0.050),
(N'Bún đậu nem chua', N'Mắm tôm',           0.030),

-- 3. Bún đậu chả cốm
(N'Bún đậu chả cốm', N'Bún tươi',          0.200),
(N'Bún đậu chả cốm', N'Đậu hũ',            2.000),
(N'Bún đậu chả cốm', N'Chả cốm',           0.120),
(N'Bún đậu chả cốm', N'Rau sống các loại', 0.050),
(N'Bún đậu chả cốm', N'Mắm tôm',           0.030),

-- 4. Bún đậu chay
(N'Bún đậu chay', N'Bún tươi',          0.200),
(N'Bún đậu chay', N'Đậu hũ',            3.000),
(N'Bún đậu chay', N'Rau sống các loại', 0.080),

-- 5. Bún đậu 45 (Đậu, thịt, cốm, nem)
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Bún tươi',             0.220),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Đậu hũ',               2.000),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Thịt chân giò/ba chỉ', 0.120),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Chả cốm',              0.100),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Nem chua',             0.200),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Rau sống các loại',    0.060),
(N'Bún đậu 45 (Đậu, thịt, cốm, nem)', N'Mắm tôm',              0.035),

-- 6. Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Bún tươi',             0.220),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Đậu hũ',               2.000),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Thịt chân giò/ba chỉ', 0.120),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Chả ram',              0.100),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Dồi sụn',              0.100),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Chả cốm',              0.100),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Rau sống các loại',    0.060),
(N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', N'Mắm tôm',              0.040),

-- 7. Tràng 1 (1 người ăn)
(N'Tràng 1 (1 người ăn)', N'Bún tươi',             0.250),
(N'Tràng 1 (1 người ăn)', N'Đậu hũ',               3.000),
(N'Tràng 1 (1 người ăn)', N'Thịt chân giò/ba chỉ', 0.150),
(N'Tràng 1 (1 người ăn)', N'Chả cốm',              0.120),
(N'Tràng 1 (1 người ăn)', N'Nem chua',             0.300),
(N'Tràng 1 (1 người ăn)', N'Dồi sụn',              0.120),
(N'Tràng 1 (1 người ăn)', N'Lòng non/lòng rán',    0.100),
(N'Tràng 1 (1 người ăn)', N'Rau sống các loại',    0.080),
(N'Tràng 1 (1 người ăn)', N'Mắm tôm',              0.040),

-- 8. Tràng 2 (2 người ăn)
(N'Tràng 2 (2 người ăn)', N'Bún tươi',             0.500),
(N'Tràng 2 (2 người ăn)', N'Đậu hũ',               6.000),
(N'Tràng 2 (2 người ăn)', N'Thịt chân giò/ba chỉ', 0.300),
(N'Tràng 2 (2 người ăn)', N'Chả cốm',              0.240),
(N'Tràng 2 (2 người ăn)', N'Nem chua',             0.500),
(N'Tràng 2 (2 người ăn)', N'Dồi sụn',              0.240),
(N'Tràng 2 (2 người ăn)', N'Lòng non/lòng rán',    0.200),
(N'Tràng 2 (2 người ăn)', N'Chả ram',              0.200),
(N'Tràng 2 (2 người ăn)', N'Rau sống các loại',    0.150),
(N'Tràng 2 (2 người ăn)', N'Mắm tôm',              0.080),

-- 9. Tràng 3-4 (Combo gia đình)
(N'Tràng 3-4 (Combo gia đình)', N'Bún tươi',             0.900),
(N'Tràng 3-4 (Combo gia đình)', N'Đậu hũ',              10.000),
(N'Tràng 3-4 (Combo gia đình)', N'Thịt chân giò/ba chỉ', 0.550),
(N'Tràng 3-4 (Combo gia đình)', N'Chả cốm',              0.400),
(N'Tràng 3-4 (Combo gia đình)', N'Nem chua',             0.800),
(N'Tràng 3-4 (Combo gia đình)', N'Dồi sụn',              0.400),
(N'Tràng 3-4 (Combo gia đình)', N'Lòng non/lòng rán',    0.350),
(N'Tràng 3-4 (Combo gia đình)', N'Chả ram',              0.350),
(N'Tràng 3-4 (Combo gia đình)', N'Rau sống các loại',    0.250),
(N'Tràng 3-4 (Combo gia đình)', N'Mắm tôm',              0.140),

-- 10-15. Nước uống
(N'Nước sấu',    N'Nước cốt sấu',    0.080),
(N'Nước mơ',     N'Nước cốt mơ',     0.080),
(N'Trà chanh',   N'Trà chanh / tắc', 0.300),
(N'Trà tắc',     N'Trà chanh / tắc', 0.300),
(N'Nước ngọt',   N'Nước ngọt lon',   1.000),
(N'Bia Sài Gòn', N'Bia Sài Gòn',     1.000),

-- 16-27. Món thêm (Topping bán riêng)
(N'Chả ốc',        N'Chả ốc',               0.150),
(N'Thịt luộc thêm',N'Thịt chân giò/ba chỉ', 0.150),
(N'Bún thêm',      N'Bún tươi',             0.150),
(N'Đậu hũ thêm',   N'Đậu hũ',               3.000),
(N'Bánh tráng',    N'Bánh tráng',           0.250),
(N'Rau sống thêm', N'Rau sống các loại',    0.100),
(N'Chả cốm',       N'Chả cốm',              0.150),
(N'Chả ram',       N'Chả ram',              0.150),
(N'Nem chua',      N'Nem chua',             0.400),
(N'Dồi sụn rán',   N'Dồi sụn',              0.150),
(N'Lòng rán',      N'Lòng non/lòng rán',    0.150),
(N'Chả cua',       N'Chả cua',              0.150);

INSERT INTO dbo.DinhMucKho (MaMon, MaNguyenLieu, SoLuong)
SELECT m.MaMon, nl.MaNguyenLieu, d.SoLuong
FROM @DinhMuc d
INNER JOIN dbo.MonAn m ON LOWER(LTRIM(RTRIM(m.TenMon))) = LOWER(LTRIM(RTRIM(d.TenMon))) AND ISNULL(m.DaXoa, 0) = 0
INNER JOIN dbo.NguyenLieu nl ON LOWER(LTRIM(RTRIM(nl.TenNguyenLieu))) = LOWER(LTRIM(RTRIM(d.TenNguyenLieu)))
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.DinhMucKho x
    WHERE x.MaMon = m.MaMon AND x.MaNguyenLieu = nl.MaNguyenLieu
);

-- ============================================================================
-- PHẦN 3: THÊM 15 ĐÁNH GIÁ KHÁCH HÀNG MẪU (KÈM PHẢN HỒI CỦA QUÁN)
-- ============================================================================
IF OBJECT_ID(N'dbo.DanhGia', N'U') IS NOT NULL
BEGIN
    DECLARE @MaAdmin INT = (SELECT TOP 1 MaTaiKhoan FROM dbo.TaiKhoan WHERE VaiTro = N'Admin' ORDER BY MaTaiKhoan);

    DECLARE @DanhGiaMau TABLE (
        Stt          INT IDENTITY(1,1),
        TenKhachHang NVARCHAR(100),
        SoSao        TINYINT,
        NoiDung      NVARCHAR(500),
        SoNgayTruoc  INT,
        TongTien     DECIMAL(18,0),
        PhanHoi      NVARCHAR(500)
    );

    INSERT INTO @DanhGiaMau (TenKhachHang, SoSao, NoiDung, SoNgayTruoc, TongTien, PhanHoi) VALUES
    (N'Nguyễn Minh Tuấn',   5, N'Bún đậu nóng hổi, đậu chiên giòn rụm bên ngoài mà bên trong vẫn mềm béo. Mắm tôm pha vừa miệng, vắt thêm tắc với ớt là hết sẩy!', 1, 109000, N'Cảm ơn anh Tuấn đã ủng hộ Bún Đậu Gia Lai! Rất vui khi anh hài lòng với hương vị mắm tôm và đậu chiên của quán.'),
    (N'Trần Thị Thu Hà',    5, N'Đặt món bằng mã QR tại bàn rất tiện, không phải chờ gọi nhân viên. Chả cốm thơm dẻo, dồi sụn ăn giòn sần sật cực cuốn.', 2, 98000, N'Cảm ơn chị Hà nhiều ạ! Quán luôn cố gắng để khách gọi món nhanh gọn và món lên nóng hổi nhất.'),
    (N'Lê Hoàng Nam',       5, N'Đi nhóm 4 người gọi Tràng 3-4 ăn no căng bụng. Giá hợp lý, rau sống tươi sạch, trà tắc mát lạnh giải ngấy rất tốt.', 2, 235000, N'Cảm ơn anh Nam và nhóm bạn đã ghé quán! Hẹn gặp lại cả nhóm trong những lần tới ạ.'),
    (N'Phạm Ngọc Anh',      4, N'Đồ ăn ngon, thịt luộc thái mỏng đều không bị khô. Quán giờ trưa hơi đông nên chờ khoảng 10 phút nhưng bù lại món ra còn nóng.', 3, 70000, N'Cảm ơn chị Ngọc Anh đã góp ý! Quán sẽ tối ưu thêm khâu ra món giờ cao điểm để phục vụ chị nhanh hơn.'),
    (N'Võ Quang Huy',       5, N'Lần đầu ăn thử mà ấn tượng thật sự. Nem chua rán thơm, không bị ngấm dầu. Nhân viên phục vụ vui vẻ, nhiệt tình.', 4, 85000, NULL),
    (N'Đặng Thảo Vy',       5, N'Mình ăn chay nên gọi Bún đậu chay, đậu hũ chiên giòn kèm rau sống tươi rói, nước tương pha ngon. Quán sạch sẽ, thoáng mát.', 4, 42000, N'Cảm ơn bạn Vy! Quán luôn chuẩn bị dầu chiên riêng và rau sạch cho phần bún đậu chay ạ.'),
    (N'Bùi Đức Mạnh',       4, N'Mẹt bún đậu 49 đầy đặn, có cả chả ram với dồi sụn. Mắm tôm hơi đậm chút so với khẩu vị mình nhưng xin thêm đường tắc là vừa đẹp.', 5, 66000, NULL),
    (N'Huỳnh Kim Ngân',     5, N'Nước sấu với nước mơ pha chuẩn vị Hà Nội, chua ngọt thanh mát. Chả ốc ăn lạ miệng, thơm mùi lá gừng.', 6, 112000, N'Cảm ơn chị Ngân đã yêu thích món chả ốc và nước sấu của quán!'),
    (N'Đỗ Quốc Bảo',        5, N'Giao diện gọi món QR có cả tiếng Anh nên dẫn bạn người nước ngoài đi ăn rất tiện. Bạn mình khen chả cốm với chả ram nức nở.', 7, 165000, N'Cảm ơn anh Bảo đã giới thiệu bạn bè ghé quán! Rất hân hạnh được đón tiếp anh và bạn.'),
    (N'Lý Thanh Trúc',      4, N'Không gian tầng 2 máy lạnh mát mẻ, bàn ghế gỗ sạch sẽ. Lòng rán giòn, không bị đắng. Sẽ quay lại cuối tuần này.', 8, 128000, NULL),
    (N'Ngô Gia Khánh',      5, N'Tràng 2 cho 2 người ăn siêu nhiều topping, tính ra mỗi người chưa tới 60k mà no tới chiều. Thanh toán chuyển khoản VietQR nhanh gọn.', 9, 134000, N'Cảm ơn bạn Khánh nhiều ạ! Hẹn gặp lại bạn lần sau nhé.'),
    (N'Phan Thị Mai Linh',  5, N'Ấn tượng nhất là rau sống rất tươi, nhặt kỹ, kinh giới với tía tô thơm. Đậu hũ chiên mới hoàn toàn chứ không phải chiên sẵn.', 10, 74000, NULL),
    (N'Trương Văn Đạt',     3, N'Món ăn ngon, ổn áp nhưng hôm mình đi hết mất món lòng rán hơi tiếc. Hy vọng quán nhập thêm nhiều hơn vào buổi tối.', 11, 90000, N'Quán xin lỗi anh Đạt vì sự bất tiện hôm đó ạ! Quán đã tăng lượng chuẩn bị buổi tối để luôn đủ món phục vụ anh.'),
    (N'Hoàng Yến Nhi',      5, N'Bún lá ép chắc, cắt miếng vừa ăn. Mắm tôm đánh bông lên thơm nức mũi, ai ăn được mắm tôm chắc chắn ghiền quán này.', 12, 82000, NULL),
    (N'Dương Minh Khoa',    5, N'10 điểm cho chất lượng và tốc độ phục vụ. Gọi thêm topping qua điện thoại chưa tới 5 phút đã mang ra tận bàn.', 14, 145000, N'Cảm ơn anh Khoa đã dành lời khen cho đội ngũ bếp và phục vụ của Bún Đậu Gia Lai!');

    DECLARE @BanIds TABLE (RowNum INT IDENTITY(1,1), MaBan INT);
    INSERT INTO @BanIds (MaBan)
    SELECT MaBan FROM dbo.Ban WHERE ISNULL(DaXoa, 0) = 0 ORDER BY MaBan;

    DECLARE @SoBan INT = (SELECT COUNT(*) FROM @BanIds);
    IF @SoBan > 0
    BEGIN
        DECLARE @i INT = 1, @max INT = (SELECT COUNT(*) FROM @DanhGiaMau);
        WHILE @i <= @max
        BEGIN
            DECLARE @tenKH NVARCHAR(100), @sao TINYINT, @nd NVARCHAR(500),
                    @ngayTruoc INT, @tong DECIMAL(18,0), @phanHoi NVARCHAR(500);

            SELECT @tenKH = TenKhachHang, @sao = SoSao, @nd = NoiDung,
                   @ngayTruoc = SoNgayTruoc, @tong = TongTien, @phanHoi = PhanHoi
            FROM @DanhGiaMau WHERE Stt = @i;

            IF NOT EXISTS (SELECT 1 FROM dbo.DanhGia WHERE TenKhachHang = @tenKH AND NoiDung = @nd)
            BEGIN
                DECLARE @banRow INT = ((@i - 1) % @SoBan) + 1;
                DECLARE @maBan INT = (SELECT MaBan FROM @BanIds WHERE RowNum = @banRow);
                DECLARE @thoiDiem DATETIME = DATEADD(HOUR, -(@i % 7 + 1), DATEADD(DAY, -@ngayTruoc, CURRENT_TIMESTAMP));
                DECLARE @maPhien UNIQUEIDENTIFIER = NEWID();
                DECLARE @maDon BIGINT;

                INSERT INTO dbo.PhienBan (MaPhien, MaBan, ThoiGianMo, ThoiGianDong, TrangThai)
                VALUES (@maPhien, @maBan, DATEADD(MINUTE, -45, @thoiDiem), @thoiDiem, N'Dong');

                INSERT INTO dbo.DonHang (MaPhien, ThoiGianTao, TrangThai, PhuongThuc, TongTien, ThoiGianThanhToan)
                VALUES (@maPhien, DATEADD(MINUTE, -40, @thoiDiem), N'DaThanhToan',
                        CASE WHEN @i % 2 = 0 THEN N'ChuyenKhoan' ELSE N'TienMat' END,
                        @tong, @thoiDiem);
                SET @maDon = SCOPE_IDENTITY();

                INSERT INTO dbo.DanhGia (MaDonHang, TenKhachHang, SoSao, NoiDung, ThoiGian, TrangThai, PhanHoi, ThoiGianPhanHoi, MaAdminPhanHoi)
                VALUES (
                    @maDon, @tenKH, @sao, @nd, DATEADD(MINUTE, 5, @thoiDiem), N'HienThi',
                    @phanHoi,
                    CASE WHEN @phanHoi IS NOT NULL THEN DATEADD(HOUR, 2, @thoiDiem) ELSE NULL END,
                    CASE WHEN @phanHoi IS NOT NULL THEN @MaAdmin ELSE NULL END
                );
            END

            SET @i = @i + 1;
        END
    END
END

COMMIT TRANSACTION;

SELECT
    (SELECT COUNT(*) FROM dbo.NguyenLieu) AS TongNguyenLieu,
    (SELECT COUNT(DISTINCT MaMon) FROM dbo.DinhMucKho) AS SoMonCoDinhMuc,
    (SELECT COUNT(*) FROM dbo.DinhMucKho) AS TongDongDinhMuc,
    (SELECT COUNT(*) FROM dbo.DanhGia) AS TongDanhGia;
