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
    public partial class frmNhaCungCap : Form
    {
        public frmNhaCungCap()
        {
            InitializeComponent();
        }

        private void frmNhaCungCap_Load(object sender, EventArgs e)
        {
            LoadNCC();
        }
        private void LoadNCC()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM NhaCungCap", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNCC.DataSource = dt;
            }

            dgvNCC.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvNCC.AllowUserToAddRows = false;
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Text = "";
            LoadNCC();
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            frmNCCEdit f = new frmNCCEdit();
            if (f.ShowDialog() == DialogResult.OK)
            {
                LoadNCC();
            }
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvNCC.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvNCC.CurrentRow.Cells["NCCId"].Value);
            string ma = dgvNCC.CurrentRow.Cells["MaNCC"].Value.ToString();
            string ten = dgvNCC.CurrentRow.Cells["TenNCC"].Value.ToString();
            string nguoilh = dgvNCC.CurrentRow.Cells["NguoiLienHe"].Value?.ToString();
            string diachi = dgvNCC.CurrentRow.Cells["DiaChi"].Value?.ToString();
            string dienthoai = dgvNCC.CurrentRow.Cells["DienThoai"].Value?.ToString();
            string email = dgvNCC.CurrentRow.Cells["Email"].Value?.ToString();

            frmNCCEdit f = new frmNCCEdit(id, ma, ten, nguoilh, diachi, dienthoai, email);
            if (f.ShowDialog() == DialogResult.OK)
            {
                LoadNCC();
            }
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvNCC.CurrentRow == null) return;
            int id = Convert.ToInt32(dgvNCC.CurrentRow.Cells["NCCId"].Value);

            if (MessageBox.Show("Bạn có chắc muốn xóa nhà cung cấp này?",
                "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) == DialogResult.Yes)
            {
                using (SqlConnection conn = Db.GetConnection())
                using (SqlCommand cmd = new SqlCommand("sp_NCC_Delete", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@NCCId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadNCC();
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            string keyword = txtTim.Text.Trim();

            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("sp_NCC_Search", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword", keyword);

                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvNCC.DataSource = dt;
            }
        }

        private void dgvNCC_CellContentClick(object sender, DataGridViewCellEventArgs e)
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
