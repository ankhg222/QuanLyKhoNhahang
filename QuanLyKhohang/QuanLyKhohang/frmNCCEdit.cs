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
    public partial class frmNCCEdit : Form
    {
        public frmNCCEdit()
        {
            InitializeComponent();
        }
        private readonly int? _nccId;   // null = thêm mới, != null = sửa
        public frmNCCEdit(
           int? id = null,
           string ma = "",
           string ten = "",
           string nguoilh = "",
           string diachi = "",
           string dienthoai = "",
           string email = "")
        {
            InitializeComponent();
            _nccId = id;

            if (_nccId != null)
            {
                txtMaNCC.Text = ma;
                txtTenNCC.Text = ten;
                txtNguoiLienHe.Text = nguoilh;
                txtDiaChi.Text = diachi;
                txtDienThoai.Text = dienthoai;
                txtEmail.Text = email;
            }
        }
        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtMaNCC.Text) ||
               string.IsNullOrWhiteSpace(txtTenNCC.Text))
            {
                MessageBox.Show("Mã NCC và Tên NCC là bắt buộc!");
                return;
            }

            try
            {
                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand(
                    _nccId == null ? "sp_NCC_Insert" : "sp_NCC_Update", conn))
                {
                    cmd.CommandType = System.Data.CommandType.StoredProcedure;

                    if (_nccId != null)
                        cmd.Parameters.AddWithValue("@NCCId", _nccId);

                    cmd.Parameters.AddWithValue("@MaNCC", txtMaNCC.Text.Trim());
                    cmd.Parameters.AddWithValue("@TenNCC", txtTenNCC.Text.Trim());
                    cmd.Parameters.AddWithValue("@NguoiLienHe", (object)txtNguoiLienHe.Text.Trim() ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@DiaChi", (object)txtDiaChi.Text.Trim() ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@DienThoai", (object)txtDienThoai.Text.Trim() ?? DBNull.Value);
                    cmd.Parameters.AddWithValue("@Email", (object)txtEmail.Text.Trim() ?? DBNull.Value);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show("Lưu thành công!");
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                MessageBox.Show("Mã NCC đã tồn tại!");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {
            this.DialogResult = DialogResult.Cancel;
            this.Close();
        }
    }
}
