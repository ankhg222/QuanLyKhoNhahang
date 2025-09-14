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
    public partial class frmPhieuNhap : Form
    {
        public frmPhieuNhap()
        {
            InitializeComponent();
        }

        private void frmPhieuNhap_Load(object sender, EventArgs e)
        {
            dgvPhieuNhap.AutoGenerateColumns = true;
            dgvPhieuNhap.AllowUserToAddRows = false;
            dgvPhieuNhap.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            LoadPhieuNhap();
        }
        void LoadPhieuNhap(string keyword = null)
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("sp_PhieuNhap_List", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword",
                    string.IsNullOrWhiteSpace(keyword) ? (object)DBNull.Value : keyword.Trim());

                var dt = new DataTable();
                da.Fill(dt);
                dgvPhieuNhap.DataSource = dt;
            }
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            var f = new frmPhieuNhapEdit(); // form nhập mới
            if (f.ShowDialog() == DialogResult.OK)
                LoadPhieuNhap();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvPhieuNhap.CurrentRow == null) return;

            int id = (int)dgvPhieuNhap.CurrentRow.Cells["PNId"].Value;

            var f = new frmPhieuNhapEdit(id); // truyền id sang form edit
            if (f.ShowDialog() == DialogResult.OK)
                LoadPhieuNhap();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvPhieuNhap.CurrentRow == null) return;

            int id = (int)dgvPhieuNhap.CurrentRow.Cells["PNId"].Value;
            string maPN = dgvPhieuNhap.CurrentRow.Cells["MaPN"].Value.ToString();

            if (MessageBox.Show($"Xóa phiếu nhập {maPN} ?", "Xác nhận",
                MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;

            try
            {
                using (var conn = Db.GetConnection())
                using (var cmd = new SqlCommand("sp_PhieuNhap_Delete", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@PNId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadPhieuNhap();
            }
            catch (SqlException ex)
            {
                MessageBox.Show("SQL Error: " + ex.Message);
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            LoadPhieuNhap(txtTim.Text);
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Clear();
            LoadPhieuNhap();
        }
    }
}
