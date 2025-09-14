USE QuanLyKhoNhaHang;
GO

-- 1. Bảng người dùng
CREATE TABLE Users (
    UserId INT IDENTITY PRIMARY KEY,
    Username NVARCHAR(50) UNIQUE NOT NULL,
    Password NVARCHAR(50) NOT NULL,   -- demo, lưu plain text. Thực tế nên HASH
    FullName NVARCHAR(100),
    Role INT NOT NULL,                -- 1 = Quản lý kho, 2 = User thường
    IsActive BIT NOT NULL DEFAULT 1
);

INSERT INTO Users(Username, Password, FullName, Role)
VALUES
(N'admin', '123456', N'Người quản lý kho', 1),
(N'user01', '123456', N'Người dùng thường', 2);

-- Thủ tục đăng nhập
CREATE OR ALTER PROCEDURE sp_LoginSimple
    @Username NVARCHAR(50),
    @Password NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT UserId, Username, FullName, Role
    FROM Users
    WHERE Username=@Username
      AND Password=@Password
      AND IsActive=1;
END;
GO


-- 2. Danh mục
CREATE TABLE Kho(
  KhoId INT IDENTITY PRIMARY KEY,
  MaKho NVARCHAR(32) UNIQUE NOT NULL,
  TenKho NVARCHAR(128) NOT NULL,
  TrangThai NVARCHAR(32) CHECK (TrangThai IN(N'Hoạt động', N'Ngưng')) NOT NULL DEFAULT N'Hoạt động',
  CreatedBy INT NULL FOREIGN KEY REFERENCES Users(UserId),
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  UpdatedAt DATETIME2 NULL
);

-- Tự động cập nhật UpdatedAt khi sửa
CREATE OR ALTER TRIGGER trg_Kho_UpdatedAt
ON dbo.Kho
AFTER UPDATE
AS
BEGIN
  SET NOCOUNT ON;
  UPDATE k SET UpdatedAt = SYSUTCDATETIME()
  FROM dbo.Kho k
  JOIN inserted i ON i.KhoId = k.KhoId;
END
GO

-- Danh sách + tìm kiếm
CREATE OR ALTER PROCEDURE sp_Kho_List
  @Keyword NVARCHAR(128) = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SELECT KhoId, MaKho, TenKho, TrangThai, CreatedAt, UpdatedAt
  FROM dbo.Kho
  WHERE @Keyword IS NULL
     OR MaKho  LIKE N'%'+@Keyword+N'%'
     OR TenKho LIKE N'%'+@Keyword+N'%'
  ORDER BY KhoId DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_Kho_Insert
  @MaKho NVARCHAR(32),
  @TenKho NVARCHAR(128),
  @TrangThai NVARCHAR(32),
  @CreatedBy INT = NULL
AS
BEGIN
  SET NOCOUNT ON;
  BEGIN TRY
      BEGIN TRAN;

      INSERT dbo.Kho(MaKho,TenKho,TrangThai,CreatedBy)
      VALUES(@MaKho,@TenKho,@TrangThai,@CreatedBy);

      SELECT SCOPE_IDENTITY() AS NewId;

      COMMIT TRAN;
  END TRY
  BEGIN CATCH
      IF @@TRANCOUNT > 0 ROLLBACK TRAN;
      THROW;
  END CATCH
END
GO


-- Sửa
CREATE OR ALTER PROCEDURE sp_Kho_Update
  @KhoId INT,
  @MaKho NVARCHAR(32),
  @TenKho NVARCHAR(128),
  @TrangThai NVARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- Kiểm tra trùng MaKho (không tính bản ghi hiện tại)
        IF EXISTS (SELECT 1 FROM dbo.Kho WHERE MaKho=@MaKho AND KhoId<>@KhoId)
        BEGIN
            RAISERROR (N'Mã kho đã tồn tại, vui lòng nhập mã khác!',16,1);
            ROLLBACK TRAN;
            RETURN;
        END

        UPDATE dbo.Kho
        SET MaKho=@MaKho,
            TenKho=@TenKho,
            TrangThai=@TrangThai
        WHERE KhoId=@KhoId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END
GO

-- Xoá (chặn nếu đã phát sinh giao dịch tồn/nhập/xuất)
CREATE OR ALTER PROCEDURE sp_Kho_Delete
  @KhoId INT
AS
BEGIN
  SET NOCOUNT ON;
  BEGIN TRY
      BEGIN TRAN;

      IF EXISTS (SELECT 1 FROM dbo.TonKho WHERE KhoId=@KhoId)
         OR EXISTS (SELECT 1 FROM dbo.PhieuNhap WHERE KhoId=@KhoId)
         OR EXISTS (SELECT 1 FROM dbo.PhieuXuat WHERE KhoId=@KhoId)
      BEGIN
         RAISERROR (N'Kho đã phát sinh giao dịch. Không thể xoá.',16,1);
         ROLLBACK TRAN;
         RETURN;
      END

      DELETE dbo.Kho WHERE KhoId=@KhoId;

      COMMIT TRAN;
  END TRY
  BEGIN CATCH
      IF @@TRANCOUNT > 0 ROLLBACK TRAN;
      THROW;
  END CATCH
END
GO
-- Function kiểm tra MaKho tồn tại
CREATE OR ALTER FUNCTION fn_Kho_Exists(@MaKho NVARCHAR(32))
RETURNS BIT
AS
BEGIN
    DECLARE @Result BIT = 0;
    IF EXISTS (SELECT 1 FROM dbo.Kho WHERE MaKho=@MaKho)
        SET @Result = 1;
    RETURN @Result;
END
GO


CREATE TABLE NhomHang(
  NhomId INT IDENTITY PRIMARY KEY,
  MaNhom NVARCHAR(32) UNIQUE NOT NULL,
  TenNhom NVARCHAR(128) NOT NULL,
  MoTa NVARCHAR(512) NULL,
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  UpdatedAt DATETIME2 NULL
);
GO
---sau này không cần đưa vào đồ án
ALTER TABLE NhomHang
ADD CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NULL;
	---sau này không cần đưa vào đồ án


	-- Function kiểm tra tồn tại mã nhóm
CREATE OR ALTER FUNCTION fn_CheckMaNhom(@MaNhom NVARCHAR(32))
RETURNS BIT
AS
BEGIN
    RETURN IIF(EXISTS(SELECT 1 FROM NhomHang WHERE MaNhom=@MaNhom), 1, 0);
END;
GO

-- Trigger cập nhật UpdatedAt khi sửa
CREATE OR ALTER TRIGGER trg_NhomHang_Update
ON NhomHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE NhomHang
    SET UpdatedAt = SYSUTCDATETIME()
    FROM NhomHang nh
    INNER JOIN inserted i ON nh.NhomId = i.NhomId;
END;
GO

-- Procedure thêm nhóm (có transaction + check function)
CREATE OR ALTER PROCEDURE sp_NhomHang_Insert
    @MaNhom NVARCHAR(32),
    @TenNhom NVARCHAR(128),
    @MoTa NVARCHAR(512) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;
    IF dbo.fn_CheckMaNhom(@MaNhom)=1
    BEGIN
        RAISERROR(N'Mã nhóm đã tồn tại',16,1);
        ROLLBACK;
        RETURN;
    END

    INSERT INTO NhomHang(MaNhom,TenNhom,MoTa)
    VALUES(@MaNhom,@TenNhom,@MoTa);

    COMMIT;
END;
GO

-- Procedure sửa
CREATE OR ALTER PROCEDURE sp_NhomHang_Update
    @NhomId INT,
    @MaNhom NVARCHAR(32),
    @TenNhom NVARCHAR(128),
    @MoTa NVARCHAR(512)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;
    UPDATE NhomHang
    SET MaNhom=@MaNhom, TenNhom=@TenNhom, MoTa=@MoTa
    WHERE NhomId=@NhomId;

    COMMIT;
END;
GO

-- Procedure xóa
CREATE OR ALTER PROCEDURE sp_NhomHang_Delete
    @NhomId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRAN;
    DELETE FROM NhomHang WHERE NhomId=@NhomId;
    COMMIT;
END;
GO

-- Procedure tìm kiếm
CREATE OR ALTER PROCEDURE sp_NhomHang_Search
    @Keyword NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM NhomHang
    WHERE TenNhom LIKE '%' + @Keyword + '%';
END;
GO
-- 4. Nhà cung cấp
CREATE TABLE NhaCungCap(
  NCCId INT IDENTITY PRIMARY KEY,
  MaNCC NVARCHAR(32) UNIQUE NOT NULL,
  TenNCC NVARCHAR(256) NOT NULL,
  NguoiLienHe NVARCHAR(128) NULL,
  DiaChi NVARCHAR(256) NULL,
  DienThoai NVARCHAR(32) NULL,
  Email NVARCHAR(128) NULL
);
ALTER TABLE NhaCungCap
ADD CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NULL; 


CREATE OR ALTER TRIGGER trg_NCC_Update
ON NhaCungCap
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE NhaCungCap
    SET UpdatedAt = SYSUTCDATETIME()
    FROM NhaCungCap n
    JOIN inserted i ON n.NCCId = i.NCCId;
END;
-- Thêm
CREATE OR ALTER PROCEDURE sp_NCC_Insert
    @MaNCC NVARCHAR(32),
    @TenNCC NVARCHAR(256),
    @NguoiLienHe NVARCHAR(128),
    @DiaChi NVARCHAR(256),
    @DienThoai NVARCHAR(32),
    @Email NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        IF dbo.fn_NCC_Exists(@MaNCC) = 1
        BEGIN
            RAISERROR(N'Mã NCC đã tồn tại',16,1);
            ROLLBACK TRAN;
            RETURN;
        END

        INSERT INTO NhaCungCap(MaNCC, TenNCC, NguoiLienHe, DiaChi, DienThoai, Email)
        VALUES(@MaNCC, @TenNCC, @NguoiLienHe, @DiaChi, @DienThoai, @Email);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Sửa
CREATE OR ALTER PROCEDURE sp_NCC_Update
    @NCCId INT,
    @MaNCC NVARCHAR(32),
    @TenNCC NVARCHAR(256),
    @NguoiLienHe NVARCHAR(128),
    @DiaChi NVARCHAR(256),
    @DienThoai NVARCHAR(32),
    @Email NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- Kiểm tra trùng mã nhưng bỏ qua chính nó
        IF EXISTS (SELECT 1 FROM dbo.NhaCungCap 
                   WHERE MaNCC = @MaNCC AND NCCId <> @NCCId)
        BEGIN
            RAISERROR(N'Mã NCC đã tồn tại cho nhà cung cấp khác',16,1);
            ROLLBACK TRAN;
            RETURN;
        END

        UPDATE NhaCungCap
        SET MaNCC=@MaNCC, TenNCC=@TenNCC, NguoiLienHe=@NguoiLienHe,
            DiaChi=@DiaChi, DienThoai=@DienThoai, Email=@Email
        WHERE NCCId=@NCCId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Xóa
CREATE OR ALTER PROCEDURE sp_NCC_Delete
    @NCCId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- Có thể chặn xóa nếu đã được dùng trong bảng HangHoa
        IF EXISTS (SELECT 1 FROM dbo.HangHoa WHERE NCCId=@NCCId)
        BEGIN
            RAISERROR(N'Nhà cung cấp đã được dùng trong Hàng Hóa, không thể xóa',16,1);
            ROLLBACK TRAN;
            RETURN;
        END

        DELETE FROM NhaCungCap WHERE NCCId=@NCCId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Tìm kiếm
CREATE OR ALTER PROCEDURE sp_NCC_Search
    @Keyword NVARCHAR(128)
AS
BEGIN
    SELECT * 
    FROM NhaCungCap
    WHERE TenNCC LIKE '%' + @Keyword + '%'
       OR MaNCC LIKE '%' + @Keyword + '%';
END;
GO

-- Function kiểm tra MaNCC tồn tại
CREATE OR ALTER FUNCTION fn_NCC_Exists(@MaNCC NVARCHAR(32))
RETURNS BIT
AS
BEGIN
    DECLARE @Result BIT = 0;
    IF EXISTS (SELECT 1 FROM dbo.NhaCungCap WHERE MaNCC = @MaNCC)
        SET @Result = 1;
    RETURN @Result;
END;
GO


-- 5. Hàng hóa
CREATE TABLE HangHoa(
  HangId INT IDENTITY PRIMARY KEY,
  NhomId INT NOT NULL FOREIGN KEY REFERENCES NhomHang(NhomId),
  TenHang NVARCHAR(256) NOT NULL,
  NCCId INT NULL FOREIGN KEY REFERENCES NhaCungCap(NCCId),
  DonGiaNhap DECIMAL(18,2) NOT NULL DEFAULT 0,  
  DonGiaXuat DECIMAL(18,2) NOT NULL DEFAULT 0
);
ALTER TABLE HangHoa
ADD CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NULL;

-- Thêm hàng hóa
CREATE OR ALTER PROCEDURE sp_HangHoa_Insert
    @NhomId INT, 
    @TenHang NVARCHAR(256), 
    @NCCId INT = NULL,
    @DonGiaNhap DECIMAL(18,2), 
    @DonGiaXuat DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        IF dbo.fn_CheckTenHang(@TenHang) = 1
        BEGIN
            RAISERROR(N'Tên hàng đã tồn tại',16,1);
            ROLLBACK TRAN; RETURN;
        END

        INSERT INTO HangHoa(NhomId, TenHang, NCCId, DonGiaNhap, DonGiaXuat)
        VALUES(@NhomId,@TenHang,@NCCId,@DonGiaNhap,@DonGiaXuat);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END
GO

-- Cập nhật hàng hóa
CREATE OR ALTER PROCEDURE sp_HangHoa_Update
    @HangId INT,
    @NhomId INT,
    @TenHang NVARCHAR(256),
    @NCCId INT = NULL,
    @DonGiaNhap DECIMAL(18,2),
    @DonGiaXuat DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        IF EXISTS(SELECT 1 FROM HangHoa WHERE TenHang=@TenHang AND HangId<>@HangId)
        BEGIN
            RAISERROR(N'Tên hàng đã tồn tại',16,1);
            ROLLBACK TRAN; RETURN;
        END

        UPDATE HangHoa
        SET NhomId=@NhomId, TenHang=@TenHang, NCCId=@NCCId,
            DonGiaNhap=@DonGiaNhap, DonGiaXuat=@DonGiaXuat
        WHERE HangId=@HangId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Xóa hàng hóa
CREATE OR ALTER PROCEDURE sp_HangHoa_Delete
    @HangId INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DELETE FROM HangHoa WHERE HangId=@HangId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- Tìm kiếm hàng hóa
CREATE OR ALTER PROCEDURE sp_HangHoa_Search
    @Keyword NVARCHAR(256)
AS
BEGIN
    SELECT h.HangId, h.TenHang, nh.TenNhom, ncc.TenNCC, 
           h.DonGiaNhap, h.DonGiaXuat, h.CreatedAt, h.UpdatedAt
    FROM HangHoa h
    JOIN NhomHang nh ON h.NhomId=nh.NhomId
    LEFT JOIN NhaCungCap ncc ON h.NCCId=ncc.NCCId
    WHERE h.TenHang LIKE '%' + @Keyword + '%'
       OR nh.TenNhom LIKE '%' + @Keyword + '%'
       OR ncc.TenNCC LIKE '%' + @Keyword + '%';
END;
GO

CREATE OR ALTER FUNCTION fn_CheckTenHang(@TenHang NVARCHAR(256))
RETURNS BIT
AS
BEGIN
    RETURN IIF(EXISTS(SELECT 1 FROM HangHoa WHERE TenHang = @TenHang), 1, 0);
END;
GO

CREATE OR ALTER TRIGGER trg_HangHoa_Update
ON HangHoa
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE HangHoa
    SET UpdatedAt = SYSUTCDATETIME()
    FROM HangHoa h
    INNER JOIN inserted i ON h.HangId = i.HangId;
END;
GO

-- 6. Nhân viên lấy hàng
CREATE TABLE NhanVienLayHang(
  NVId INT IDENTITY PRIMARY KEY,
  MaNV NVARCHAR(32) UNIQUE NOT NULL,
  TenNV NVARCHAR(128) NOT NULL,
  TinhTrang NVARCHAR(32) CHECK (TinhTrang IN(N'Đang làm', N'Nghỉ')) NOT NULL DEFAULT N'Đang làm',
  SoDienThoai NVARCHAR(32) NULL
);
-- 2. Trigger: tự động cập nhật UpdatedAt khi UPDATE
CREATE OR ALTER TRIGGER trg_NhanVien_Update
ON NhanVienLayHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE n
    SET UpdatedAt = SYSUTCDATETIME()
    FROM NhanVienLayHang n
    INNER JOIN inserted i ON n.NVId = i.NVId;
END;
GO

-- 3. Function: kiểm tra trùng mã nhân viên
CREATE OR ALTER FUNCTION fn_CheckMaNV(@MaNV NVARCHAR(32))
RETURNS BIT
AS
BEGIN
    RETURN IIF(EXISTS(SELECT 1 FROM NhanVienLayHang WHERE MaNV=@MaNV), 1, 0);
END;
GO
-- 4. Thêm nhân viên (có Transaction + kiểm tra trùng)
CREATE OR ALTER PROCEDURE sp_ThemNhanVien
    @MaNV NVARCHAR(32),
    @TenNV NVARCHAR(128),
    @TinhTrang NVARCHAR(32),
    @SoDienThoai NVARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF dbo.fn_CheckMaNV(@MaNV) = 1
        BEGIN
            RAISERROR(N'Mã nhân viên đã tồn tại',16,1);
            ROLLBACK TRAN;
            RETURN;
        END

        INSERT INTO NhanVienLayHang(MaNV, TenNV, TinhTrang, SoDienThoai)
        VALUES(@MaNV, @TenNV, @TinhTrang, @SoDienThoai);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- 5. Sửa nhân viên (Transaction)
CREATE OR ALTER PROCEDURE sp_SuaNhanVien
    @NVId INT,
    @MaNV NVARCHAR(32),
    @TenNV NVARCHAR(128),
    @TinhTrang NVARCHAR(32),
    @SoDienThoai NVARCHAR(32)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE NhanVienLayHang
        SET MaNV=@MaNV, TenNV=@TenNV, TinhTrang=@TinhTrang, SoDienThoai=@SoDienThoai
        WHERE NVId=@NVId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

-- 6. Xóa nhân viên (Transaction)
CREATE OR ALTER PROCEDURE sp_XoaNhanVien
    @NVId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DELETE FROM NhanVienLayHang WHERE NVId=@NVId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO

DROP PROCEDURE sp_TimNhanVien;
-- 7. Tìm kiếm nhân viên
CREATE OR ALTER PROCEDURE sp_TimNhanVien
    @Keyword NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM NhanVienLayHang
    WHERE TenNV LIKE '%' + @Keyword + '%'
       OR MaNV LIKE '%' + @Keyword + '%';
END;
GO
-- 7. Tồn kho
CREATE TABLE TonKho(
  KhoId INT NOT NULL FOREIGN KEY REFERENCES Kho(KhoId),
  HangId INT NOT NULL FOREIGN KEY REFERENCES HangHoa(HangId),
  SoLuong DECIMAL(18,3) NOT NULL DEFAULT 0,
  PRIMARY KEY(KhoId, HangId)
);

-- 8. Phiếu nhập
CREATE TABLE PhieuNhap(
  PNId INT IDENTITY PRIMARY KEY,
  MaPN NVARCHAR(32) UNIQUE NOT NULL,
  NgayNhap DATE NOT NULL,
  KhoId INT NOT NULL FOREIGN KEY REFERENCES Kho(KhoId),
  NCCId INT NOT NULL FOREIGN KEY REFERENCES NhaCungCap(NCCId),
  TongChi DECIMAL(18,2) NOT NULL DEFAULT 0,
  GhiChu NVARCHAR(512) NULL,
  CreatedBy INT NULL FOREIGN KEY REFERENCES Users(UserId),
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE PhieuNhapCT(
  PNCTId INT IDENTITY PRIMARY KEY,
  PNId INT NOT NULL FOREIGN KEY REFERENCES PhieuNhap(PNId) ON DELETE CASCADE,
  HangId INT NOT NULL FOREIGN KEY REFERENCES HangHoa(HangId),
  SoLuong DECIMAL(18,3) NOT NULL CHECK(SoLuong>0),
  DonGia DECIMAL(18,2) NOT NULL CHECK(DonGia>=0),
  ThanhTien AS (SoLuong*DonGia) PERSISTED
);

-- Bảng tạm để truyền chi tiết phiếu nhập từ WinForms
-- 1. Xóa các procedure có tham chiếu tới PNCT_Type
DROP PROCEDURE IF EXISTS sp_PhieuNhap_Insert;
DROP PROCEDURE IF EXISTS sp_PhieuNhap_Update;
GO

-- 2. Xóa type
IF TYPE_ID(N'dbo.PNCT_Type') IS NOT NULL
    DROP TYPE dbo.PNCT_Type;
GO

-- 3. Tạo lại type
CREATE TYPE dbo.PNCT_Type AS TABLE
(
    HangId INT NOT NULL,
    SoLuong DECIMAL(18,3) NOT NULL
);
GO
-- Thêm phiếu nhập + chi tiết
CREATE OR ALTER PROCEDURE sp_PhieuNhap_Insert
    @MaPN NVARCHAR(32),
    @NgayNhap DATE,
    @KhoId INT,
    @NCCId INT,
    @GhiChu NVARCHAR(512) = NULL,
    @CreatedBy INT = NULL,
    @ChiTiet dbo.PNCT_Type READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @NewPNId INT;

        INSERT INTO PhieuNhap(MaPN, NgayNhap, KhoId, NCCId, GhiChu, CreatedBy)
        VALUES(@MaPN, @NgayNhap, @KhoId, @NCCId, @GhiChu, @CreatedBy);

        SET @NewPNId = SCOPE_IDENTITY();

        -- Thêm chi tiết: DonGia lấy từ HangHoa
        INSERT INTO PhieuNhapCT(PNId, HangId, SoLuong, DonGia)
        SELECT @NewPNId, c.HangId, c.SoLuong, h.DonGiaNhap
        FROM @ChiTiet c
        JOIN HangHoa h ON c.HangId = h.HangId;

        -- Cập nhật tổng chi
        UPDATE PhieuNhap
        SET TongChi = (SELECT SUM(SoLuong*DonGia) FROM PhieuNhapCT WHERE PNId=@NewPNId)
        WHERE PNId=@NewPNId;

        -- Cập nhật tồn kho
        MERGE TonKho AS t
        USING (SELECT @KhoId AS KhoId, HangId, SoLuong FROM @ChiTiet) AS s
        ON t.KhoId=s.KhoId AND t.HangId=s.HangId
        WHEN MATCHED THEN UPDATE SET t.SoLuong = t.SoLuong + s.SoLuong
        WHEN NOT MATCHED THEN INSERT (KhoId, HangId, SoLuong) VALUES(s.KhoId, s.HangId, s.SoLuong);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuNhap_Update
    @PNId INT,
    @NgayNhap DATE,
    @KhoId INT,
    @NCCId INT,
    @GhiChu NVARCHAR(512),
    @ChiTiet dbo.PNCT_Type READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        UPDATE PhieuNhap
        SET NgayNhap=@NgayNhap, KhoId=@KhoId, NCCId=@NCCId, GhiChu=@GhiChu
        WHERE PNId=@PNId;

        -- Trả tồn kho về trước khi xóa chi tiết cũ
        UPDATE t
        SET t.SoLuong = t.SoLuong - c.SoLuong
        FROM TonKho t
        JOIN PhieuNhapCT c ON t.KhoId= (SELECT KhoId FROM PhieuNhap WHERE PNId=@PNId) AND t.HangId=c.HangId
        WHERE c.PNId=@PNId;

        -- Xóa chi tiết cũ
        DELETE FROM PhieuNhapCT WHERE PNId=@PNId;

        -- Thêm chi tiết mới
        INSERT INTO PhieuNhapCT(PNId, HangId, SoLuong, DonGia)
		SELECT @PNId, c.HangId, c.SoLuong, h.DonGiaNhap
		FROM @ChiTiet c
		JOIN HangHoa h ON c.HangId = h.HangId;

        -- Cập nhật tổng chi
        UPDATE PhieuNhap
        SET TongChi = (SELECT SUM(SoLuong*DonGia) FROM PhieuNhapCT WHERE PNId=@PNId)
        WHERE PNId=@PNId;

        -- Cộng lại tồn kho
        MERGE TonKho AS t
        USING (SELECT KhoId=@KhoId, HangId, SoLuong FROM @ChiTiet) AS s
        ON t.KhoId=s.KhoId AND t.HangId=s.HangId
        WHEN MATCHED THEN UPDATE SET t.SoLuong = t.SoLuong + s.SoLuong
        WHEN NOT MATCHED THEN INSERT (KhoId, HangId, SoLuong) VALUES(s.KhoId, s.HangId, s.SoLuong);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuNhap_Delete
    @PNId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @KhoId INT;
        SELECT @KhoId=KhoId FROM PhieuNhap WHERE PNId=@PNId;

        -- Trừ tồn kho
        UPDATE t
        SET t.SoLuong = t.SoLuong - c.SoLuong
        FROM TonKho t
        JOIN PhieuNhapCT c ON t.KhoId=@KhoId AND t.HangId=c.HangId
        WHERE c.PNId=@PNId;

        DELETE FROM PhieuNhap WHERE PNId=@PNId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuNhap_List
    @Keyword NVARCHAR(128)=NULL
AS
BEGIN
    SELECT p.PNId, p.MaPN, p.NgayNhap, k.TenKho, ncc.TenNCC, p.TongChi, p.GhiChu, p.CreatedAt
    FROM PhieuNhap p
    JOIN Kho k ON p.KhoId=k.KhoId
    JOIN NhaCungCap ncc ON p.NCCId=ncc.NCCId
    WHERE @Keyword IS NULL
       OR p.MaPN LIKE N'%'+@Keyword+N'%'
       OR k.TenKho LIKE N'%'+@Keyword+N'%'
       OR ncc.TenNCC LIKE N'%'+@Keyword+N'%'
    ORDER BY p.PNId DESC;
END
GO

-- 9. Phiếu xuất
CREATE TABLE PhieuXuat(
  PXId INT IDENTITY PRIMARY KEY,
  MaPX NVARCHAR(32) UNIQUE NOT NULL,
  NgayXuat DATE NOT NULL,
  KhoId INT NOT NULL FOREIGN KEY REFERENCES Kho(KhoId),
  NVLayHangId INT NULL FOREIGN KEY REFERENCES NhanVienLayHang(NVId),
  TongThu DECIMAL(18,2) NOT NULL DEFAULT 0,
  GhiChu NVARCHAR(512) NULL,
  CreatedBy INT NULL FOREIGN KEY REFERENCES Users(UserId),
  CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE PhieuXuatCT(
  PXCTId INT IDENTITY PRIMARY KEY,
  PXId INT NOT NULL FOREIGN KEY REFERENCES PhieuXuat(PXId) ON DELETE CASCADE,
  HangId INT NOT NULL FOREIGN KEY REFERENCES HangHoa(HangId),
  SoLuong DECIMAL(18,3) NOT NULL CHECK(SoLuong>0),
  DonGia DECIMAL(18,2) NOT NULL CHECK(DonGia>=0),
  ThanhTien AS (SoLuong*DonGia) PERSISTED
);

CREATE OR ALTER PROCEDURE sp_PhieuXuat_GetById
    @PXId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Lấy thông tin phiếu xuất
    SELECT PXId, MaPX, NgayXuat, KhoId, NVLayHangId, GhiChu, TongThu
    FROM PhieuXuat
    WHERE PXId = @PXId;

    -- Lấy chi tiết phiếu xuất
    SELECT c.PXCTId, c.HangId, h.TenHang, c.SoLuong, c.DonGia, c.ThanhTien
    FROM PhieuXuatCT c
    JOIN HangHoa h ON c.HangId = h.HangId
    WHERE c.PXId = @PXId;
END
GO
CREATE TYPE dbo.PXCT_Type AS TABLE
(
    HangId INT NOT NULL,
    SoLuong DECIMAL(18,3) NOT NULL
);
GO
CREATE OR ALTER PROCEDURE sp_PhieuXuat_Insert
    @MaPX NVARCHAR(32),
    @NgayXuat DATE,
    @KhoId INT,
    @NVLayHangId INT = NULL,
    @GhiChu NVARCHAR(512) = NULL,
    @CreatedBy INT = NULL,
    @ChiTiet dbo.PXCT_Type READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @NewPXId INT;

        INSERT INTO PhieuXuat(MaPX, NgayXuat, KhoId, NVLayHangId, GhiChu, CreatedBy)
        VALUES(@MaPX, @NgayXuat, @KhoId, @NVLayHangId, @GhiChu, @CreatedBy);

        SET @NewPXId = SCOPE_IDENTITY();

        -- KIỂM TRA TỒN KHO
        IF EXISTS (
            SELECT 1
            FROM @ChiTiet c
            LEFT JOIN TonKho t ON t.KhoId=@KhoId AND t.HangId=c.HangId
            WHERE t.SoLuong IS NULL OR c.SoLuong > t.SoLuong
        )
        BEGIN
            RAISERROR(N'Số lượng xuất vượt quá số lượng tồn kho',16,1);
            ROLLBACK;
            RETURN;
        END

        -- Thêm chi tiết: DonGia lấy từ HangHoa
        INSERT INTO PhieuXuatCT(PXId, HangId, SoLuong, DonGia)
        SELECT @NewPXId, c.HangId, c.SoLuong, h.DonGiaXuat
        FROM @ChiTiet c
        JOIN HangHoa h ON c.HangId=h.HangId;

        -- Cập nhật tổng thu
        UPDATE PhieuXuat
        SET TongThu = (SELECT SUM(SoLuong*DonGia) FROM PhieuXuatCT WHERE PXId=@NewPXId)
        WHERE PXId=@NewPXId;

        -- Trừ tồn kho
        UPDATE t
        SET t.SoLuong = t.SoLuong - c.SoLuong
        FROM TonKho t
        JOIN @ChiTiet c ON t.KhoId=@KhoId AND t.HangId=c.HangId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuXuat_Update
    @PXId INT,
    @NgayXuat DATE,
    @KhoId INT,
    @NVLayHangId INT = NULL,
    @GhiChu NVARCHAR(512) = NULL,
    @ChiTiet dbo.PXCT_Type READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE PhieuXuat
        SET NgayXuat=@NgayXuat, KhoId=@KhoId, NVLayHangId=@NVLayHangId, GhiChu=@GhiChu
        WHERE PXId=@PXId;

        -- Trả lại tồn kho cũ
        UPDATE t
        SET t.SoLuong = t.SoLuong + c.SoLuong
        FROM TonKho t
        JOIN PhieuXuatCT c ON t.KhoId=@KhoId AND t.HangId=c.HangId
        WHERE c.PXId=@PXId;

        -- Xóa chi tiết cũ
        DELETE FROM PhieuXuatCT WHERE PXId=@PXId;

        -- Thêm chi tiết mới (lấy DonGia từ HangHoa)
        INSERT INTO PhieuXuatCT(PXId, HangId, SoLuong, DonGia)
        SELECT @PXId, c.HangId, c.SoLuong, h.DonGiaXuat
        FROM @ChiTiet c
        JOIN HangHoa h ON c.HangId = h.HangId;

        -- Cập nhật tổng thu
        UPDATE PhieuXuat
        SET TongThu = (SELECT SUM(SoLuong*DonGia) FROM PhieuXuatCT WHERE PXId=@PXId)
        WHERE PXId=@PXId;

        -- Giảm lại tồn kho
        UPDATE t
        SET t.SoLuong = t.SoLuong - c.SoLuong
        FROM TonKho t
        JOIN @ChiTiet c ON t.KhoId=@KhoId AND t.HangId=c.HangId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuXuat_Delete
    @PXId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @KhoId INT;
        SELECT @KhoId=KhoId FROM PhieuXuat WHERE PXId=@PXId;

        -- Hoàn lại tồn kho trước khi xóa
        UPDATE t
        SET t.SoLuong = t.SoLuong + c.SoLuong
        FROM TonKho t
        JOIN PhieuXuatCT c ON t.KhoId=@KhoId AND t.HangId=c.HangId
        WHERE c.PXId=@PXId;

        -- Xóa phiếu xuất (cascade sẽ xóa chi tiết)
        DELETE FROM PhieuXuat WHERE PXId=@PXId;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_PhieuXuat_List
    @Keyword NVARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT px.PXId, px.MaPX, px.NgayXuat, k.TenKho, nv.TenNV, px.TongThu, px.GhiChu, px.CreatedAt
    FROM PhieuXuat px
    JOIN Kho k ON px.KhoId=k.KhoId
    LEFT JOIN NhanVienLayHang nv ON px.NVLayHangId=nv.NVId
    WHERE @Keyword IS NULL
       OR px.MaPX LIKE '%'+@Keyword+'%'
       OR k.TenKho LIKE '%'+@Keyword+'%'
       OR nv.TenNV LIKE '%'+@Keyword+'%'
    ORDER BY px.PXId DESC;
END
GO


-- Tồn kho tại thời điểm hiện tại
CREATE FUNCTION dbo.fn_TonKho(@KhoId INT, @HangId INT)
RETURNS DECIMAL(18,3)
AS
BEGIN
  RETURN (SELECT ISNULL(SoLuong,0) FROM TonKho WITH (UPDLOCK, HOLDLOCK)
          WHERE KhoId=@KhoId AND HangId=@HangId);
END;

-- Nhập: cộng tồn, cập nhật giá vốn gần nhất
CREATE TRIGGER trg_PNCT_AUD ON PhieuNhapCT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
  SET NOCOUNT ON;

  ;WITH Rows AS(
    SELECT i.PNId, i.HangId, (i.SoLuong) AS DeltaSL
    FROM inserted i
    UNION ALL
    SELECT d.PNId, d.HangId, (-d.SoLuong)
    FROM deleted d
  )
  , Agg AS(
    SELECT r.PNId, r.HangId, SUM(r.DeltaSL) AS SL
    FROM Rows r GROUP BY r.PNId, r.HangId
  )
  UPDATE tk SET tk.SoLuong = ISNULL(tk.SoLuong,0) + a.SL
  FROM Agg a
  JOIN PhieuNhap pn ON pn.PNId=a.PNId
  LEFT JOIN TonKho tk ON tk.KhoId=pn.KhoId AND tk.HangId=a.HangId;

  -- tạo TonKho nếu chưa có
  INSERT INTO TonKho(KhoId, HangId, SoLuong)
  SELECT pn.KhoId, a.HangId, a.SL
  FROM Agg a JOIN PhieuNhap pn ON pn.PNId=a.PNId
  LEFT JOIN TonKho tk ON tk.KhoId=pn.KhoId AND tk.HangId=a.HangId
  WHERE tk.KhoId IS NULL;

  -- cập nhật giá vốn gần nhất từ dòng nhập mới
  UPDATE h SET h.DonGiaNhap = x.DonGia
  FROM HangHoa h
  JOIN inserted i ON i.HangId=h.HangId;
  
  -- cập nhật tổng chi phiếu
  UPDATE pn SET TongChi = q.Tong
  FROM PhieuNhap pn
  JOIN (
    SELECT PNId, SUM(ThanhTien) AS Tong
    FROM PhieuNhapCT GROUP BY PNId
  ) q ON q.PNId=pn.PNId;
END;
GO

-- Xuất: trừ tồn, chặn âm
CREATE TRIGGER trg_PXCT_AUD ON PhieuXuatCT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
  SET NOCOUNT ON;

  ;WITH Rows AS(
    SELECT i.PXId, i.HangId, (-i.SoLuong) AS DeltaSL FROM inserted i
    UNION ALL
    SELECT d.PXId, d.HangId, ( d.SoLuong) AS DeltaSL FROM deleted d
  )
  , Agg AS(
    SELECT PXId, HangId, SUM(DeltaSL) AS SL FROM Rows GROUP BY PXId, HangId
  )
  -- kiểm tra tồn
  IF EXISTS(
    SELECT 1
    FROM Agg a
    JOIN PhieuXuat px ON px.PXId=a.PXId
    JOIN TonKho tk ON tk.KhoId=px.KhoId AND tk.HangId=a.HangId
    WHERE tk.SoLuong + a.SL < 0
  )
  BEGIN
    RAISERROR(N'Tồn kho không đủ',16,1);
    ROLLBACK TRANSACTION;
    RETURN;
  END;

  -- cập nhật tồn
  UPDATE tk SET tk.SoLuong = tk.SoLuong + a.SL
  FROM Agg a
  JOIN PhieuXuat px ON px.PXId=a.PXId
  JOIN TonKho tk ON tk.KhoId=px.KhoId AND tk.HangId=a.HangId;

  -- cập nhật tổng thu phiếu
  UPDATE px SET TongThu = q.Tong
  FROM PhieuXuat px
  JOIN (
    SELECT PXId, SUM(ThanhTien) AS Tong
    FROM PhieuXuatCT GROUP BY PXId
  ) q ON q.PXId=px.PXId;
END;
GO




-- Tạo phiếu xuất (kiểm tồn bằng trigger)
CREATE PROCEDURE sp_PhieuXuat_Create
  @MaPX NVARCHAR(32),
  @NgayXuat DATE,
  @KhoId INT,
  @NVLayHangId INT = NULL,
  @GhiChu NVARCHAR(512)=NULL,
  @CreatedBy INT=NULL,
  @Lines tvp_XuatCT READONLY
AS
BEGIN
  SET XACT_ABORT ON; BEGIN TRAN;

  INSERT INTO PhieuXuat(MaPX, NgayXuat, KhoId, NVLayHangId, GhiChu, CreatedBy)
  VALUES(@MaPX, @NgayXuat, @KhoId, @NVLayHangId, @GhiChu, @CreatedBy);

  DECLARE @PXId INT = SCOPE_IDENTITY();

  INSERT INTO PhieuXuatCT(PXId, HangId, SoLuong, DonGia)
  SELECT @PXId, HangId, SoLuong, DonGia FROM @Lines;

  COMMIT;
END;
GO
-- 6.1 Tổng nhập/xuất theo ngày
CREATE PROCEDURE sp_TK_TongHop
  @From DATE, @To DATE
AS
BEGIN
  SELECT 'Nhap' AS Loai, Ngay=NgayNhap, Tong=SUM(TongChi)
  FROM PhieuNhap WHERE NgayNhap BETWEEN @From AND @To
  GROUP BY NgayNhap
  UNION ALL
  SELECT 'Xuat', Ngay=NgayXuat, SUM(TongThu)
  FROM PhieuXuat WHERE NgayXuat BETWEEN @From AND @To
  GROUP BY NgayXuat;
END;
GO

-- 6.2 Top hàng xuất nhiều nhất
CREATE PROCEDURE sp_TK_TopXuat
  @From DATE, @To DATE, @Top INT=10
AS
BEGIN
  SELECT TOP(@Top) h.HangId, h.TenHang, SUM(ct.SoLuong) AS TongSL, SUM(ct.ThanhTien) AS DoanhThu
  FROM PhieuXuat px
  JOIN PhieuXuatCT ct ON ct.PXId=px.PXId
  JOIN HangHoa h ON h.HangId=ct.HangId
  WHERE px.NgayXuat BETWEEN @From AND @To
  GROUP BY h.HangId, h.TenHang
  ORDER BY TongSL DESC;
END;
GO

-- 6.3 Chi tiêu theo nhà cung cấp
CREATE PROCEDURE sp_TK_ChiTheoNCC
  @From DATE, @To DATE
AS
BEGIN
  SELECT ncc.NCCId, ncc.TenNCC, SUM(pn.TongChi) AS TongChi
  FROM PhieuNhap pn JOIN NhaCungCap ncc ON ncc.NCCId=pn.NCCId
  WHERE pn.NgayNhap BETWEEN @From AND @To
  GROUP BY ncc.NCCId, ncc.TenNCC
  ORDER BY TongChi DESC;
END;
GO

-- 6.4 Giá trị tồn kho theo kho
CREATE PROCEDURE sp_TK_GiaTriTonKho
AS
BEGIN
  SELECT k.KhoId, k.TenKho,
         SUM(tk.SoLuong * ISNULL(h.DonGiaNhap,0)) AS GiaTriVon
  FROM TonKho tk
  JOIN Kho k ON k.KhoId=tk.KhoId
  JOIN HangHoa h ON h.HangId=tk.HangId
  GROUP BY k.KhoId, k.TenKho
  ORDER BY GiaTriVon DESC;
END;
GO
SELECT * FROM sys.objects WHERE name = 'NhanVienLayHang';
SELECT DB_NAME();
EXEC sp_ThemNhanVien 'NV02', 'Nguyen Van B', N'Nghỉ', '0987654321';
