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
            using (SqlConnection conn = Db.GetConnection())
            using (SqlCommand cmd = new SqlCommand("sp_LoginSimple", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@Username", txtUser.Text.Trim());
                cmd.Parameters.AddWithValue("@Password", txtPass.Text.Trim());

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                if (dt.Rows.Count == 0)
                {
                    MessageBox.Show("Sai tài khoản hoặc mật khẩu", "Đăng nhập thất bại",
                        MessageBoxButtons.OK, MessageBoxIcon.Error);
                    return;
                }

                // Lấy thông tin người dùng
                int userId = Convert.ToInt32(dt.Rows[0]["UserId"]);
                string username = dt.Rows[0]["Username"].ToString();
                string fullname = dt.Rows[0]["FullName"].ToString();
                int role = Convert.ToInt32(dt.Rows[0]["Role"]);

                // Lưu vào CurrentUser (static class)
                CurrentUser.UserId = userId;
                CurrentUser.Username = username;
                CurrentUser.FullName = fullname;
                CurrentUser.Role = role;

                MessageBox.Show("Xin chào " + fullname, "Đăng nhập thành công",
                    MessageBoxButtons.OK, MessageBoxIcon.Information);

                // Phân quyền
                if (role == 1) // Admin
                {
                    this.Hide();
                    frmMain f = new frmMain();
                    f.ShowDialog();
                    this.Close();
                }
                else if (role == 2) // User thường
                {
                    MessageBox.Show("Bạn không có quyền truy cập trang quản lý kho!",
                        "Thông báo", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                }
                else
                {
                    MessageBox.Show("Quyền chưa được cấu hình.", "Thông báo",
                        MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            }
        }

        private void btnThoat_Click(object sender, EventArgs e)
        {
            Application.Exit();
        }
    }
}
