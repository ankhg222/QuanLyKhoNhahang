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
USE QuanLyKhoNhaHang;
GO
-- Bỏ EXECUTE AS OWNER để thủ tục chạy với quyền của người gọi (sa)
ALTER PROCEDURE dbo.sp_TaoTaiKhoan
    @Username NVARCHAR(50),
    @Password NVARCHAR(50),
    @FullName NVARCHAR(100),
    @Role INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @sql NVARCHAR(MAX);

        -- 1) Tạo LOGIN (tắt policy nếu bạn muốn cho pass đơn giản)
        IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = @Username)
        BEGIN
            SET @sql = N'CREATE LOGIN [' + @Username + N'] WITH PASSWORD = ''' + @Password
                     + N''', CHECK_POLICY = OFF, CHECK_EXPIRATION = OFF;';
            EXEC(@sql);
        END

        -- 2) Tạo USER trong DB
        IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = @Username)
        BEGIN
            SET @sql = N'CREATE USER [' + @Username + N'] FOR LOGIN [' + @Username + N'];';
            EXEC(@sql);
        END

        -- 3) Reset + gán role
        EXEC sp_droprolemember 'role_QuanLyKho', @Username;
        EXEC sp_droprolemember 'role_User', @Username;
        IF @Role = 1 EXEC sp_addrolemember 'role_QuanLyKho', @Username;
        ELSE         EXEC sp_addrolemember 'role_User', @Username;

        -- 4) Ghi/Update bảng Users
        IF EXISTS (SELECT 1 FROM dbo.Users WHERE Username=@Username)
            UPDATE dbo.Users
              SET Password=@Password, FullName=@FullName, Role=@Role, IsActive=1
            WHERE Username=@Username;
        ELSE
            INSERT INTO dbo.Users(Username,Password,FullName,Role,IsActive)
            VALUES(@Username,@Password,@FullName,@Role,1);

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK; THROW;
    END CATCH
END
GO

-- Thủ tục xóa cũng có DROP LOGIN (server-level), nên bỏ EXECUTE AS OWNER luôn
ALTER PROCEDURE dbo.sp_User_Delete
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Username NVARCHAR(50), @sql NVARCHAR(MAX);
        SELECT @Username=Username FROM dbo.Users WHERE UserId=@UserId;
        IF @Username IS NULL
        BEGIN
            RAISERROR(N'Không tìm thấy tài khoản cần xóa!',16,1);
            ROLLBACK; RETURN;
        END

        DELETE dbo.Users WHERE UserId=@UserId;

        IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name=@Username)
        BEGIN
            SET @sql = N'DROP USER [' + @Username + N'];';
            EXEC(@sql);
        END

        IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name=@Username)
        BEGIN
            SET @sql = N'DROP LOGIN [' + @Username + N'];';
            EXEC(@sql);
        END

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK; THROW;
    END CATCH
END
GO

-- Danh sách tài khoản
CREATE OR ALTER PROCEDURE sp_User_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId, Username, FullName, Role, IsActive
    FROM dbo.Users;
END
GO




CREATE OR ALTER PROCEDURE sp_User_Delete
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @Username NVARCHAR(50);
        SELECT @Username=Username FROM dbo.Users WHERE UserId=@UserId;

        IF @Username IS NULL
        BEGIN
            RAISERROR(N'Không tìm thấy tài khoản cần xóa!',16,1);
            ROLLBACK;
            RETURN;
        END

        -- 1. Xóa trong bảng
        DELETE dbo.Users WHERE UserId=@UserId;

        -- 2. Xóa USER trong DB
        DECLARE @sql NVARCHAR(MAX);
        IF EXISTS (SELECT 1 FROM sys.database_principals WHERE name=@Username)
        BEGIN
            SET @sql = N'DROP USER [' + @Username + N'];';
            EXEC(@sql);
        END

        -- 3. Xóa LOGIN trên server
        IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name=@Username)
        BEGIN
            SET @sql = N'DROP LOGIN [' + @Username + N'];';
            EXEC(@sql);
        END

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO

USE QuanLyKhoNhaHang;
GO

-- Tạo role nếu chưa có
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'role_QuanLyKho')
    CREATE ROLE role_QuanLyKho;
GO

/* 1) CẤP QUYỀN TRÊN TẤT CẢ BẢNG (user-defined) */
DECLARE @sql nvarchar(MAX) = N'';

-- GRANT SELECT/INSERT/UPDATE/DELETE cho tất cả bảng
SELECT @sql = @sql + 'GRANT SELECT, INSERT, UPDATE, DELETE ON '
                  + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + ' TO role_QuanLyKho;' + CHAR(10)
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.is_ms_shipped = 0;
EXEC(@sql);
GO

/* 2) CẤP QUYỀN EXECUTE TRÊN TẤT CẢ THỦ TỤC, VIEW, FUNCTION */
-- Thủ tục
DECLARE @grantProc nvarchar(MAX) = N'';
SELECT @grantProc = @grantProc + 'GRANT EXECUTE ON OBJECT::'
                   + QUOTENAME(SCHEMA_NAME(p.schema_id)) + '.' + QUOTENAME(p.name)
                   + ' TO role_QuanLyKho;' + CHAR(10)
FROM sys.procedures p
WHERE p.is_ms_shipped = 0;
EXEC(@grantProc);

-- View (EXECUTE không áp dụng; quyền xem view là SELECT)
DECLARE @grantView nvarchar(MAX) = N'';
SELECT @grantView = @grantView + 'GRANT SELECT ON '
                  + QUOTENAME(SCHEMA_NAME(v.schema_id)) + '.' + QUOTENAME(v.name)
                  + ' TO role_QuanLyKho;' + CHAR(10)
FROM sys.views v
WHERE v.is_ms_shipped = 0;
EXEC(@grantView);

-- Function scalar/table-valued: cấp EXECUTE
DECLARE @grantFunc nvarchar(MAX) = N'';
SELECT @grantFunc = @grantFunc + 'GRANT EXECUTE ON OBJECT::'
                  + QUOTENAME(SCHEMA_NAME(o.schema_id)) + '.' + QUOTENAME(o.name)
                  + ' TO role_QuanLyKho;' + CHAR(10)
FROM sys.objects o
WHERE o.is_ms_shipped = 0
  AND o.type IN ('FN','TF','IF');  -- scalar, table-valued, inline
EXEC(@grantFunc);
GO

/* 3) TÙY CHỌN: QUYỀN QUẢN TRỊ CẤP DATABASE (rộng nhất) */
/* Nếu bạn muốn nhóm này quản trị toàn DB (tạo/xóa object, run mọi proc):
   GRANT CONTROL ON DATABASE::QuanLyKhoNhaHang TO role_QuanLyKho;
   -- hoặc đơn giản: ALTER ROLE db_owner ADD MEMBER role_QuanLyKho (không khuyến nghị nếu không thực sự cần)
*/

USE QuanLyKhoNhaHang;
GO

-- 1) Đảm bảo tồn tại role_User
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'role_User')
    CREATE ROLE role_User;
GO

/* 2) CẤM mọi quyền ghi trên tất cả bảng, rồi cấp quyền SELECT (đọc) */
DECLARE @sql nvarchar(MAX) = N'';

-- DENY INSERT/UPDATE/DELETE toàn bộ bảng user-defined
SELECT @sql = @sql + 'DENY INSERT, UPDATE, DELETE ON ' 
                  + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + ' TO role_User;' + CHAR(10)
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.is_ms_shipped = 0;
EXEC(@sql);

-- GRANT SELECT toàn bộ bảng
SET @sql = N'';
SELECT @sql = @sql + 'GRANT SELECT ON ' 
                  + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + ' TO role_User;' + CHAR(10)
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
WHERE t.is_ms_shipped = 0;
EXEC(@sql);
GO

/* 3) Thu hồi quyền EXEC tất cả procedure, rồi chỉ cấp lại cho các proc xem/tìm kiếm/báo cáo */
-- REVOKE EXECUTE tất cả proc
DECLARE @revoke nvarchar(MAX) = N'';
SELECT @revoke = @revoke + 'REVOKE EXECUTE ON OBJECT::' 
                  + QUOTENAME(SCHEMA_NAME(p.schema_id)) + '.' + QUOTENAME(p.name) 
                  + ' FROM role_User;' + CHAR(10)
FROM sys.procedures p
WHERE p.is_ms_shipped = 0;
EXEC(@revoke);
GO

-- GRANT EXECUTE cho các proc chỉ đọc (xem/tìm kiếm/báo cáo/đăng nhập)
GRANT EXECUTE ON OBJECT::dbo.sp_LoginSimple            TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_Kho_List               TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_NhomHang_Search        TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_NCC_Search             TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_HangHoa_Search         TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_PhieuNhap_List         TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_PhieuXuat_List         TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_PhieuXuat_GetById      TO role_User;  -- chỉ xem chi tiết PX
GRANT EXECUTE ON OBJECT::dbo.sp_BCTonKho               TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_BCTongHopNhapXuat      TO role_User;
GRANT EXECUTE ON OBJECT::dbo.sp_BCTopXuat              TO role_User;
GO

/* 4) Đảm bảo CẤM chạy các proc ghi/chỉnh sửa hệ thống người dùng */
DENY  EXECUTE ON OBJECT::dbo.sp_TaoTaiKhoan            TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_User_Update            TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_User_Delete            TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_Kho_Insert             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_Kho_Update             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_Kho_Delete             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NhomHang_Insert        TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NhomHang_Update        TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NhomHang_Delete        TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NCC_Insert             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NCC_Update             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_NCC_Delete             TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_HangHoa_Insert         TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_HangHoa_Update         TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_HangHoa_Delete         TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuNhap_Insert       TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuNhap_Update       TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuNhap_Delete       TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuXuat_Insert       TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuXuat_Update       TO role_User;
DENY  EXECUTE ON OBJECT::dbo.sp_PhieuXuat_Delete       TO role_User;
GO

-- Kiểm tra admin thuộc role nào
EXEC sp_helprolemember 'role_QuanLyKho';
EXEC sp_helprolemember 'role_User';

 
USE QuanLyKhoNhaHang;
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'role_QuanLyKho')
    CREATE ROLE role_QuanLyKho;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'role_User')
    CREATE ROLE role_User;




-- Quyền toàn bộ CRUD trên bảng
GRANT SELECT, INSERT, UPDATE, DELETE ON Kho             TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON NhomHang        TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON NhaCungCap      TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON HangHoa         TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON NhanVienLayHang TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON TonKho          TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON PhieuNhap       TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON PhieuNhapCT     TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON PhieuXuat       TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON PhieuXuatCT     TO role_QuanLyKho;
GRANT SELECT, INSERT, UPDATE, DELETE ON Users           TO role_QuanLyKho;
GRANT EXECUTE ON OBJECT::sp_TaoTaiKhoan TO role_QuanLyKho;
GRANT EXECUTE ON OBJECT::sp_User_Update TO role_QuanLyKho;
GRANT EXECUTE ON OBJECT::sp_User_Delete TO role_QuanLyKho;


-- Quyền EXEC tất cả thủ tục trong DB
GRANT EXECUTE TO role_QuanLyKho;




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
CREATE PROCEDURE sp_Kho_Update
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
CREATE OR ALTER FUNCTION dbo.fn_NhomHang_Exists(@MaNhom NVARCHAR(50))
RETURNS BIT
AS
BEGIN
    DECLARE @result BIT = 0;

    IF EXISTS(SELECT 1 FROM NhomHang WHERE MaNhom = @MaNhom)
        SET @result = 1;

    RETURN @result;
END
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

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO
DROP PROCEDURE IF EXISTS sp_PhieuNhap_Update;
DROP PROCEDURE IF EXISTS sp_PhieuXuat_Update;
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
        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO
--View phiếu nhập + chi tiết
CREATE OR ALTER VIEW v_PhieuNhapChiTiet
AS
SELECT 
    pn.PNId,
    pn.MaPN,
    pn.NgayNhap,
    k.TenKho,
    ncc.TenNCC,
    pn.TongChi,
    pn.GhiChu,
    pn.CreatedAt,
    ct.PNCTId,
    ct.HangId,
    h.TenHang,
    ct.SoLuong,
    ct.DonGia,
    ct.ThanhTien
FROM PhieuNhap pn
JOIN Kho k ON pn.KhoId = k.KhoId
JOIN NhaCungCap ncc ON pn.NCCId = ncc.NCCId
JOIN PhieuNhapCT ct ON pn.PNId = ct.PNId
JOIN HangHoa h ON ct.HangId = h.HangId;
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

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END
GO
CREATE OR ALTER VIEW v_PhieuXuatChiTiet
AS
SELECT 
    px.PXId,
    px.MaPX,
    px.NgayXuat,
    k.TenKho,
    nv.TenNV,
    px.TongThu,
    px.GhiChu,
    px.CreatedAt,
    ct.PXCTId,
    ct.HangId,
    h.TenHang,
    ct.SoLuong,
    ct.DonGia,
    ct.ThanhTien
FROM PhieuXuat px
JOIN Kho k ON px.KhoId = k.KhoId
LEFT JOIN NhanVienLayHang nv ON px.NVLayHangId = nv.NVId
JOIN PhieuXuatCT ct ON px.PXId = ct.PXId
JOIN HangHoa h ON ct.HangId = h.HangId;
GO

CREATE OR ALTER PROCEDURE sp_PhieuXuat_Delete
    @PXId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- Xóa phiếu xuất (cascade sẽ tự xóa chi tiết,
        -- trigger trg_PhieuXuatCT_Delete sẽ cộng lại tồn kho)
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


Drop PROCEDURE sp_BCTongHopNhapXuat;
/* ====== A. Tổng hợp Nhập – Xuất theo khoảng ngày (optional theo Kho) ====== */
CREATE OR ALTER PROCEDURE sp_BCTongHopNhapXuat
  @TuNgay  date,
  @DenNgay date,
  @KhoId   int = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  BEGIN TRY
    BEGIN TRAN;

    DECLARE @d2 date = DATEADD(day,1,@DenNgay);

    DECLARE @TongNhap  decimal(18,2) = ISNULL((
      SELECT SUM(TongChi)
      FROM PhieuNhap
      WHERE NgayNhap>=@TuNgay AND NgayNhap<@d2
        AND (@KhoId IS NULL OR KhoId=@KhoId)
    ),0);

    DECLARE @TongXuat  decimal(18,2) = ISNULL((
      SELECT SUM(TongThu)
      FROM PhieuXuat
      WHERE NgayXuat>=@TuNgay AND NgayXuat<@d2
        AND (@KhoId IS NULL OR KhoId=@KhoId)
    ),0);

    -- Tổng hợp chung
    SELECT
      TongNhap    = @TongNhap,
      TongXuat    = @TongXuat,
      SoPhieuNhap = (SELECT COUNT(*) FROM PhieuNhap WHERE NgayNhap>=@TuNgay AND NgayNhap<@d2 AND (@KhoId IS NULL OR KhoId=@KhoId)),
      SoPhieuXuat = (SELECT COUNT(*) FROM PhieuXuat WHERE NgayXuat>=@TuNgay AND NgayXuat<@d2 AND (@KhoId IS NULL OR KhoId=@KhoId));

    -- Chi tiết theo ngày
    WITH d AS (
      SELECT Ngay = NgayNhap FROM PhieuNhap WHERE NgayNhap>=@TuNgay AND NgayNhap<@d2 AND (@KhoId IS NULL OR KhoId=@KhoId)
      UNION
      SELECT Ngay = NgayXuat FROM PhieuXuat WHERE NgayXuat>=@TuNgay AND NgayXuat<@d2 AND (@KhoId IS NULL OR KhoId=@KhoId)
    )
    SELECT
      Ngay,
      TongNhap = ISNULL((SELECT SUM(TongChi) FROM PhieuNhap WHERE NgayNhap = d.Ngay AND (@KhoId IS NULL OR KhoId=@KhoId)),0),
      TongXuat = ISNULL((SELECT SUM(TongThu) FROM PhieuXuat WHERE NgayXuat = d.Ngay AND (@KhoId IS NULL OR KhoId=@KhoId)),0)
    FROM d
    ORDER BY Ngay;

    COMMIT;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
  END CATCH
END
GO
Drop PROCEDURE sp_BCTopXuat ;
/* ====== B. Top bán theo Số lượng ====== */
CREATE OR ALTER PROCEDURE sp_BCTopXuat
  @TuNgay  date,
  @DenNgay date,
  @Top     int  = 10,
  @KhoId   int  = NULL
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  BEGIN TRY
    BEGIN TRAN;

    DECLARE @d2 date = DATEADD(day,1,@DenNgay);

    WITH R AS
    (
      SELECT ct.HangId,
             SL       = SUM(ct.SoLuong),
             DoanhThu = SUM(ct.SoLuong*ct.DonGia)
      FROM PhieuXuat px
      JOIN PhieuXuatCT ct ON ct.PXId = px.PXId
      WHERE px.NgayXuat>=@TuNgay AND px.NgayXuat<@d2
        AND (@KhoId IS NULL OR px.KhoId=@KhoId)
      GROUP BY ct.HangId
    )
    SELECT TOP (@Top) h.HangId, h.TenHang, R.SL, R.DoanhThu
    FROM R JOIN HangHoa h ON h.HangId = R.HangId
    ORDER BY R.SL DESC;  -- 🔹 sắp theo số lượng thay vì doanh thu

    COMMIT;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK;
    THROW;
  END CATCH
END
GO 
USE QuanLyKhoNhaHang;
GO

DROP TRIGGER IF EXISTS trg_PhieuNhapCT_All;
DROP TRIGGER IF EXISTS trg_PhieuXuatCT_All;
DROP TRIGGER IF EXISTS trg_PhieuNhapCT_Insert;
DROP TRIGGER IF EXISTS trg_PhieuXuatCT_Insert;

CREATE OR ALTER TRIGGER trg_PhieuNhapCT_Insert
ON PhieuNhapCT
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Nếu hàng đã có trong tồn kho → cộng thêm
    UPDATE tk
    SET tk.SoLuong = tk.SoLuong + i.SoLuong
    FROM TonKho tk
    JOIN inserted i ON tk.HangId = i.HangId
    JOIN PhieuNhap pn ON pn.PNId = i.PNId AND tk.KhoId = pn.KhoId;

    -- Nếu chưa có trong tồn kho → thêm mới
    INSERT INTO TonKho(KhoId, HangId, SoLuong)
    SELECT pn.KhoId, i.HangId, i.SoLuong
    FROM inserted i
    JOIN PhieuNhap pn ON pn.PNId = i.PNId
    WHERE NOT EXISTS (
        SELECT 1
        FROM TonKho tk
        WHERE tk.KhoId = pn.KhoId AND tk.HangId = i.HangId
    );
END
GO

CREATE OR ALTER TRIGGER trg_PhieuXuatCT_Insert
ON PhieuXuatCT
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Chặn nếu số lượng xuất vượt tồn kho
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN PhieuXuat px ON px.PXId = i.PXId
        JOIN TonKho tk ON tk.KhoId = px.KhoId AND tk.HangId = i.HangId
        WHERE i.SoLuong > tk.SoLuong
    )
    BEGIN
        RAISERROR(N'Số lượng xuất lớn hơn tồn kho!',16,1);
        ROLLBACK TRAN;
        RETURN;
    END

    -- Giảm tồn kho khi xuất
    UPDATE tk
    SET tk.SoLuong = tk.SoLuong - i.SoLuong
    FROM TonKho tk
    JOIN inserted i ON tk.HangId = i.HangId
    JOIN PhieuXuat px ON px.PXId = i.PXId AND tk.KhoId = px.KhoId;
END
GO
/* Trigger khi DELETE chi tiết xuất */
CREATE OR ALTER TRIGGER trg_PhieuXuatCT_Delete
ON PhieuXuatCT
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE tk
    SET tk.SoLuong = tk.SoLuong + d.SoLuong
    FROM TonKho tk
    JOIN deleted d ON tk.HangId = d.HangId
    JOIN PhieuXuat px ON px.PXId = d.PXId AND tk.KhoId = px.KhoId;
END
GO

/* Trigger khi UPDATE chi tiết xuất */
CREATE OR ALTER TRIGGER trg_PhieuXuatCT_Update
ON PhieuXuatCT
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Trả lại số lượng cũ
    UPDATE tk
    SET tk.SoLuong = tk.SoLuong + d.SoLuong
    FROM TonKho tk
    JOIN deleted d ON tk.HangId = d.HangId
    JOIN PhieuXuat px ON px.PXId = d.PXId AND tk.KhoId = px.KhoId;

    -- Giảm theo số lượng mới
    UPDATE tk
    SET tk.SoLuong = tk.SoLuong - i.SoLuong
    FROM TonKho tk
    JOIN inserted i ON tk.HangId = i.HangId
    JOIN PhieuXuat px ON px.PXId = i.PXId AND tk.KhoId = px.KhoId;

    -- Chặn xuất vượt tồn kho
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN PhieuXuat px ON px.PXId = i.PXId
        JOIN TonKho tk ON tk.KhoId = px.KhoId AND tk.HangId = i.HangId
        WHERE tk.SoLuong < 0
    )
    BEGIN
        RAISERROR(N'Số lượng xuất vượt quá tồn kho khi UPDATE!',16,1);
        ROLLBACK TRAN;
        RETURN;
    END
END
GO


/* ====== C. Tồn kho hiện tại (sl) ====== */
CREATE OR ALTER PROCEDURE sp_BCTonKho
  @KhoId int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        SELECT k.TenKho, h.HangId, h.TenHang,
               tk.SoLuong,
               TongTienNhap = ISNULL((SELECT SUM(ct.SoLuong*ct.DonGia)
                                      FROM PhieuNhapCT ct
                                      JOIN PhieuNhap pn ON pn.PNId=ct.PNId
                                      WHERE ct.HangId=h.HangId
                                        AND (@KhoId IS NULL OR pn.KhoId=@KhoId)),0),
               TongTienXuat = ISNULL((SELECT SUM(ct.SoLuong*ct.DonGia)
                                      FROM PhieuXuatCT ct
                                      JOIN PhieuXuat px ON px.PXId=ct.PXId
                                      WHERE ct.HangId=h.HangId
                                        AND (@KhoId IS NULL OR px.KhoId=@KhoId)),0)
        FROM TonKho tk
        JOIN Kho k ON k.KhoId = tk.KhoId
        JOIN HangHoa h ON h.HangId = tk.HangId
        WHERE (@KhoId IS NULL OR tk.KhoId=@KhoId)
        ORDER BY k.TenKho, h.TenHang;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END
GO


---chèn dữ liệu 

SET IDENTITY_INSERT Kho ON;
INSERT INTO Kho (KhoId, MaKho, TenKho, TrangThai, CreatedBy)
VALUES 
 (1, N'K001', N'Kho Chính', N'Hoạt động', NULL),
 (2, N'K002', N'Kho Phụ', N'Hoạt động', NULL),
 (3, N'K003', N'Kho Tạm', N'Ngưng', NULL);
SET IDENTITY_INSERT Kho OFF;

/* ========== 2. Nhóm hàng ========== */
SET IDENTITY_INSERT NhomHang ON;
INSERT INTO NhomHang (NhomId, MaNhom, TenNhom, MoTa)
VALUES
 (1, N'NH01', N'Đồ uống', N'Các loại nước giải khát, bia, rượu'),
 (2, N'NH02', N'Thực phẩm khô', N'Mì gói, gạo, gia vị, đồ khô'),
 (3, N'NH03', N'Thực phẩm tươi sống', N'Thịt, cá, rau củ');
SET IDENTITY_INSERT NhomHang OFF;

/* ========== 3. Nhà cung cấp ========== */
SET IDENTITY_INSERT NhaCungCap ON;
INSERT INTO NhaCungCap (NCCId, MaNCC, TenNCC, NguoiLienHe, DiaChi, DienThoai, Email)
VALUES
 (1, N'NCC01', N'Công ty Bia Sài Gòn', N'Nguyễn Văn A', N'123 Lê Lợi, TP.HCM', N'0901234567', N'ncc01@example.com'),
 (2, N'NCC02', N'Công ty Thực phẩm Acecook', N'Lê Thị B', N'456 Hai Bà Trưng, TP.HCM', N'0912345678', N'ncc02@example.com'),
 (3, N'NCC03', N'Nông sản Đà Lạt', N'Trần Văn C', N'789 Nguyễn Huệ, TP.HCM', N'0923456789', N'ncc03@example.com');
SET IDENTITY_INSERT NhaCungCap OFF;


/* ========== 4. Hàng hóa ========== */
SET IDENTITY_INSERT HangHoa ON;
INSERT INTO HangHoa (HangId, NhomId, TenHang, NCCId, DonGiaNhap, DonGiaXuat)
VALUES
 (1, 1, N'Bia Sài Gòn lon', 1, 12000, 15000),
 (2, 1, N'Nước suối Lavie 500ml', 1, 3000, 5000),
 (3, 2, N'Mì Hảo Hảo tôm chua cay', 2, 2500, 3500),
 (4, 2, N'Gạo ST25', 2, 18000, 22000),
 (5, 3, N'Rau xà lách Đà Lạt', 3, 8000, 12000),
 (6, 3, N'Thịt heo ba chỉ', 3, 95000, 120000);
SET IDENTITY_INSERT HangHoa OFF;


/* ========== 5. Nhân viên lấy hàng ========== */
SET IDENTITY_INSERT NhanVienLayHang ON;
INSERT INTO NhanVienLayHang (NVId, MaNV, TenNV, TinhTrang, SoDienThoai)
VALUES
 (1, N'NV01', N'Nguyễn Văn Nhân', N'Đang làm', N'0901123456'),
 (2, N'NV02', N'Trần Thị Thảo', N'Đang làm', N'0902234567'),
 (3, N'NV03', N'Lê Văn Bình', N'Nghỉ', N'0903345678');
SET IDENTITY_INSERT NhanVienLayHang OFF;

GO