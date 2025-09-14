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
    public partial class frmNhomHangEdit : Form
    {
        public frmNhomHangEdit()
        {
            _nhomId = null;
            InitializeComponent();
        }
        private readonly int? _nhomId;  // null = thêm, có giá trị = sửa

        // Constructor cho thêm
        public frmNhomHangEdit(int id, string ma, string ten, string mota)
        {
            InitializeComponent();
            _nhomId = id;
            txtMaNhom.Text = ma;
            txtTenNhom.Text = ten;
            txtMoTa.Text = mota;
        }
        private void frmNhomHangEdit_Load(object sender, EventArgs e)
        {

        }
        private bool CheckMaNhomTonTai(string maNhom)
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("SELECT dbo.fn_NhomHang_Exists(@MaNhom)", conn))
            {
                cmd.Parameters.AddWithValue("@MaNhom", maNhom.Trim());
                conn.Open();
                return (bool)cmd.ExecuteScalar();
            }
        }

        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtMaNhom.Text) ||
        string.IsNullOrWhiteSpace(txtTenNhom.Text))
            {
                MessageBox.Show("Vui lòng nhập đầy đủ Mã nhóm và Tên nhóm!");
                return;
            }

            try
            {
                if (_nhomId == null) // Thêm mới
                {
                    if (CheckMaNhomTonTai(txtMaNhom.Text))
                    {
                        MessageBox.Show("Mã nhóm đã tồn tại, vui lòng nhập mã khác!");
                        return;
                    }
                    InsertNhomHang();
                }
                else // Sửa
                {
                    UpdateNhomHang();
                }

                DialogResult = DialogResult.OK; // báo về form cha là thành công
                Close();
            }
            catch (SqlException ex)
            {
                MessageBox.Show("Lỗi SQL: " + ex.Message);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }
        private void InsertNhomHang()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlCommand cmd = new SqlCommand("sp_NhomHang_Insert", conn))
            {
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@MaNhom", txtMaNhom.Text.Trim());
                cmd.Parameters.AddWithValue("@TenNhom", txtTenNhom.Text.Trim());
                cmd.Parameters.AddWithValue("@MoTa",
                    string.IsNullOrWhiteSpace(txtMoTa.Text) ? (object)DBNull.Value : txtMoTa.Text.Trim());

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void UpdateNhomHang()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlCommand cmd = new SqlCommand("sp_NhomHang_Update", conn))
            {
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@NhomId", _nhomId);
                cmd.Parameters.AddWithValue("@MaNhom", txtMaNhom.Text.Trim());
                cmd.Parameters.AddWithValue("@TenNhom", txtTenNhom.Text.Trim());
                cmd.Parameters.AddWithValue("@MoTa",
                    string.IsNullOrWhiteSpace(txtMoTa.Text) ? (object)DBNull.Value : txtMoTa.Text.Trim());

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {
            this.Close();
        }
    }
}
