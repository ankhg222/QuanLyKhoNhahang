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
        }

        private void label7_Click(object sender, EventArgs e)
        {

        }

        private void frmThongKe_Load(object sender, EventArgs e)
        {
            dtTuNgay.Value = DateTime.Today.AddDays(-7);
            dtDenNgay.Value = DateTime.Today;
            LoadKho();
        }
        void LoadKho()
        {
            using (var conn = Db.GetConnection())
            using (var da = new SqlDataAdapter("SELECT KhoId, TenKho FROM Kho", conn))
            {
                var dt = new DataTable();
                da.Fill(dt);

                // thêm dòng "Tất cả"
                DataRow row = dt.NewRow();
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
                cmd.Parameters.AddWithValue("@KhoId",
                    cboKho.SelectedValue == DBNull.Value ? (object)DBNull.Value : cboKho.SelectedValue);

                var da = new SqlDataAdapter(cmd);
                var dt = new DataTable();
                da.Fill(dt);

                dgvTonKho.DataSource = dt;
                dgvTonKho.Columns["SoLuong"].DefaultCellStyle.Format = "N2";
                dgvTonKho.Columns["TongTienNhap"].DefaultCellStyle.Format = "N0";
                dgvTonKho.Columns["TongTienXuat"].DefaultCellStyle.Format = "N0";
                dgvTonKho.AutoResizeColumns();
            }
        }


        private void btnXem_Click(object sender, EventArgs e)
        {
          
        }

        private void TonKho_Click(object sender, EventArgs e)
        {
          
        }
        private void LoadTopXuat()
        {
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_BCTopXuat", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@TuNgay", dtTuNgay.Value.Date);
                cmd.Parameters.AddWithValue("@DenNgay", dtDenNgay.Value.Date);
                cmd.Parameters.AddWithValue("@Top", 10);
                cmd.Parameters.AddWithValue("@KhoId",
                    cboKho.SelectedValue == DBNull.Value ? (object)DBNull.Value : cboKho.SelectedValue);

                var da = new SqlDataAdapter(cmd);
                var dt = new DataTable();
                da.Fill(dt);

                dgvTop.DataSource = dt;
                dgvTop.Columns["SL"].DefaultCellStyle.Format = "N0";
                dgvTop.AutoResizeColumns();
            }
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
            using (var conn = Db.GetConnection())
            using (var cmd = new SqlCommand("sp_BCTongHopNhapXuat", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@TuNgay", dtTuNgay.Value.Date);
                cmd.Parameters.AddWithValue("@DenNgay", dtDenNgay.Value.Date);
                if (cboKho.SelectedValue == DBNull.Value)
                    cmd.Parameters.AddWithValue("@KhoId", DBNull.Value);
                else
                    cmd.Parameters.AddWithValue("@KhoId", cboKho.SelectedValue);

                conn.Open();
                using (var da = new SqlDataAdapter(cmd))
                {
                    var ds = new DataSet();
                    da.Fill(ds);

                    // Bảng 1: Tổng hợp
                    if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                    {
                        var r = ds.Tables[0].Rows[0];
                        lblTongNhap.Text = "Tổng nhập: " + ((decimal)r["TongNhap"]).ToString("N0");
                        lblTongXuat.Text = "Tổng xuất: " + ((decimal)r["TongXuat"]).ToString("N0");
                        lblSoPN.Text = "Số phiếu nhập: " + r["SoPhieuNhap"];
                        lblSoPX.Text = "Số phiếu xuất: " + r["SoPhieuXuat"];
                    }

                    // Bảng 2: Chi tiết theo ngày
                    if (ds.Tables.Count > 1)
                    {
                        dgvChiTiet.DataSource = ds.Tables[1];
                        dgvChiTiet.Columns["Ngay"].DefaultCellStyle.Format = "dd/MM/yyyy";
                        dgvChiTiet.AutoResizeColumns();
                    }
                }
            }
        }

        private void btnHuy_Click(object sender, EventArgs e)
        {

        }
    }
}
