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
    public partial class frmThongKe : Form
    {
        public frmThongKe()
        {
            InitializeComponent();
            cboKho.SelectionChangeCommitted += cboKho_SelectionChangeCommitted;
        }

        private void label7_Click(object sender, EventArgs e)
        {

        }

        private void frmThongKe_Load(object sender, EventArgs e)
        {
            dtTuNgay.Value = DateTime.Today.AddDays(-7);
            dtDenNgay.Value = DateTime.Today;

            // DataGridView setup
            dgvTonKho.AutoGenerateColumns = true;
            dgvTop.AutoGenerateColumns = true;
            dgvChiTiet.AutoGenerateColumns = true;
            dgvTonKho.AllowUserToAddRows = false;
            dgvTop.AllowUserToAddRows = false;
            dgvChiTiet.AllowUserToAddRows = false;

            LoadKho();
        }
        private object GetKhoIdParam()
        {
            var v = cboKho.SelectedValue;
            if (v == null) return DBNull.Value;
            if (v is DBNull) return DBNull.Value;
            return v;
        }
        private void SafeFormatTonKho()
        {
            if (dgvTonKho.Columns.Contains("SoLuong"))
                dgvTonKho.Columns["SoLuong"].DefaultCellStyle.Format = "N2";
            if (dgvTonKho.Columns.Contains("TongTienNhap"))
                dgvTonKho.Columns["TongTienNhap"].DefaultCellStyle.Format = "N0";
            if (dgvTonKho.Columns.Contains("TongTienXuat"))
                dgvTonKho.Columns["TongTienXuat"].DefaultCellStyle.Format = "N0";
            dgvTonKho.AutoResizeColumns();
        }

        private void SafeFormatTop()
        {
            if (dgvTop.Columns.Contains("SL"))
                dgvTop.Columns["SL"].DefaultCellStyle.Format = "N0";
            dgvTop.AutoResizeColumns();
        }

        private void SafeFormatChiTietNgay()
        {
            if (dgvChiTiet.Columns.Contains("Ngay"))
                dgvChiTiet.Columns["Ngay"].DefaultCellStyle.Format = "dd/MM/yyyy";
            dgvChiTiet.AutoResizeColumns();
        }

        // ===== Loaders =====
        private void LoadKho()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT KhoId, TenKho FROM Kho ORDER BY TenKho", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);

                // Thêm dòng “Tất cả kho”
                var row = dt.NewRow();
                row["KhoId"] = DBNull.Value;
                row["TenKho"] = "Tất cả kho";
                dt.Rows.InsertAt(row, 0);

                cboKho.DataSource = dt;
                cboKho.DisplayMember = "TenKho";
                cboKho.ValueMember = "KhoId";
            }
        }

        private void LoadTonKho()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_BCTonKho", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@KhoId", SqlDbType.Int).Value = GetKhoIdParam();

                var da = new SqlDataAdapter(cmd);
                var dt = new DataTable();
                da.Fill(dt);

                dgvTonKho.DataSource = dt;
                SafeFormatTonKho();
            }
        }

        private void LoadTopXuat()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_BCTopXuat", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@TuNgay", SqlDbType.Date).Value = dtTuNgay.Value.Date;
                cmd.Parameters.Add("@DenNgay", SqlDbType.Date).Value = dtDenNgay.Value.Date;
                cmd.Parameters.Add("@Top", SqlDbType.Int).Value = 10;
                cmd.Parameters.Add("@KhoId", SqlDbType.Int).Value = GetKhoIdParam();

                var da = new SqlDataAdapter(cmd);
                var dt = new DataTable();
                da.Fill(dt);

                dgvTop.DataSource = dt;
                SafeFormatTop();
            }
        }

        private void LoadTongHopNhapXuat()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_BCTongHopNhapXuat", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@TuNgay", SqlDbType.Date).Value = dtTuNgay.Value.Date;
                cmd.Parameters.Add("@DenNgay", SqlDbType.Date).Value = dtDenNgay.Value.Date;
                cmd.Parameters.Add("@KhoId", SqlDbType.Int).Value = GetKhoIdParam();

                using (var da = new SqlDataAdapter(cmd))
                {
                    var ds = new DataSet();
                    da.Fill(ds);

                    // Bảng 1: tổng hợp
                    if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                    {
                        var r = ds.Tables[0].Rows[0];
                        lblTongNhap.Text = "Tổng nhập: " + Convert.ToDecimal(r["TongNhap"]).ToString("N0");
                        lblTongXuat.Text = "Tổng xuất: " + Convert.ToDecimal(r["TongXuat"]).ToString("N0");
                        lblSoPN.Text = "Số phiếu nhập: " + r["SoPhieuNhap"].ToString();
                        lblSoPX.Text = "Số phiếu xuất: " + r["SoPhieuXuat"].ToString();
                    }
                    else
                    {
                        lblTongNhap.Text = "Tổng nhập: 0";
                        lblTongXuat.Text = "Tổng xuất: 0";
                        lblSoPN.Text = "Số phiếu nhập: 0";
                        lblSoPX.Text = "Số phiếu xuất: 0";
                    }

                    // Bảng 2: chi tiết theo ngày
                    if (ds.Tables.Count > 1)
                    {
                        dgvChiTiet.DataSource = ds.Tables[1];
                        SafeFormatChiTietNgay();
                    }
                    else
                    {
                        dgvChiTiet.DataSource = null;
                    }
                }
            }
        }


        private void btnXem_Click(object sender, EventArgs e)
        {
           
        }

        private void TonKho_Click(object sender, EventArgs e)
        {
          
        }

        private void Top_Click(object sender, EventArgs e)
        {
            
        }

        private void tabControl1_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (tabControl1.SelectedTab == TonKho)
                LoadTonKho();
            else if (tabControl1.SelectedTab == Top)
                LoadTopXuat();
        }

        private void btnXem_Click_1(object sender, EventArgs e)
        {
            LoadTongHopNhapXuat();
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {

        }

        private void TongHop_Click(object sender, EventArgs e)
        {

        }
        private void cboKho_SelectionChangeCommitted(object sender, EventArgs e)
        {
            if (tabControl1.SelectedTab == TonKho) LoadTonKho();
            if (tabControl1.SelectedTab == Top) LoadTopXuat();

        }
    }
}
