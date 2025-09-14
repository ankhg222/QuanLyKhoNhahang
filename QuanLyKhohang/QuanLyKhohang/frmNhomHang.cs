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
    public partial class frmNhomHang : Form
    {
        public frmNhomHang()
        {
            InitializeComponent();
        }
        private void LoadNhomHang()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM NhomHang", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNhomHang.DataSource = dt;
            }

            dgvNhomHang.AllowUserToAddRows = false;
            dgvNhomHang.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        }
        private void btnThem_Click(object sender, EventArgs e)
        {
            frmNhomHangEdit f = new frmNhomHangEdit();
            if (f.ShowDialog() == DialogResult.OK)
                LoadNhomHang();
        }

        private void frmNhomHang_Load(object sender, EventArgs e)
        {
            LoadNhomHang();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvNhomHang.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvNhomHang.CurrentRow.Cells["NhomId"].Value);
            string ma = dgvNhomHang.CurrentRow.Cells["MaNhom"].Value.ToString();
            string ten = dgvNhomHang.CurrentRow.Cells["TenNhom"].Value.ToString();
            string mota = dgvNhomHang.CurrentRow.Cells["MoTa"].Value?.ToString();

            frmNhomHangEdit f = new frmNhomHangEdit(id, ma, ten, mota);
            if (f.ShowDialog() == DialogResult.OK)
                LoadNhomHang();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvNhomHang.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvNhomHang.CurrentRow.Cells["NhomId"].Value);

            if (MessageBox.Show("Bạn có chắc muốn xóa nhóm hàng này?",
                "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) == DialogResult.Yes)
            {
                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand("sp_NhomHang_Delete", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@NhomId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadNhomHang();
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            string keyword = txtTim.Text.Trim();
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("sp_NhomHang_Search", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword", keyword);

                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNhomHang.DataSource = dt;
            }
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Text = "";
            LoadNhomHang();
        }

        private void dgvNhomHang_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void txtTim_TextChanged(object sender, EventArgs e)
        {

        }

        private void panel1_Paint(object sender, PaintEventArgs e)
        {

        }
    }
}
