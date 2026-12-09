
-- 2. Tạo Cấu Trúc Bảng
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

CREATE TABLE TaiKhoan (
    MaTaiKhoan   INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap  NVARCHAR(50)  NOT NULL UNIQUE,
    MatKhauHash  NVARCHAR(255) NOT NULL,
    HoTen        NVARCHAR(100) NOT NULL,
    VaiTro       NVARCHAR(20)  NOT NULL CHECK (VaiTro IN ('NhanVien','Bep','Admin'))
);
GO

CREATE TABLE DanhMuc (
    MaDanhMuc  INT IDENTITY(1,1) PRIMARY KEY,
    TenDanhMuc NVARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE Topping (
    MaTopping  INT IDENTITY(1,1) PRIMARY KEY,
    TenTopping NVARCHAR(100) NOT NULL,
    Gia        DECIMAL(18,0) NOT NULL,
    HinhAnh    NVARCHAR(255) NULL
);
GO

CREATE TABLE MonAn (
    MaMon      INT IDENTITY(1,1) PRIMARY KEY,
    MaDanhMuc  INT NOT NULL,
    TenMon     NVARCHAR(150) NOT NULL,
    Gia        DECIMAL(18,0) NOT NULL,
    HinhAnh    NVARCHAR(255) NULL,
    HetMon     BIT NOT NULL DEFAULT 0,
    DaXoa      BIT NOT NULL DEFAULT 0,
    MaTopping  INT NULL,
    CONSTRAINT FK_MonAn_DanhMuc FOREIGN KEY (MaDanhMuc) REFERENCES DanhMuc(MaDanhMuc),
    CONSTRAINT FK_MonAn_ToppingBanRieng FOREIGN KEY (MaTopping) REFERENCES Topping(MaTopping)
);
GO

CREATE UNIQUE INDEX UX_MonAn_ToppingBanRieng
ON MonAn(MaTopping) WHERE MaTopping IS NOT NULL;
GO

CREATE TABLE NguyenLieu (
    MaNguyenLieu  INT IDENTITY(1,1) PRIMARY KEY,
    TenNguyenLieu NVARCHAR(150) NOT NULL UNIQUE,
    DonViTinh     NVARCHAR(20)  NOT NULL,
    SoLuongTon    DECIMAL(18,3) NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0)
);
GO

CREATE TABLE DinhMucKho (
    MaMon        INT NOT NULL,
    MaNguyenLieu INT NOT NULL,
    SoLuong      DECIMAL(18,3) NOT NULL,
    PRIMARY KEY (MaMon, MaNguyenLieu),
    CONSTRAINT FK_DinhMucKho_MonAn FOREIGN KEY (MaMon) REFERENCES MonAn(MaMon) ON DELETE CASCADE,
    CONSTRAINT FK_DinhMucKho_NguyenLieu FOREIGN KEY (MaNguyenLieu) REFERENCES NguyenLieu(MaNguyenLieu)
);
GO

CREATE TABLE Ban (
    MaBan     INT IDENTITY(1,1) PRIMARY KEY,
    TenBan    NVARCHAR(50) NOT NULL,
    KhuVuc    NVARCHAR(50) NOT NULL,
    MaQR      UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT 'Trong' CHECK (TrangThai IN ('Trong','DangDung')),
    DaXoa     BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE PhienBan (
    MaPhien      UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() PRIMARY KEY,
    MaBan        INT NOT NULL,
    ThoiGianMo   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ThoiGianDong DATETIME NULL,
    TrangThai    NVARCHAR(10) NOT NULL DEFAULT 'Mo' CHECK (TrangThai IN ('Mo','Dong')),
    CONSTRAINT FK_PhienBan_Ban FOREIGN KEY (MaBan) REFERENCES Ban(MaBan)
);
GO

-- Sửa lỗi Msg 10609 bằng cách lọc trực tiếp trên TrangThai = 'Mo'
CREATE UNIQUE NONCLUSTERED INDEX UX_PhienBan_MotPhienMo 
ON PhienBan(MaBan) 
WHERE TrangThai = N'Mo';
GO

CREATE TABLE DonHang (
    MaDonHang         BIGINT IDENTITY(1,1) PRIMARY KEY,
    MaPhien           UNIQUEIDENTIFIER NOT NULL,
    ThoiGianTao       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    TrangThai         NVARCHAR(20) NOT NULL DEFAULT 'Nhap' CHECK (TrangThai IN ('Nhap','ChoThanhToan','DaThanhToan','DaHuy')),
    PhuongThuc        NVARCHAR(20) NULL CHECK (PhuongThuc IS NULL OR PhuongThuc IN ('TienMat','ChuyenKhoan')),
    TongTien          DECIMAL(18,0) NOT NULL DEFAULT 0,
    ThoiGianThanhToan DATETIME NULL,
    MaNhanVienThu     INT NULL,
    CONSTRAINT FK_DonHang_PhienBan FOREIGN KEY (MaPhien) REFERENCES PhienBan(MaPhien),
    CONSTRAINT FK_DonHang_TaiKhoan FOREIGN KEY (MaNhanVienThu) REFERENCES TaiKhoan(MaTaiKhoan)
);
GO

CREATE TABLE ChiTietDonHang (
    MaChiTiet BIGINT IDENTITY(1,1) PRIMARY KEY,
    MaDonHang BIGINT NOT NULL,
    MaMon     INT NOT NULL,
    SoLuong   INT NOT NULL CHECK (SoLuong > 0),
    DonGia    DECIMAL(18,0) NOT NULL,
    GhiChu    NVARCHAR(200) NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT 'ChoCheBien' CHECK (TrangThai IN ('ChoCheBien','DangCheBien','SanSangPhucVu','DaPhucVu','DaHuy')),
    CONSTRAINT FK_ChiTiet_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang) ON DELETE CASCADE,
    CONSTRAINT FK_ChiTiet_MonAn FOREIGN KEY (MaMon) REFERENCES MonAn(MaMon)
);
GO

CREATE TABLE ChiTietDonHangTopping (
    MaChiTiet BIGINT NOT NULL,
    MaTopping INT NOT NULL,
    Gia       DECIMAL(18,0) NOT NULL,
    PRIMARY KEY (MaChiTiet, MaTopping),
    CONSTRAINT FK_ChiTietTopping_ChiTiet FOREIGN KEY (MaChiTiet) REFERENCES ChiTietDonHang(MaChiTiet) ON DELETE CASCADE,
    CONSTRAINT FK_ChiTietTopping_Topping FOREIGN KEY (MaTopping) REFERENCES Topping(MaTopping)
);
GO

CREATE TABLE GiaoDichThanhToan (
    MaGiaoDich        NVARCHAR(50) NOT NULL PRIMARY KEY,
    MaDonHang         BIGINT NOT NULL,
    SoTien            DECIMAL(18,0) NOT NULL,
    TrangThai         NVARCHAR(20) NOT NULL DEFAULT 'ChoThanhToan' CHECK (TrangThai IN ('ChoThanhToan','ThanhCong','ThatBai','HetHan')),
    ThoiGianTao       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    HetHanLuc         DATETIME NOT NULL,
    ThoiGianThanhToan DATETIME NULL,
    CONSTRAINT FK_GiaoDich_DonHang FOREIGN KEY (MaDonHang) REFERENCES DonHang(MaDonHang)
);
GO

IF OBJECT_ID(N'dbo.DonHang', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TaiKhoan', N'U') IS NULL
    THROW 50021, N'Hãy chọn database hiện có của dự án Bún Đậu QR.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @KhoaDanhGia INT;
EXEC @KhoaDanhGia = sys.sp_getapplock @Resource = N'BunDauQR.DanhGia',
    @LockMode = N'Exclusive', @LockOwner = N'Transaction', @LockTimeout = 10000;
IF @KhoaDanhGia < 0
    THROW 50022, N'Chưa lấy được khóa cập nhật bảng DanhGia.', 1;

IF OBJECT_ID(N'dbo.DanhGia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DanhGia (
        MaDanhGia       INT IDENTITY(1,1) PRIMARY KEY,
        MaDonHang       BIGINT NOT NULL UNIQUE,
        TenKhachHang    NVARCHAR(100) NULL,
        SoSao           TINYINT NULL CHECK (SoSao BETWEEN 1 AND 5),
        NoiDung         NVARCHAR(500) NULL,
        ThoiGian        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        TrangThai       NVARCHAR(20) NOT NULL DEFAULT N'HienThi' CHECK (TrangThai IN (N'HienThi', N'An')),
        PhanHoi         NVARCHAR(500) NULL,
        ThoiGianPhanHoi DATETIME NULL,
        MaAdminPhanHoi  INT NULL,
        CONSTRAINT FK_DanhGia_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang(MaDonHang) ON DELETE CASCADE,
        CONSTRAINT FK_DanhGia_TaiKhoan FOREIGN KEY (MaAdminPhanHoi) REFERENCES dbo.TaiKhoan(MaTaiKhoan),
        CONSTRAINT CK_DanhGia_CoSaoHoacNoiDung CHECK (SoSao IS NOT NULL OR NULLIF(LTRIM(RTRIM(NoiDung)), N'') IS NOT NULL)
    );
END;

IF COL_LENGTH(N'dbo.DanhGia', N'TenKhachHang') IS NULL
    ALTER TABLE dbo.DanhGia ADD TenKhachHang NVARCHAR(100) NULL;

IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.DanhGia') AND name = N'SoSao' AND is_nullable = 0)
    ALTER TABLE dbo.DanhGia ALTER COLUMN SoSao TINYINT NULL;

IF OBJECT_ID(N'dbo.CK_DanhGia_CoSaoHoacNoiDung', N'C') IS NULL
    ALTER TABLE dbo.DanhGia WITH CHECK ADD CONSTRAINT CK_DanhGia_CoSaoHoacNoiDung
        CHECK (SoSao IS NOT NULL OR NULLIF(LTRIM(RTRIM(NoiDung)), N'') IS NOT NULL);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.DanhGia') AND name = N'IX_DanhGia_TrangThai_ThoiGian')
    CREATE NONCLUSTERED INDEX IX_DanhGia_TrangThai_ThoiGian ON dbo.DanhGia(TrangThai, ThoiGian DESC);

COMMIT TRANSACTION;
GO

CREATE TABLE LichSuKho (
    MaLichSu       BIGINT IDENTITY(1,1) PRIMARY KEY,
    MaNguyenLieu   INT NOT NULL,
    LoaiDieuChinh  NVARCHAR(20) NOT NULL CHECK (LoaiDieuChinh IN ('NhapKho','DieuChinh','TruTheoDon')),
    SoLuongThayDoi DECIMAL(18,3) NOT NULL,
    TonSau         DECIMAL(18,3) NOT NULL,
    DonGia         DECIMAL(18,0) NULL,
    LyDo           NVARCHAR(200) NULL,
    MaTaiKhoan     INT NULL,
    ThoiGian       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_LichSuKho_NguyenLieu FOREIGN KEY (MaNguyenLieu) REFERENCES NguyenLieu(MaNguyenLieu),
    CONSTRAINT FK_LichSuKho_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES TaiKhoan(MaTaiKhoan)
);
GO

-- 3. Chèn Dữ Liệu Mẫu (Đã thêm IDENTITY_INSERT đầy đủ)
INSERT INTO TaiKhoan (TenDangNhap, MatKhauHash, HoTen, VaiTro) VALUES
 ('admin',    'CHANGE_ME', N'Quản trị viên', 'Admin'),
 ('nhanvien', 'CHANGE_ME', N'Nhân viên 01',  'NhanVien'),
 ('bep',      'CHANGE_ME', N'Bếp chính',     'Bep');
GO

SET IDENTITY_INSERT DanhMuc ON;
INSERT INTO DanhMuc (MaDanhMuc, TenDanhMuc) VALUES
(1, N'Bún Đậu Mắm Tôm'),
(2, N'Tràng Đặc Biệt'),
(3, N'Món Thêm (Topping)'),
(4, N'Nước Uống');
SET IDENTITY_INSERT DanhMuc OFF;
GO

SET IDENTITY_INSERT MonAn ON;
INSERT INTO MonAn (MaMon, MaDanhMuc, TenMon, Gia, HinhAnh, HetMon, DaXoa) VALUES
(1, 1, N'Bún đậu thịt', 35000, 'bun_dau_thit.jpg', 0, 0),
(2, 1, N'Bún đậu nem chua', 35000, 'bun_dau_nem.jpg', 0, 0),
(3, 1, N'Bún đậu chả cốm', 35000, 'bun_dau_com.jpg', 0, 0),
(4, 1, N'Bún đậu chay', 25000, 'bun_dau_chay.jpg', 0, 0),
(5, 1, N'Bún đậu 45 (Đậu, thịt, cốm, nem)', 45000, 'bun_dau_45.jpg', 0, 0),
(6, 1, N'Bún đậu 49 (Đậu, thịt, chả ram, dồi sụn, cốm)', 49000, 'bun_dau_49.jpg', 0, 0),
(7, 2, N'Tràng 1 (1 người ăn)', 59000, 'trang_1.jpg', 0, 0),
(8, 2, N'Tràng 2 (2 người ăn)', 109000, 'trang_2.jpg', 0, 0),
(9, 2, N'Tràng 3-4 (Combo gia đình)', 199000, 'trang_3_4.jpg', 0, 0),
(10, 4, N'Nước sấu', 17000, 'nuoc_sau.jpg', 0, 0),
(11, 4, N'Nước mơ', 17000, 'nuoc_mo.jpg', 0, 0),
(12, 4, N'Trà chanh', 12000, 'tra_chanh.jpg', 0, 0),
(13, 4, N'Trà tắc', 12000, 'tra_tac.jpg', 0, 0),
(14, 4, N'Nước ngọt', 15000, 'nuoc_ngot.jpg', 0, 0),
(15, 4, N'Bia Sài Gòn', 18000, 'bia_saigon.jpg', 0, 0);
SET IDENTITY_INSERT MonAn OFF;
GO

SET IDENTITY_INSERT Topping ON;
INSERT INTO Topping (MaTopping, TenTopping, Gia, HinhAnh) VALUES
(1, N'Chả ốc', 30000, N'cha_oc.jpg'),
(2, N'Thịt luộc thêm', 30000, N'thit-bap.jpg'),
(3, N'Bún thêm', 5000, N'bun-la.jpg'),
(4, N'Đậu hũ thêm', 15000, N'dau-hu-chien.jpg'),
(5, N'Bánh tráng', 5000, N'Banh_trang.jpg'),
(6, N'Rau sống thêm', 5000, N'rau_song.jpg'),
(7, N'Chả cốm', 25000, N'cha-com-2.jpg'),
(8, N'Chả ram', 25000, N'Cha_ram.jpg'),
(9, N'Nem chua', 25000, N'nem-chua-ran-1.jpg'),
(10, N'Dồi sụn rán', 25000, N'doi-sun-4.jpg'),
(11, N'Lòng rán', 25000, N'long-ran.jpg'),
(12, N'Chả cua', 30000, N'cha_cua.jpg');
SET IDENTITY_INSERT Topping OFF;
GO

INSERT INTO MonAn (MaDanhMuc, TenMon, Gia, MaTopping)
SELECT 3, TenTopping, Gia, MaTopping FROM Topping;
GO

SET IDENTITY_INSERT NguyenLieu ON;
INSERT INTO NguyenLieu (MaNguyenLieu, TenNguyenLieu, DonViTinh, SoLuongTon) VALUES
(1, N'Bún tươi', N'kg', 100.000),
(2, N'Đậu hũ', N'miếng', 200.000),
(3, N'Thịt chân giò/ba chỉ', N'kg', 50.000),
(4, N'Chả cốm', N'kg', 30.000),
(5, N'Nem chua', N'chục', 25.000),
(6, N'Dồi sụn', N'kg', 30.000),
(7, N'Lòng non/lòng rán', N'kg', 25.000),
(8, N'Rau sống các loại', N'kg', 40.000),
(9, N'Mắm tôm', N'lít', 15.000);
SET IDENTITY_INSERT NguyenLieu OFF;
GO

SET IDENTITY_INSERT Ban ON;
INSERT INTO Ban (MaBan, TenBan, KhuVuc, TrangThai, DaXoa) VALUES
(1, N'Bàn 01', N'Tầng 1 - Trong nhà', N'Trong', 0),
(2, N'Bàn 02', N'Tầng 1 - Trong nhà', N'Trong', 0),
(3, N'Bàn 08', N'Tầng 1 - Dine-in', N'DangDung', 0),
(4, N'Bàn 09', N'Tầng 2 - Máy lạnh', N'Trong', 0);
SET IDENTITY_INSERT Ban OFF;
GO

INSERT INTO PhienBan (MaPhien, MaBan, TrangThai) VALUES
('A1111111-2222-3333-4444-555555555555', 3, 'Mo');
GO

-- Khắc phục lỗi Msg 544 bằng cách bật IDENTITY_INSERT cho bảng DonHang
SET IDENTITY_INSERT DonHang ON;
INSERT INTO DonHang (MaDonHang, MaPhien, TrangThai, PhuongThuc, TongTien) VALUES
(1, 'A1111111-2222-3333-4444-555555555555', N'ChoThanhToan', N'ChuyenKhoan', 143000);
SET IDENTITY_INSERT DonHang OFF;
GO

INSERT INTO ChiTietDonHang (MaDonHang, MaMon, SoLuong, DonGia, GhiChu, TrangThai) VALUES
(1, 8, 1, 109000, N'Tràng 2 người ăn, nhiều mắm tôm, ít cay', N'DaPhucVu'),
(1, 10, 2, 17000, N'Đá riêng', N'DaPhucVu');
GO

INSERT INTO LichSuKho (MaNguyenLieu, LoaiDieuChinh, SoLuongThayDoi, TonSau, DonGia, LyDo, MaTaiKhoan) VALUES
(1, 'NhapKho', 100.000, 100.000, 12000, N'Nhập bún tươi buổi sáng', 1),
(2, 'NhapKho', 200.000, 200.000, 3000, N'Nhập đậu hũ sống', 1),
(3, 'NhapKho', 50.000, 50.000, 110000, N'Nhập thịt ba chỉ/chân giò', 1);
GO

-- BEGIN CapNhatCauTrucTopping
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @KetQuaKhoa INT;
    EXEC @KetQuaKhoa = sys.sp_getapplock
        @Resource = N'BunDauQR.CapNhatCauTrucTopping', @LockMode = N'Exclusive',
        @LockOwner = N'Transaction', @LockTimeout = 10000;
    IF @KetQuaKhoa < 0
        THROW 50002, N'Không lấy được khóa cập nhật topping.', 1;

    SET ANSI_NULLS ON;
    SET ANSI_PADDING ON;
    SET ANSI_WARNINGS ON;
    SET ARITHABORT ON;
    SET CONCAT_NULL_YIELDS_NULL ON;
    SET QUOTED_IDENTIFIER ON;
    SET NUMERIC_ROUNDABORT OFF;

    IF COL_LENGTH(N'dbo.MonAn', N'MaTopping') IS NULL
    BEGIN
        ALTER TABLE dbo.MonAn ADD MaTopping INT NULL;
        EXEC sys.sp_executesql N'
            ALTER TABLE dbo.MonAn ADD CONSTRAINT FK_MonAn_ToppingBanRieng
                FOREIGN KEY (MaTopping) REFERENCES dbo.Topping(MaTopping);
            CREATE UNIQUE INDEX UX_MonAn_ToppingBanRieng
                ON dbo.MonAn(MaTopping) WHERE MaTopping IS NOT NULL;';
    END;

    DECLARE @MaDanhMuc INT;
    SELECT TOP (1) @MaDanhMuc = MaDanhMuc
    FROM dbo.DanhMuc
    WHERE TenDanhMuc LIKE N'%Topping%' OR TenDanhMuc LIKE N'%Món thêm%'
    ORDER BY CASE WHEN TenDanhMuc LIKE N'%Topping%' THEN 0 ELSE 1 END, MaDanhMuc;

    IF @MaDanhMuc IS NULL
    BEGIN
        INSERT dbo.DanhMuc (TenDanhMuc) VALUES (N'Topping');
        SET @MaDanhMuc = CONVERT(INT, SCOPE_IDENTITY());
    END;

    IF COL_LENGTH(N'dbo.Topping', N'MaMon') IS NOT NULL
    BEGIN
        DECLARE @DropForeignKeys NVARCHAR(MAX);
        SELECT @DropForeignKeys = STRING_AGG(
            CONVERT(NVARCHAR(MAX), N'ALTER TABLE dbo.Topping DROP CONSTRAINT ' + QUOTENAME(k.name)), N';')
        FROM sys.foreign_keys k
        WHERE k.parent_object_id = OBJECT_ID(N'dbo.Topping')
          AND EXISTS (
              SELECT 1 FROM sys.foreign_key_columns kc
              WHERE kc.constraint_object_id = k.object_id
                AND COL_NAME(kc.parent_object_id, kc.parent_column_id) = N'MaMon'
          );
        IF @DropForeignKeys IS NOT NULL EXEC sys.sp_executesql @DropForeignKeys;
        ALTER TABLE dbo.Topping DROP COLUMN MaMon;
    END;

    EXEC sys.sp_executesql N'
        IF NOT EXISTS (SELECT 1 FROM dbo.Topping)
        BEGIN
            ;WITH ToppingCu AS (
                SELECT LEFT(TenMon, 100) AS TenTopping, Gia,
                       ROW_NUMBER() OVER (PARTITION BY LEFT(TenMon, 100) ORDER BY MaMon) AS ThuTu
                FROM dbo.MonAn
                WHERE MaDanhMuc = @MaDanhMuc AND DaXoa = 0
            )
            INSERT dbo.Topping (TenTopping, Gia)
            SELECT TenTopping, Gia FROM ToppingCu WHERE ThuTu = 1;

            IF NOT EXISTS (SELECT 1 FROM dbo.Topping)
                INSERT dbo.Topping (TenTopping, Gia) VALUES
                    (N''Chả ốc'', 30000),
                    (N''Thịt luộc thêm'', 30000),
                    (N''Bún thêm'', 5000),
                    (N''Đậu hũ thêm'', 15000),
                    (N''Bánh tráng'', 5000),
                    (N''Rau sống thêm'', 5000),
                    (N''Chả cốm'', 25000),
                    (N''Chả ram'', 25000),
                    (N''Nem chua'', 25000),
                    (N''Dồi sụn rán'', 25000),
                    (N''Lòng rán'', 25000),
                    (N''Chả cua'', 30000);
        END;

        ;WITH MonCu AS (
            SELECT MaMon, LEFT(TenMon, 100) AS TenTopping,
                   ROW_NUMBER() OVER (PARTITION BY LEFT(TenMon, 100) ORDER BY MaMon) AS ThuTu
            FROM dbo.MonAn
            WHERE MaDanhMuc = @MaDanhMuc AND MaTopping IS NULL AND DaXoa = 0
        ), ToppingMoi AS (
            SELECT t.MaTopping, t.TenTopping,
                   ROW_NUMBER() OVER (PARTITION BY t.TenTopping ORDER BY t.MaTopping) AS ThuTu
            FROM dbo.Topping t
            WHERE NOT EXISTS (SELECT 1 FROM dbo.MonAn m WHERE m.MaTopping = t.MaTopping)
        )
        UPDATE m SET MaTopping = t.MaTopping
        FROM dbo.MonAn m
        JOIN MonCu c ON c.MaMon = m.MaMon AND c.ThuTu = 1
        JOIN ToppingMoi t ON t.TenTopping = c.TenTopping AND t.ThuTu = 1;

        INSERT dbo.MonAn (MaDanhMuc, TenMon, Gia, MaTopping)
        SELECT @MaDanhMuc, t.TenTopping, t.Gia, t.MaTopping
        FROM dbo.Topping t
        WHERE NOT EXISTS (SELECT 1 FROM dbo.MonAn m WHERE m.MaTopping = t.MaTopping);

        IF NOT EXISTS (SELECT 1 FROM dbo.MonAn WHERE MaTopping IS NOT NULL AND DaXoa = 0)
            UPDATE dbo.MonAn SET DaXoa = 0 WHERE MaTopping IS NOT NULL;',
        N'@MaDanhMuc INT', @MaDanhMuc = @MaDanhMuc;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
-- END CapNhatCauTrucTopping
GO

-- BEGIN CapNhatAnhTopping
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @KetQuaKhoa INT;
    EXEC @KetQuaKhoa = sys.sp_getapplock
        @Resource = N'BunDauQR.CapNhatAnhTopping', @LockMode = N'Exclusive',
        @LockOwner = N'Transaction', @LockTimeout = 10000;
    IF @KetQuaKhoa < 0
        THROW 50002, N'Không lấy được khóa cập nhật topping.', 1;

    IF COL_LENGTH(N'dbo.Topping', N'HinhAnh') IS NULL
        ALTER TABLE dbo.Topping ADD HinhAnh NVARCHAR(255) NULL;

    EXEC sys.sp_executesql N'
        UPDATE t
        SET HinhAnh = COALESCE(NULLIF(LTRIM(RTRIM(m.HinhAnh)), N''''), a.HinhAnh)
        FROM dbo.Topping t
        LEFT JOIN dbo.MonAn m ON m.MaTopping = t.MaTopping
        LEFT JOIN (VALUES
                (N''Chả ốc'', N''cha_oc.jpg''),
                (N''Thịt luộc thêm'', N''thit-bap.jpg''),
                (N''Bún thêm'', N''bun-la.jpg''),
                (N''Đậu hũ thêm'', N''dau-hu-chien.jpg''),
                (N''Bánh tráng'', N''Banh_trang.jpg''),
                (N''Rau sống thêm'', N''rau_song.jpg''),
                (N''Chả cốm'', N''cha-com-2.jpg''),
                (N''Chả ram'', N''Cha_ram.jpg''),
                (N''Nem chua'', N''nem-chua-ran-1.jpg''),
                (N''Dồi sụn rán'', N''doi-sun-4.jpg''),
                (N''Lòng rán'', N''long-ran.jpg''),
                (N''Chả cua'', N''cha_cua.jpg'')
        ) a(TenTopping, HinhAnh) ON a.TenTopping = t.TenTopping
        WHERE NULLIF(LTRIM(RTRIM(t.HinhAnh)), N'''') IS NULL
          AND (NULLIF(LTRIM(RTRIM(m.HinhAnh)), N'''') IS NOT NULL OR a.HinhAnh IS NOT NULL);';

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
-- END CapNhatAnhTopping
GO
