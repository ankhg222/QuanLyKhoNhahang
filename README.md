# 🏪 Hệ Thống Quản Lý Kho Nhà Hàng

## 📋 Giới Thiệu

Hệ thống quản lý kho nhà hàng là một ứng dụng Windows Forms được phát triển bằng C# và SQL Server, giúp quản lý toàn bộ quy trình nhập xuất kho, theo dõi hàng hóa, nhà cung cấp và báo cáo thống kê cho nhà hàng.

**Môn học**: Hệ Quản Trị Cơ Sở Dữ Liệu - Cuối Kỳ (HQTCSDL_CK)

## 🎯 Tính Năng Chính

### 1. Quản Lý Người Dùng & Phân Quyền
- ✅ Đăng nhập với xác thực SQL Server
- ✅ Phân quyền 2 cấp:
  - **Quản lý kho (Role = 1)**: Toàn quyền quản lý
  - **Nhân viên (Role = 2)**: Chỉ xem và thống kê
- ✅ Tạo/xóa tài khoản người dùng
- ✅ Khóa/mở khóa tài khoản

### 2. Quản Lý Danh Mục
- 📦 **Kho**: Quản lý các kho hàng (Kho chính, Kho phụ, Kho tạm)
- 🏷️ **Nhóm hàng**: Phân loại hàng hóa (Đồ uống, Thực phẩm khô, Thực phẩm tươi sống)
- 🏢 **Nhà cung cấp**: Quản lý thông tin nhà cung cấp
- 📦 **Hàng hóa**: Quản lý sản phẩm với giá nhập/xuất
- 👤 **Nhân viên**: Quản lý nhân viên lấy hàng

### 3. Quản Lý Giao Dịch
- 📥 **Phiếu nhập**: Nhập hàng vào kho với chi tiết số lượng và đơn giá
- 📤 **Phiếu xuất**: Xuất hàng ra khỏi kho
- 🔄 **Tự động cập nhật tồn kho**: Khi nhập/xuất

### 4. Báo Cáo & Thống Kê
- 📊 **Báo cáo tồn kho**: Theo dõi số lượng tồn kho hiện tại
- 📈 **Tổng hợp nhập xuất**: Thống kê tổng tiền nhập/xuất
- 🏆 **Top sản phẩm xuất nhiều**: Phân tích sản phẩm bán chạy

## 🛠️ Công Nghệ Sử Dụng

- **Frontend**: C# Windows Forms (.NET Framework)
- **Backend**: SQL Server
- **Database**: ADO.NET với Stored Procedures
- **Bảo mật**: SQL Server Authentication, Role-based Access Control

## 📂 Cấu Trúc Dự Án

```
QuanLyKhoNhahang/
├── QuanLyKhohang/
│   ├── QuanLyKhohang.sln          # Solution file
│   ├── QuanLyKhohang/
│   │   ├── Form1.cs               # Form đăng nhập
│   │   ├── Form2.cs               # Form chính (frmMain)
│   │   ├── Db.cs                  # Class kết nối database
│   │   ├── CurrentUser.cs         # Lưu thông tin user hiện tại
│   │   ├── frmKho.cs              # Form quản lý kho
│   │   ├── frmNhomHang.cs         # Form quản lý nhóm hàng
│   │   ├── frmNhaCungCap.cs       # Form quản lý nhà cung cấp
│   │   ├── frmHangHoa.cs          # Form quản lý hàng hóa
│   │   ├── frmNhanVien.cs         # Form quản lý nhân viên
│   │   ├── frmPhieuNhap.cs        # Form phiếu nhập
│   │   ├── frmPhieuXuat.cs        # Form phiếu xuất
│   │   ├── frmThongKe.cs          # Form thống kê
│   │   ├── frmTaoTaiKhoan.cs      # Form tạo tài khoản
│   │   └── ...                    # Các form Edit tương ứng
│   └── SQLQuery1.sql              # Script tạo database và procedures
└── README.md
```

## 🗄️ Cấu Trúc Database

### Bảng Chính

1. **Users**: Quản lý người dùng
2. **Kho**: Danh sách kho
3. **NhomHang**: Nhóm hàng hóa
4. **NhaCungCap**: Nhà cung cấp
5. **HangHoa**: Hàng hóa/sản phẩm
6. **NhanVienLayHang**: Nhân viên
7. **PhieuNhap**: Phiếu nhập kho
8. **PhieuNhapCT**: Chi tiết phiếu nhập
9. **PhieuXuat**: Phiếu xuất kho
10. **PhieuXuatCT**: Chi tiết phiếu xuất
11. **TonKho**: Tồn kho hiện tại

### Stored Procedures

#### Quản lý người dùng
- `sp_TaoTaiKhoan`: Tạo tài khoản mới
- `sp_User_Delete`: Xóa tài khoản
- `sp_User_List`: Danh sách người dùng
- `sp_LoginSimple`: Đăng nhập

#### Quản lý kho
- `sp_Kho_List`: Danh sách kho
- `sp_Kho_Insert`: Thêm kho mới
- `sp_Kho_Update`: Cập nhật thông tin kho
- `sp_Kho_Delete`: Xóa kho

#### Quản lý nhóm hàng
- `sp_NhomHang_Insert/Update/Delete/Search`

#### Quản lý nhà cung cấp
- `sp_NCC_Insert/Update/Delete/Search`

#### Quản lý hàng hóa
- `sp_HangHoa_Insert/Update/Delete/Search`

#### Quản lý phiếu nhập/xuất
- `sp_PhieuNhap_Insert/Delete/List`
- `sp_PhieuXuat_Insert/Delete/List/GetById`

#### Báo cáo thống kê
- `sp_BCTonKho`: Báo cáo tồn kho
- `sp_BCTongHopNhapXuat`: Tổng hợp nhập xuất
- `sp_BCTopXuat`: Top sản phẩm xuất nhiều

### Triggers

- `trg_PhieuNhapCT_Insert`: Tự động cộng tồn kho khi nhập
- `trg_PhieuXuatCT_Insert`: Tự động trừ tồn kho khi xuất (có kiểm tra tồn kho)
- `trg_PhieuNhapCT_Delete`: Giảm tồn kho khi xóa chi tiết nhập
- `trg_PhieuXuatCT_Delete`: Cộng lại tồn kho khi xóa chi tiết xuất
- `trg_Kho_UpdatedAt`: Tự động cập nhật thời gian sửa
- `trg_NhomHang_UpdatedAt`: Tự động cập nhật thời gian sửa
- `trg_NCC_Update`: Tự động cập nhật thời gian sửa

### Functions

- `fn_Kho_Exists`: Kiểm tra mã kho tồn tại
- `fn_CheckMaNhom`: Kiểm tra mã nhóm tồn tại
- `fn_NCC_Exists`: Kiểm tra mã NCC tồn tại
- `fn_CheckTenHang`: Kiểm tra tên hàng tồn tại

## 🚀 Hướng Dẫn Cài Đặt

### Yêu Cầu Hệ Thống
- Windows 7 trở lên
- .NET Framework 4.7.2 trở lên
- SQL Server 2016 trở lên
- Visual Studio 2019 trở lên (để phát triển)

### Các Bước Cài Đặt

#### 1. Cài Đặt Database

```sql
-- Chạy file SQLQuery1.sql trong SQL Server Management Studio
-- File này sẽ tạo:
-- - Database: QuanLyKhoNhaHang
-- - Tất cả bảng, stored procedures, triggers, functions
-- - 2 roles: role_QuanLyKho và role_User
-- - Dữ liệu mẫu
```

#### 2. Tạo Tài Khoản Quản Trị Đầu Tiên

```sql
-- Sau khi chạy script, tạo tài khoản admin đầu tiên
EXEC sp_TaoTaiKhoan 
    @Username = N'admin',
    @Password = N'admin123',
    @FullName = N'Quản Trị Viên',
    @Role = 1;  -- 1 = Quản lý kho
```

#### 3. Cấu Hình Connection String

Mở file `Db.cs` và điều chỉnh connection string nếu cần:

```csharp
private static readonly string connStr = 
    @"Data Source=.;Initial Catalog=QuanLyKhoNhaHang;Integrated Security=True;TrustServerCertificate=True";
```

Hoặc nếu sử dụng SQL Server Authentication:

```csharp
private static readonly string connStr = 
    @"Server=.;Database=QuanLyKhoNhaHang;User Id=sa;Password=yourpassword;TrustServerCertificate=True;";
```

#### 4. Biên Dịch và Chạy

1. Mở `QuanLyKhohang.sln` trong Visual Studio
2. Restore NuGet packages nếu cần
3. Build solution (Ctrl + Shift + B)
4. Run (F5)

## 👥 Hướng Dẫn Sử Dụng

### Đăng Nhập

1. Khởi động ứng dụng
2. Nhập username và password
3. Hệ thống sẽ xác thực qua SQL Server
4. Sau khi đăng nhập thành công, form chính sẽ hiển thị

### Phân Quyền

#### Quản Lý Kho (Role = 1)
- ✅ Toàn quyền: Thêm/Sửa/Xóa tất cả dữ liệu
- ✅ Tạo tài khoản người dùng mới
- ✅ Quản lý phiếu nhập/xuất
- ✅ Xem báo cáo thống kê

#### Nhân Viên (Role = 2)
- ✅ Chỉ xem dữ liệu
- ✅ Xem báo cáo thống kê
- ❌ Không thể thêm/sửa/xóa
- ❌ Không thể tạo tài khoản

### Quy Trình Nhập Hàng

1. Vào menu **Phiếu Nhập**
2. Click **Thêm Phiếu Nhập**
3. Chọn kho, nhà cung cấp, nhân viên
4. Thêm chi tiết hàng hóa: chọn hàng, nhập số lượng và đơn giá
5. Lưu phiếu nhập
6. **Hệ thống tự động cập nhật tồn kho**

### Quy Trình Xuất Hàng

1. Vào menu **Phiếu Xuất**
2. Click **Thêm Phiếu Xuất**
3. Chọn kho, nhân viên
4. Thêm chi tiết hàng hóa: chọn hàng, nhập số lượng và đơn giá
5. **Hệ thống kiểm tra tồn kho trước khi xuất**
6. Nếu đủ hàng, lưu phiếu xuất và tự động trừ tồn kho

### Xem Báo Cáo

1. Vào menu **Thống Kê**
2. Chọn loại báo cáo:
   - Báo cáo tồn kho
   - Tổng hợp nhập xuất
   - Top sản phẩm xuất nhiều
3. Chọn kho (hoặc tất cả kho)
4. Xem kết quả

## 🔒 Bảo Mật

### SQL Injection Protection
- Sử dụng Stored Procedures với parameters
- Không build câu SQL động từ input người dùng

### Phân Quyền Chi Tiết
- Role-based access control ở cấp database
- DENY quyền EXECUTE cho user thường trên các proc ghi dữ liệu
- GRANT quyền SELECT/EXECUTE chỉ cho các proc xem/báo cáo

### Xác Thực
- SQL Server Authentication
- Lưu thông tin user trong session (CurrentUser class)
- Kiểm tra trạng thái tài khoản (IsActive)

## 📊 Dữ Liệu Mẫu

Hệ thống đi kèm với dữ liệu mẫu:

- **3 Kho**: Kho Chính, Kho Phụ, Kho Tạm
- **3 Nhóm hàng**: Đồ uống, Thực phẩm khô, Thực phẩm tươi sống
- **3 Nhà cung cấp**: Bia Sài Gòn, Acecook, Nông sản Đà Lạt
- **6 Hàng hóa**: Bia, nước suối, mì, gạo, rau, thịt
- **3 Nhân viên**: Nhân viên lấy hàng mẫu

## 🐛 Xử Lý Lỗi

### Lỗi Thường Gặp

#### 1. Không kết nối được database
```
Lỗi: "Cannot open database..."
Giải pháp: 
- Kiểm tra SQL Server đã chạy chưa
- Kiểm tra connection string trong Db.cs
- Đảm bảo database QuanLyKhoNhaHang đã được tạo
```

#### 2. Lỗi phân quyền
```
Lỗi: "Permission denied..."
Giải pháp:
- Chạy script tạo roles và phân quyền lại
- Kiểm tra user thuộc role nào: EXEC sp_helprolemember 'role_QuanLyKho'
```

#### 3. Không xuất được hàng
```
Lỗi: "Số lượng xuất lớn hơn tồn kho!"
Giải pháp:
- Kiểm tra báo cáo tồn kho hiện tại
- Đảm bảo đủ số lượng trong kho trước khi xuất
```

## 📝 Ghi Chú Kỹ Thuật

### Transaction & Concurrency
- Tất cả thao tác ghi đều sử dụng Transaction
- `SET XACT_ABORT ON` để tự động rollback khi lỗi
- Trigger kiểm tra tồn kho đảm bảo tính nhất quán

### Audit Trail
- Các bảng có `CreatedAt` và `UpdatedAt`
- Trigger tự động cập nhật `UpdatedAt`
- Lưu `CreatedBy` (UserId) khi tạo mới

### Business Rules
- Không xóa kho nếu đã có giao dịch
- Không xóa NCC nếu đã có hàng hóa
- Kiểm tra trùng mã khi thêm/sửa
- Validate số lượng xuất <= tồn kho

## 🔧 Phát Triển Thêm

### Tính Năng Có Thể Mở Rộng

1. **Export báo cáo**: Excel, PDF
2. **In phiếu nhập/xuất**: Crystal Reports
3. **Dashboard**: Biểu đồ thống kê trực quan
4. **Cảnh báo tồn kho**: Thông báo khi hàng sắp hết
5. **Lịch sử thay đổi**: Audit log chi tiết
6. **Barcode**: Quét mã vạch khi nhập/xuất
7. **Mobile app**: Ứng dụng di động quản lý kho
8. **API**: RESTful API cho tích hợp hệ thống khác

## 📞 Liên Hệ & Hỗ Trợ

- **Dự án**: Hệ thống Quản lý Kho Nhà Hàng
- **Môn học**: HQTCSDL_CK
- **Email**: [your-email@example.com]
- **GitHub**: [repository-link]

## 📄 License

Dự án này được phát triển cho mục đích học tập.

## 🙏 Tài Liệu Tham Khảo

- Microsoft SQL Server Documentation
- C# Windows Forms Best Practices
- Database Design Patterns
- Role-Based Access Control Implementation

---

**Cập nhật lần cuối**: Tháng 1/2026
**Version**: 1.0.0
