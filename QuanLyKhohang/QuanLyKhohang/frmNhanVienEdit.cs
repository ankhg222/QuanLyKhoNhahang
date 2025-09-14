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
    public partial class frmNhanVienEdit : Form
    {
        public frmNhanVienEdit()
        {
            InitializeComponent();
        }
        private readonly int? _id; // null = thêm, != null = sửa

        public frmNhanVienEdit(int? id = null, string ma = "", string ten = "", string tinhTrang = "Đang làm", string sdt = "")
        {
            InitializeComponent();
            _id = id;

            txtMaNhanVien.Text = ma;
            txtTenNhanVien.Text = ten;
            txtSoDienThoai.Text = sdt;

            cmbTinhTrang.Items.Clear();
            cmbTinhTrang.Items.AddRange(new[] { "Đang làm", "Nghỉ" });
            cmbTinhTrang.SelectedItem = tinhTrang;
        }
        private bool CheckMaNV(string maNV)
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlCommand cmd = new SqlCommand("SELECT dbo.fn_CheckMaNV(@MaNV)", conn))
            {
                cmd.Parameters.AddWithValue("@MaNV", maNV);
                conn.Open();
                return (bool)cmd.ExecuteScalar();
            }
        }
        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtMaNhanVien.Text) ||
         string.IsNullOrWhiteSpace(txtTenNhanVien.Text) ||
         cmbTinhTrang.SelectedItem == null)
            {
                MessageBox.Show("Vui lòng nhập đầy đủ thông tin!");
                return;
            }

            try
            {
                if (_id == null) // Thêm
                {
                    if (CheckMaNV(txtMaNhanVien.Text.Trim()))
                    {
                        MessageBox.Show("Mã nhân viên đã tồn tại, vui lòng nhập mã khác!");
                        return;
                    }
                }

                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand(
                    _id == null ? "sp_ThemNhanVien" : "sp_SuaNhanVien", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    if (_id != null) cmd.Parameters.AddWithValue("@NVId", _id);

                    cmd.Parameters.AddWithValue("@MaNV", txtMaNhanVien.Text.Trim());
                    cmd.Parameters.AddWithValue("@TenNV", txtTenNhanVien.Text.Trim());
                    cmd.Parameters.AddWithValue("@TinhTrang", cmbTinhTrang.SelectedItem.ToString());
                    cmd.Parameters.AddWithValue("@SoDienThoai", txtSoDienThoai.Text.Trim());

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show(_id == null ? "Thêm nhân viên thành công!" : "Cập nhật nhân viên thành công!");
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }
        private void btnThoat_Click(object sender, EventArgs e)
        {
            Close();
        }

        private void cmbTinhTrang_SelectedIndexChanged(object sender, EventArgs e)
        {

        }

        private void frmNhanVienEdit_Load(object sender, EventArgs e)
        {

        }
    }
}
