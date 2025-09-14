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
    public partial class frmKho : Form
    {
        public frmKho()
        {
            InitializeComponent();
        }

        private void frmKho_Load(object sender, EventArgs e)
        {
            dgvKho.AutoGenerateColumns = true;
            dgvKho.AllowUserToAddRows = false;
            dgvKho.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            LoadKho();
        }
        void LoadKho(string keyword = null)
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("sp_Kho_List", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword",
                    string.IsNullOrWhiteSpace(keyword) ? (object)DBNull.Value : keyword.Trim());

                var dt = new DataTable();
                da.Fill(dt);
                dgvKho.DataSource = dt;
            }
        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            var f = new frmKhoEdit();                    // chế độ Thêm
            if (f.ShowDialog() == DialogResult.OK) LoadKho();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvKho.CurrentRow == null) return;
            var dto = new KhoDto
            {
                KhoId = (int)dgvKho.CurrentRow.Cells["KhoId"].Value,
                MaKho = dgvKho.CurrentRow.Cells["MaKho"].Value?.ToString(),
                TenKho = dgvKho.CurrentRow.Cells["TenKho"].Value?.ToString(),
                TrangThai = dgvKho.CurrentRow.Cells["TrangThai"].Value?.ToString()
            };
            var f = new frmKhoEdit(dto);                 // chế độ Sửa
            if (f.ShowDialog() == DialogResult.OK) LoadKho();
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvKho.CurrentRow == null) return;
            int id = (int)dgvKho.CurrentRow.Cells["KhoId"].Value;
            string ten = dgvKho.CurrentRow.Cells["TenKho"].Value?.ToString();

            if (MessageBox.Show($"Xoá kho: {ten} ?", "Xác nhận",
                MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;

            try
            {
                using (var conn = Db.GetConnection())
                using (var cmd = new SqlCommand("sp_Kho_Delete", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@KhoId", id);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                LoadKho();
            }
            catch (SqlException ex)
            {
                MessageBox.Show(ex.Message);
            }
        }
        public class KhoDto
        {
            public int KhoId { get; set; }
            public string MaKho { get; set; }
            public string TenKho { get; set; }
            public string TrangThai { get; set; }
        }

        private void btnTim_Click_1(object sender, EventArgs e)
        {
            LoadKho(txtTim.Text);
        }

        private void btnLamMoi_Click_1(object sender, EventArgs e)
        {
            LoadKho();
        }

        private void panel1_Paint(object sender, PaintEventArgs e)
        {

        }
    }
}
