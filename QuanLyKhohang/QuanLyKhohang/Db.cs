using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace QuanLyKhohang
{
    public static class Db
    {
        // Chuỗi kết nối tới SQL Server
        private static readonly string connStr =@"Data Source=.;Initial Catalog=QuanLyKhoNhaHang;Integrated Security=True;TrustServerCertificate=True";

        // Hàm trả về 1 SqlConnection mới
        public static SqlConnection GetConnection()
        {
            return new SqlConnection(connStr);
        }
    }
}
