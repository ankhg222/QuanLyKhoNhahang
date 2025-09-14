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
        public frmPhieuNhapEdit(int? id = null)
        {
            InitializeComponent();
            _id = id;
        }

        private void frmPhieuNhapEdit_Load(object sender, EventArgs e)
        {
            LoadKho();
            LoadNCC();
            LoadHangHoa();

            if (_id != null) // chế độ sửa
                LoadPhieuNhapChiTiet((int)_id);
            else
                dtNgayNhap.Value = DateTime.Today;
        }
        void LoadPhieuNhapChiTiet(int pnId)
        {
            using (var conn = Db.GetConnection())
            {
                // Load header phiếu nhập
                using (var cmd = new SqlCommand("SELECT * FROM PhieuNhap WHERE PNId=@PNId", conn))
                {
                    cmd.Parameters.AddWithValue("@PNId", pnId);
                    conn.Open();
                    using (var rd = cmd.ExecuteReader())
                    {
                        if (rd.Read())
                        {
                            txtMaPN.Text = rd["MaPN"].ToString();
                            dtNgayNhap.Value = Convert.ToDateTime(rd["NgayNhap"]);
                            cboKho.SelectedValue = (int)rd["KhoId"];
                            cboNCC.SelectedValue = (int)rd["NCCId"];
                            txtGhiChu.Text = rd["GhiChu"].ToString();
                        }
                    }
                    conn.Close();
                }

                // Load chi tiết phiếu nhập
                using (var da = new SqlDataAdapter(
                    "SELECT HangId, SoLuong, DonGia FROM PhieuNhapCT WHERE PNId=@PNId", conn))
                {
                    da.SelectCommand.Parameters.AddWithValue("@PNId", pnId);
                    var dt = new DataTable();
                    da.Fill(dt);

                    foreach (DataRow row in dt.Rows)
                    {
                        dgvChiTiet.Rows.Add(
                            row["HangId"],
                            row["SoLuong"],
                            row["DonGia"]
                        );
                    }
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
