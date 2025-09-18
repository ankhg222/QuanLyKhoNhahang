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
    public partial class frmPhieuXuat : Form
    {
        public frmPhieuXuat()
        {
            InitializeComponent();
        }

        private void frmPhieuXuat_Load(object sender, EventArgs e)
        {
            dgvPhieuXuat.AutoGenerateColumns = true;
            dgvPhieuXuat.AllowUserToAddRows = false;
            dgvPhieuXuat.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            LoadPhieuXuat();
        }
        void LoadPhieuXuat(string keyword = null)
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("sp_PhieuXuat_List", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword",
                    string.IsNullOrWhiteSpace(keyword) ? (object)DBNull.Value : keyword.Trim());

                var dt = new DataTable();
                da.Fill(dt);
                dgvPhieuXuat.DataSource = dt;
            }
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            var f = new frmPhieuXuatEdit(null);
            if (f.ShowDialog() == DialogResult.OK) LoadPhieuXuat();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvPhieuXuat.CurrentRow == null) return;

            int id = (int)dgvPhieuXuat.CurrentRow.Cells["PXId"].Value;
            // true = chế độ xem (read-only)
            var f = new frmPhieuXuatEdit(id, isViewOnly: true);
            f.ShowDialog();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvPhieuXuat.CurrentRow == null) return;

            int id = (int)dgvPhieuXuat.CurrentRow.Cells["PXId"].Value;
            string maPX = dgvPhieuXuat.CurrentRow.Cells["MaPX"].Value.ToString();

            if (MessageBox.Show($"Xóa phiếu xuất {maPX} ?", "Xác nhận",
                MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;

            try
            {
                using (var conn = Db.GetConnection())
                using (var cmd = new SqlCommand("sp_PhieuXuat_Delete", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@PXId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadPhieuXuat();
            }
            catch (SqlException ex)
            {
                MessageBox.Show("SQL Error: " + ex.Message);
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            LoadPhieuXuat(txtTim.Text);
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Clear();
            LoadPhieuXuat();
        }

        private void dgvPhieuXuat_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }
    }
}
