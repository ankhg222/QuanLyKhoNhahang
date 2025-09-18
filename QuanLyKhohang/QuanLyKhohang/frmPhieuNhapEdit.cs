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
    public partial class frmPhieuNhapEdit : Form
    {
        private readonly int? _id;  // null = thêm mới, != null = sửa
        private readonly bool _isViewOnly;

        public frmPhieuNhapEdit(int? id = null, bool isViewOnly = false)
        {
            InitializeComponent();
            _id = id;
            _isViewOnly = isViewOnly;
        }

        private void frmPhieuNhapEdit_Load(object sender, EventArgs e)
        {
            LoadKho();
            LoadNCC();
            LoadHangHoa();

            if (_id != null)
            {
                LoadPhieuNhapChiTiet((int)_id);

                if (_isViewOnly)
                {
                    // Disable tất cả input
                    txtMaPN.ReadOnly = true;
                    dtNgayNhap.Enabled = false;
                    cboKho.Enabled = false;
                    cboNCC.Enabled = false;
                    txtGhiChu.ReadOnly = true;
                    dgvChiTiet.ReadOnly = true;

                    btnLuu.Visible = false;   // ẩn nút lưu
                }
            }
            else
            {
                dtNgayNhap.Value = DateTime.Today;
            }
        }
        void LoadPhieuNhapChiTiet(int pnId)
        {
            using (var conn = Db.GetConnection())
            {
                // Lấy header phiếu nhập từ view
                using (var da = new SqlDataAdapter(
                    "SELECT DISTINCT PNId, MaPN, NgayNhap, TenKho, TenNCC, TongChi, GhiChu, CreatedAt " +
                    "FROM v_PhieuNhapChiTiet WHERE PNId=@PNId", conn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@PNId", pnId);
                    var dt = new DataTable();
                    da.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        DataRow r = dt.Rows[0];
                        txtMaPN.Text = r["MaPN"].ToString();
                        dtNgayNhap.Value = Convert.ToDateTime(r["NgayNhap"]);
                        txtGhiChu.Text = r["GhiChu"].ToString();

                        // Hiển thị bằng text thay vì SelectedValue
                        cboKho.Text = r["TenKho"].ToString();
                        cboNCC.Text = r["TenNCC"].ToString();
                    }
                }

                // Lấy chi tiết phiếu nhập từ view
                using (var da = new SqlDataAdapter(
                    "SELECT TenHang, SoLuong, DonGia, ThanhTien " +
                    "FROM v_PhieuNhapChiTiet WHERE PNId=@PNId", conn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@PNId", pnId);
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

        void LoadNCC()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT NCCId, TenNCC FROM NhaCungCap", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);
                cboNCC.DataSource = dt;
                cboNCC.DisplayMember = "TenNCC";
                cboNCC.ValueMember = "NCCId";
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
                colHang.Name = "HangId";  // ✅ thêm dòng này để sau có thể row.Cells["HangId"]

                dgvChiTiet.Columns.Add(colHang);
                dgvChiTiet.Columns.Add("SoLuong", "Số lượng");
            }
        }

        private void btnLuu_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtMaPN.Text) || cboKho.SelectedValue == null || cboNCC.SelectedValue == null)
            {
                MessageBox.Show("Nhập đầy đủ Mã phiếu, Kho, NCC!");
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

                    dtChiTiet.Rows.Add(
                        (int)row.Cells["HangId"].Value,
                        Convert.ToDecimal(row.Cells["SoLuong"].Value)
                    );
                }

                using (var conn = Db.GetConnection())
                using (var cmd = new SqlCommand("sp_PhieuNhap_Insert", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@MaPN", txtMaPN.Text.Trim());
                    cmd.Parameters.AddWithValue("@NgayNhap", dtNgayNhap.Value);
                    cmd.Parameters.AddWithValue("@KhoId", (int)cboKho.SelectedValue);
                    cmd.Parameters.AddWithValue("@NCCId", (int)cboNCC.SelectedValue);
                    cmd.Parameters.AddWithValue("@GhiChu", txtGhiChu.Text.Trim());
                    cmd.Parameters.AddWithValue("@CreatedBy", CurrentUser.UserId);

                    SqlParameter p = cmd.Parameters.AddWithValue("@ChiTiet", dtChiTiet);
                    p.SqlDbType = SqlDbType.Structured;
                    p.TypeName = "dbo.PNCT_Type";

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show("Thêm phiếu nhập thành công!");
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

        private void dgvChiTiet_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }
    }
}
