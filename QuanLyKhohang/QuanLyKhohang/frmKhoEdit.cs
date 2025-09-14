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
using static QuanLyKhohang.frmKho;

namespace QuanLyKhohang
{
    public partial class frmKhoEdit : Form
    {
        public frmKhoEdit()
        {
            InitializeComponent();
        }
        private readonly KhoDto _edit;   // null = Thêm, != null = Sửa
        public frmKhoEdit(KhoDto edit = null)
        {
            InitializeComponent();
            _edit = edit;
        }

        private void frmKhoEdit_Load(object sender, EventArgs e)
        {
            cboTrangThai.Items.Clear();
            cboTrangThai.Items.AddRange(new[] { "Hoạt động", "Ngưng" });

            if (_edit == null)            // Thêm
            {
                cboTrangThai.SelectedIndex = 0;
                return;
            }

            // Sửa
            txtMaKho.Text = _edit.MaKho;
            txtTenKho.Text = _edit.TenKho;
            cboTrangThai.SelectedItem = _edit.TrangThai;
        }

        bool CheckMaKhoTonTai(string maKho)
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("SELECT dbo.fn_Kho_Exists(@MaKho)", conn))
            {
                cmd.Parameters.AddWithValue("@MaKho", maKho.Trim());
                conn.Open();
                var result = (bool)cmd.ExecuteScalar();
                return result;
            }
        }

        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtMaKho.Text) ||
        string.IsNullOrWhiteSpace(txtTenKho.Text) ||
        cboTrangThai.SelectedItem == null)
            {
                MessageBox.Show("Nhập đủ MaKho, TenKho, TrangThai.");
                return;
            }

            try
            {
                if (_edit == null) // thêm mới
                {
                    if (CheckMaKhoTonTai(txtMaKho.Text))
                    {
                        MessageBox.Show("Mã kho đã tồn tại. Vui lòng nhập mã khác.");
                        return;
                    }
                    InsertKho();
                }
                else
                {
                    UpdateKho();
                }

                DialogResult = DialogResult.OK;
                Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }
        void InsertKho()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_Kho_Insert", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@MaKho", txtMaKho.Text.Trim());
                cmd.Parameters.AddWithValue("@TenKho", txtTenKho.Text.Trim());
                cmd.Parameters.AddWithValue("@TrangThai", cboTrangThai.SelectedItem.ToString());
                cmd.Parameters.AddWithValue("@CreatedBy",
                    CurrentUser.UserId > 0 ? (object)CurrentUser.UserId : DBNull.Value);

                conn.Open();
                cmd.ExecuteScalar();
            }
        }

        void UpdateKho()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_Kho_Update", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@KhoId", _edit.KhoId);
                cmd.Parameters.AddWithValue("@MaKho", txtMaKho.Text.Trim());
                cmd.Parameters.AddWithValue("@TenKho", txtTenKho.Text.Trim());
                cmd.Parameters.AddWithValue("@TrangThai", cboTrangThai.SelectedItem.ToString());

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
