using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace QuanLyKhohang
{
    public partial class frmMain : Form
    {
        public frmMain()
        {
            InitializeComponent();
        }

        private void frmMain_Load(object sender, EventArgs e)
        {

        }
        private void OpenChildForm(Form childForm)
        {
            panel1.Controls.Clear();
            childForm.TopLevel = false;
            childForm.FormBorderStyle = FormBorderStyle.None;
            childForm.Dock = DockStyle.Fill;
            panel1.Controls.Add(childForm);
            childForm.BringToFront();
            childForm.Show();
        }

        private void btnNhanVien_Click_1(object sender, EventArgs e)
        {
            OpenChildForm(new frmNhanVien());

        }

        private void btnAccount_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmPhieuXuat());
        }

        private void panel1_Paint(object sender, PaintEventArgs e)
        {

        }

        private void btnOrder_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmKho());
        }

        private void btnFood_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmNhomHang());
        }

        private void btnCategory_Click(object sender, EventArgs e)
        {

            OpenChildForm(new frmNhaCungCap());
        }

        private void btnTable_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmHangHoa());
        }

        private void pnlHeader_Paint(object sender, PaintEventArgs e)
        {

        }

        private void btnRevenus_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmPhieuNhap());
        }

        private void btnThongKe_Click(object sender, EventArgs e)
        {
            OpenChildForm(new frmThongKe());
        }

        private void pictureBox1_Click(object sender, EventArgs e)
        {

        }

        private void pnlGiaoDienChin_Paint(object sender, PaintEventArgs e)
        {

        }

        private void flowLayoutPanel1_Paint(object sender, PaintEventArgs e)
        {

        }

        private void pnlSide_Paint(object sender, PaintEventArgs e)
        {

        }

        private void panel3_Paint(object sender, PaintEventArgs e)
        {

        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void button1_Click(object sender, EventArgs e)
        {
            
        }

        private void button1_Click_1(object sender, EventArgs e)
        {
            if (CurrentUser.Role != 1) // chỉ quản lý kho
            {
                MessageBox.Show("Bạn không có quyền tạo tài khoản!", "Thông báo",
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            OpenChildForm(new frmTaoTaiKhoan());
        }
    }
}
