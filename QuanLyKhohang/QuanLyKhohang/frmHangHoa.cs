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
    public partial class frmHangHoa : Form
    {
        public frmHangHoa()
        {
            InitializeComponent();

        }

        private void btnThem_Click(object sender, EventArgs e)
        {
            frmHangHoaEdit f = new frmHangHoaEdit();
            if (f.ShowDialog() == DialogResult.OK)
                LoadHangHoa();
        }
        private void LoadHangHoa()
        {
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT h.HangId, h.TenHang, h.DonGiaNhap, h.DonGiaXuat, " +
                "n.TenNhom, c.TenNCC " +
                "FROM HangHoa h " +
                "JOIN NhomHang n ON h.NhomId=n.NhomId " +
                "LEFT JOIN NhaCungCap c ON h.NCCId=c.NCCId", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvHangHoa.DataSource = dt;
            }

            dgvHangHoa.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvHangHoa.AllowUserToAddRows = false;
        }
        private void frmHangHoa_Load(object sender, EventArgs e)
        {
            LoadHangHoa();
        }

        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvHangHoa.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvHangHoa.CurrentRow.Cells["HangId"].Value);
            string ten = dgvHangHoa.CurrentRow.Cells["TenHang"].Value?.ToString();
            decimal nhap = Convert.ToDecimal(dgvHangHoa.CurrentRow.Cells["DonGiaNhap"].Value);
            decimal xuat = Convert.ToDecimal(dgvHangHoa.CurrentRow.Cells["DonGiaXuat"].Value);

            // Mở form Edit để sửa
            var f = new frmHangHoaEdit(id, ten, nhap, xuat);
            if (f.ShowDialog() == DialogResult.OK)
            {
                LoadHangHoa(); // load lại grid sau khi sửa
            }
        }

        private void btnTim_Click(object sender, EventArgs e)
        {
            string keyword = txtTim.Text.Trim();
            using (SqlConnection conn = Db.GetConnection())
            using (SqlDataAdapter da = new SqlDataAdapter("sp_HangHoa_Search", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                da.SelectCommand.Parameters.AddWithValue("@Keyword", keyword);

                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvHangHoa.DataSource = dt;
            }
        }

        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            txtTim.Clear();
            LoadHangHoa();
        }

        private void dgvHangHoa_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvHangHoa.CurrentRow == null) return;

            int id = Convert.ToInt32(dgvHangHoa.CurrentRow.Cells["HangId"].Value);
            string ten = dgvHangHoa.CurrentRow.Cells["TenHang"].Value?.ToString();

            if (MessageBox.Show($"Bạn có chắc chắn muốn xóa hàng: {ten} ?",
                "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) == DialogResult.Yes)
            {
                try
                {
                    using (SqlConnection conn = Db.GetConnection())
                    using (SqlCommand cmd = new SqlCommand("sp_HangHoa_Delete", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@HangId", id);
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                    LoadHangHoa();
                    MessageBox.Show("Xóa thành công!");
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
        }

        private void txtTim_TextChanged(object sender, EventArgs e)
        {

        }
    }
}
