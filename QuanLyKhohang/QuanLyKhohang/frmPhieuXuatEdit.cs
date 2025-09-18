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
    public partial class frmPhieuXuatEdit : Form
    {
        private readonly int? _id;  // null = thêm, != null = sửa
        private readonly bool _isViewOnly;
        public frmPhieuXuatEdit(int? id , bool isViewOnly = false)
        {
            InitializeComponent();
            _id = id;
            _isViewOnly = isViewOnly;
        }

        private void frmPhieuXuatEdit_Load(object sender, EventArgs e)
        {

            LoadKho();
            LoadNhanVien();
            LoadHangHoa();

            if (_id != null)
                LoadPhieuXuatChiTiet((int)_id);
            else
                dtNgayXuat.Value = DateTime.Today;

            if (_isViewOnly)
            {
                txtMaPX.ReadOnly = true;
                cboKho.Enabled = false;
                cboNhanVien.Enabled = false;
                txtGhiChu.ReadOnly = true;
                dgvChiTiet.ReadOnly = true;
                btnLuu.Visible = false;
            }
        
        }
        private void LoadPhieuXuatChiTiet(int id)
        {
            using (var conn = Db.GetConnection())
            {
                // Header
                using (var da = new SqlDataAdapter(
                    "SELECT DISTINCT PXId, MaPX, NgayXuat, TenKho, TenNV, TongThu, GhiChu " +
                    "FROM v_PhieuXuatChiTiet WHERE PXId=@PXId", conn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@PXId", id);
                    var dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        var r = dt.Rows[0];
                        txtMaPX.Text = r["MaPX"].ToString();
                        dtNgayXuat.Value = Convert.ToDateTime(r["NgayXuat"]);
                        txtGhiChu.Text = r["GhiChu"].ToString();

                        cboKho.Text = r["TenKho"].ToString();
                        cboNhanVien.Text = r["TenNV"].ToString();
                    }
                }

                // Chi tiết
                using (var da = new SqlDataAdapter(
                    "SELECT TenHang, SoLuong, DonGia, ThanhTien " +
                    "FROM v_PhieuXuatChiTiet WHERE PXId=@PXId", conn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@PXId", id);
                    var dtCT = new DataTable();
                    da.Fill(dtCT);

                    dgvChiTiet.Columns.Clear();
                    dgvChiTiet.DataSource = dtCT;
                }
            }
        }
        void LoadKho()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT KhoId, TenKho FROM Kho", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);
                cboKho.DataSource = dt;
                cboKho.DisplayMember = "TenKho";
                cboKho.ValueMember = "KhoId";
            }
        }

        void LoadNhanVien()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT NVId, TenNV FROM NhanVienLayHang", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);
                cboNhanVien.DataSource = dt;
                cboNhanVien.DisplayMember = "TenNV";
                cboNhanVien.ValueMember = "NVId";
                cboNhanVien.SelectedIndex = -1;
            }
        }

        void LoadHangHoa()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT HangId, TenHang FROM HangHoa", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);

                DataGridViewComboBoxColumn colHang = new DataGridViewComboBoxColumn();
                colHang.DataSource = dt;
                colHang.DisplayMember = "TenHang";
                colHang.ValueMember = "HangId";
                colHang.DataPropertyName = "HangId";
                colHang.HeaderText = "Hàng hóa";

                dgvChiTiet.Columns.Add(colHang);
                colHang.Name = "HangId";
                dgvChiTiet.Columns.Add("SoLuong", "Số lượng");
            }
        }
        private decimal GetTonKho(int khoId, int hangId)
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("SELECT SoLuong FROM TonKho WHERE KhoId=@KhoId AND HangId=@HangId", conn))
            {
                cmd.Parameters.AddWithValue("@KhoId", khoId);
                cmd.Parameters.AddWithValue("@HangId", hangId);

                conn.Open();
                var result = cmd.ExecuteScalar();
                return result == null ? 0 : Convert.ToDecimal(result);
            }
        }
        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (_isViewOnly)
            {
                MessageBox.Show("Chế độ chỉ xem, không thể lưu.");
                return;
            }

            if (string.IsNullOrWhiteSpace(txtMaPX.Text) || cboKho.SelectedValue == null)
            {
                MessageBox.Show("Nhập đầy đủ Mã phiếu, Kho!");
                return;
            }

            try
            {
                DataTable dtChiTiet = new DataTable();
                dtChiTiet.Columns.Add("HangId", typeof(int));
                dtChiTiet.Columns.Add("SoLuong", typeof(decimal));

                foreach (DataGridViewRow row in dgvChiTiet.Rows)
                {
                    if (row.IsNewRow) continue;
                    if (row.Cells["HangId"].Value == null) continue;

                    int hangId = (int)row.Cells["HangId"].Value;
                    decimal soLuong = Convert.ToDecimal(row.Cells["SoLuong"].Value);

                    decimal tonKho = GetTonKho((int)cboKho.SelectedValue, hangId);
                    if (soLuong > tonKho)
                    {
                        MessageBox.Show($"Số lượng xuất cho hàng {hangId} vượt tồn kho ({tonKho}).");
                        return;
                    }

                    dtChiTiet.Rows.Add(hangId, soLuong);
                }

                using (var conn = Db.GetConnection())
                using (var cmd = new SqlCommand("sp_PhieuXuat_Insert", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@MaPX", txtMaPX.Text.Trim());
                    cmd.Parameters.AddWithValue("@NgayXuat", dtNgayXuat.Value);
                    cmd.Parameters.AddWithValue("@KhoId", (int)cboKho.SelectedValue);
                    cmd.Parameters.AddWithValue("@NVLayHangId", cboNhanVien.SelectedValue ?? (object)DBNull.Value);
                    cmd.Parameters.AddWithValue("@GhiChu", txtGhiChu.Text.Trim());
                    cmd.Parameters.AddWithValue("@CreatedBy", CurrentUser.UserId);

                    SqlParameter p = cmd.Parameters.AddWithValue("@ChiTiet", dtChiTiet);
                    p.SqlDbType = SqlDbType.Structured;
                    p.TypeName = "dbo.PXCT_Type";

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show("Thêm phiếu xuất thành công!");
                this.DialogResult = DialogResult.OK;
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi: " + ex.Message);
            }
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {
            this.Close();
        }
    }
}
