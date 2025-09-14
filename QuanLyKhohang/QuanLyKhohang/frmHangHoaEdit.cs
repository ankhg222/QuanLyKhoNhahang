using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace QuanLyKhohang
{
    public partial class frmHangHoaEdit : Form
    {
        public frmHangHoaEdit()
        {
            InitializeComponent();
        }
        private readonly int? _id;

        public frmHangHoaEdit(int? id = null, string ten = "", decimal nhap = 0, decimal xuat = 0)
        {
            InitializeComponent();
           _id = id;
           txtTenHang.Text = ten;
           numDonGiaNhap.Value = nhap;
         numDonGiaXuat.Value = xuat;
       }
        private void frmHangHoaEdit_Load(object sender, EventArgs e)
        {
            using (SqlConnection conn = Db.GetConnection())
            {
                // Load nhóm hàng
                SqlDataAdapter daNhom = new SqlDataAdapter("SELECT NhomId, TenNhom FROM NhomHang", conn);
                DataTable dtNhom = new DataTable();
                daNhom.Fill(dtNhom);
                cboNhom.DataSource = dtNhom;
                cboNhom.DisplayMember = "TenNhom";
                cboNhom.ValueMember = "NhomId";

                // Load nhà cung cấp
                SqlDataAdapter daNCC = new SqlDataAdapter("SELECT NCCId, TenNCC FROM NhaCungCap", conn);
                DataTable dtNCC = new DataTable();
                daNCC.Fill(dtNCC);
                cboNCC.DataSource = dtNCC;
                cboNCC.DisplayMember = "TenNCC";
                cboNCC.ValueMember = "NCCId";
                cboNCC.SelectedIndex = -1; // cho phép bỏ trống
            }
        }
        private bool CheckTenHangTonTai(string tenHang)
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("SELECT dbo.fn_CheckTenHang(@TenHang)", conn))
            {
                cmd.Parameters.AddWithValue("@TenHang", tenHang.Trim());
                conn.Open();
                return Convert.ToBoolean(cmd.ExecuteScalar());
            }
        }
        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtTenHang.Text))
            {
                MessageBox.Show("Tên hàng không được trống");
                return;
            }

            try
            {
                // Kiểm tra tên hàng bị trùng khi thêm mới
                if (_id == null && CheckTenHangTonTai(txtTenHang.Text))
                {
                    MessageBox.Show("Tên hàng đã tồn tại, vui lòng nhập tên khác!");
                    return;
                }

                // Kiểm tra khi sửa (trùng với tên hàng khác, không tính bản ghi hiện tại)
                if (_id != null)
                {
                    using (var conn = Db.GetConnection())
                    using (var cmd = new SqlCommand(
                        "SELECT COUNT(*) FROM HangHoa WHERE TenHang=@TenHang AND HangId<>@HangId", conn))
                    {
                        cmd.Parameters.AddWithValue("@TenHang", txtTenHang.Text.Trim());
                        cmd.Parameters.AddWithValue("@HangId", _id.Value);
                        conn.Open();
                        int count = (int)cmd.ExecuteScalar();
                        if (count > 0)
                        {
                            MessageBox.Show("Tên hàng đã tồn tại, vui lòng nhập tên khác!");
                            return;
                        }
                    }
                }

                // Nếu không trùng thì gọi SP Insert/Update
                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand(
                    _id == null ? "sp_HangHoa_Insert" : "sp_HangHoa_Update", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (_id != null) cmd.Parameters.AddWithValue("@HangId", _id);
                    cmd.Parameters.AddWithValue("@TenHang", txtTenHang.Text.Trim());
                    cmd.Parameters.AddWithValue("@DonGiaNhap", numDonGiaNhap.Value);
                    cmd.Parameters.AddWithValue("@DonGiaXuat", numDonGiaXuat.Value);
                    cmd.Parameters.AddWithValue("@NhomId", Convert.ToInt32(cboNhom.SelectedValue));
                    cmd.Parameters.AddWithValue("@NCCId", cboNCC.SelectedValue ?? (object)DBNull.Value);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show("Lưu thành công!");
                DialogResult = DialogResult.OK;
                Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {
            this.Close();
        }
    }
}
