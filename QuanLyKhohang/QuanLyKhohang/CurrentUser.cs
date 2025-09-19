using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace QuanLyKhohang
{
    public static class CurrentUser
    {
        public static string Username { get; set; }
        public static string FullName { get; set; }  // nếu cần
        public static int UserId { get; set; }       // nếu cần
        public static int Role { get; set; }         // nếu cần

        // Chuỗi kết nối theo user đăng nhập
        public static string ConnStr { get; set; }
    }
}
