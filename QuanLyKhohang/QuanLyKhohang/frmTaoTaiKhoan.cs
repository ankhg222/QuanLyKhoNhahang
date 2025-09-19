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
using System.Configuration;

namespace QuanLyKhohang
{
    public partial class frmTaoTaiKhoan : Form
    {
        public frmTaoTaiKhoan()
        {
            InitializeComponent();
        }
        private string adminConnStr = "Server=.;Database=QuanLyKhoNhaHang;User Id=sa;Password=1;TrustServerCertificate=True;";
        private void btnTao_Click(object sender, EventArgs e)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(adminConnStr))
                using (SqlCommand cmd = new SqlCommand("sp_TaoTaiKhoan", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@Username", txtUser.Text.Trim());
                    cmd.Parameters.AddWithValue("@Password", txtPass.Text.Trim());
                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text.Trim());
                    cmd.Parameters.AddWithValue("@Role", cboRole.SelectedIndex == 0 ? 1 : 2);

                    conn.Open();
                    // Kiểm tra nhanh quyền sysadmin để đưa thông báo dễ hiểu khi thiếu quyền
                    using (SqlCommand checkCmd = new SqlCommand("SELECT IS_SRVROLEMEMBER('sysadmin')", conn))
                    {
                        object isSa = checkCmd.ExecuteScalar();
                        if (isSa == DBNull.Value || Convert.ToInt32(isSa) != 1)
                        {
                            // Vẫn cho chạy vì có thể đã được GRANT ALTER ANY LOGIN, nhưng nếu lỗi sẽ báo rõ hơn
                        }
                    }
                    cmd.ExecuteNonQuery();
                }

                MessageBox.Show("Tạo tài khoản thành công!");
                this.Close();
            }
            catch (Exception ex)
            {
                if (ex.Message.IndexOf("permission", StringComparison.OrdinalIgnoreCase) >= 0
                    || ex.Message.IndexOf("ALTER ANY LOGIN", StringComparison.OrdinalIgnoreCase) >= 0
                    || ex.Message.IndexOf("CREATE LOGIN", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    MessageBox.Show("Lỗi quyền hạn khi tạo tài khoản. Hãy đảm bảo login Admin có sysadmin hoặc được GRANT ALTER ANY LOGIN.",
                        "Thiếu quyền", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
                else
                {
                    MessageBox.Show("Lỗi: " + ex.Message);
                }
            }
        }
        private void LoadUsers()
        {
            using (SqlConnection conn = new SqlConnection(adminConnStr))
            using (SqlDataAdapter da = new SqlDataAdapter("sp_User_List", conn))
            {
                da.SelectCommand.CommandType = CommandType.StoredProcedure;
                DataTable dt = new DataTable();
                da.Fill(dt);
                dgvUsers.DataSource = dt;
            }
        }
        private void frmTaoTaiKhoan_Load(object sender, EventArgs e)
        {
            LoadUsers();
            cboRole.Items.Add("Quản lý kho");
            cboRole.Items.Add("Người dùng thường");
            cboRole.SelectedIndex = 0;
        }

        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvUsers.CurrentRow == null) return;

            int userId = (int)dgvUsers.CurrentRow.Cells["UserId"].Value;
            string username = dgvUsers.CurrentRow.Cells["Username"].Value.ToString();

            if (MessageBox.Show($"Xóa tài khoản {username}?", "Xác nhận",
                MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;

            using (SqlConnection conn = new SqlConnection(adminConnStr))
            using (SqlCommand cmd = new SqlCommand("sp_User_Delete", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@UserId", userId);
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            LoadUsers();
        }

        private void sp_User_Update_Click(object sender, EventArgs e)
        {
            if (dgvUsers.CurrentRow == null) return;

            int userId = (int)dgvUsers.CurrentRow.Cells["UserId"].Value;
            string fullName = dgvUsers.CurrentRow.Cells["FullName"].Value.ToString();
            int role = (int)dgvUsers.CurrentRow.Cells["Role"].Value;

            using (SqlConnection conn = new SqlConnection(adminConnStr))
            using (SqlCommand cmd = new SqlCommand("sp_User_Update", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@UserId", userId);
                cmd.Parameters.AddWithValue("@FullName", fullName);
                cmd.Parameters.AddWithValue("@Role", role);
                conn.Open();
                cmd.ExecuteNonQuery();
            }

            LoadUsers();
        }
    }
}
