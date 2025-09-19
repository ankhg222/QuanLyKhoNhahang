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
using static System.Windows.Forms.VisualStyles.VisualStyleElement.StartPanel;

namespace QuanLyKhohang
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void label1_Click(object sender, EventArgs e)
        {

        }

        private void Form1_Load(object sender, EventArgs e)
        {

        }

        private void btnLogin_Click(object sender, EventArgs e)
        {
            string username = txtUser.Text.Trim();
            string password = txtPass.Text.Trim();

            // Chuỗi kết nối bằng login SQL Server
            string connStr = $"Server=.;Database=QuanLyKhoNhaHang;User Id={username};Password={password};TrustServerCertificate=True;";

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    conn.Open();

                    // Kiểm tra user trong bảng dbo.Users
                    using (SqlCommand cmd = new SqlCommand(
                        "SELECT UserId, FullName, Role, IsActive FROM dbo.Users WHERE Username=@u AND Password=@p", conn))
                    {
                        cmd.Parameters.AddWithValue("@u", username);
                        cmd.Parameters.AddWithValue("@p", password);

                        using (SqlDataReader rd = cmd.ExecuteReader())
                        {
                            if (rd.Read())
                            {
                                if (!(bool)rd["IsActive"])
                                {
                                    MessageBox.Show("Tài khoản đã bị khóa!", "Thông báo",
                                        MessageBoxButtons.OK, MessageBoxIcon.Warning);
                                    return;
                                }

                                // Lưu thông tin vào CurrentUser
                                CurrentUser.UserId = (int)rd["UserId"];
                                CurrentUser.Username = username;
                                CurrentUser.FullName = rd["FullName"].ToString();
                                CurrentUser.Role = (int)rd["Role"];
                                CurrentUser.ConnStr = connStr;
                            }
                            else
                            {
                                MessageBox.Show("Sai tài khoản hoặc mật khẩu!", "Đăng nhập thất bại",
                                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                                return;
                            }
                        }
                    }
                }

                // Nếu login thành công
                MessageBox.Show("Đăng nhập thành công!", "Thông báo",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);

                this.Hide();
                frmMain f = new frmMain();
                f.ShowDialog();
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Đăng nhập thất bại: " + ex.Message,
                    "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void btnThoat_Click(object sender, EventArgs e)
        {
            this.Close();
        }
     
        private void button1_Click(object sender, EventArgs e)
        {
            frmTaoTaiKhoan f = new frmTaoTaiKhoan();
            f.ShowDialog(); // mở modal, khi đóng sẽ quay lại log
        }
    }
}
