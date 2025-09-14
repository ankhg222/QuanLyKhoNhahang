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
    public partial class frmNhanVien : Form
    {
        public frmNhanVien()
        {
            InitializeComponent();
        }

        private void frmNhanVien_Load(object sender, EventArgs e)
        {
            LoadNhanVien();
        }
        private void LoadNhanVien()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM NhanVienLayHang", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNhanVien.DataSource = dt;
            }
            dgvNhanVien.AllowUserToAddRows = false;
            dgvNhanVien.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            frmNhanVienEdit f = new frmNhanVienEdit();
            if (f.ShowDialog() == DialogResult.OK)
                LoadNhanVien();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvNhanVien.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvNhanVien.CurrentRow.Cells["NVId"].Value);
            string ma = dgvNhanVien.CurrentRow.Cells["MaNV"].Value.ToString();
            string ten = dgvNhanVien.CurrentRow.Cells["TenNV"].Value.ToString();
            string tinhTrang = dgvNhanVien.CurrentRow.Cells["TinhTrang"].Value.ToString();
            string sdt = dgvNhanVien.CurrentRow.Cells["SoDienThoai"].Value?.ToString();

            frmNhanVienEdit f = new frmNhanVienEdit(id, ma, ten, tinhTrang, sdt);
            if (f.ShowDialog() == DialogResult.OK)
                LoadNhanVien();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvNhanVien.CurrentRow == null) return;
            int id = Convert.ToInt32(dgvNhanVien.CurrentRow.Cells["NVId"].Value);

            if (MessageBox.Show("Bạn có chắc muốn xóa nhân viên này?", "Xác nhận",
                MessageBoxButtons.YesNo) == DialogResult.Yes)
            {
                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand("sp_XoaNhanVien", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@NVId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadNhanVien();
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("sp_TimNhanVien", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword", txtTim.Text.Trim());

                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNhanVien.DataSource = dt;
            }
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Clear();
            LoadNhanVien();
        }
    }
}
