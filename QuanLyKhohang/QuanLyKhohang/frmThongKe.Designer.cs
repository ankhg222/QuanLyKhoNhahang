namespace QuanLyKhohang
{
    partial class frmThongKe
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.dtTuNgay = new System.Windows.Forms.DateTimePicker();
            this.dtDenNgay = new System.Windows.Forms.DateTimePicker();
            this.label1 = new System.Windows.Forms.Label();
            this.label2 = new System.Windows.Forms.Label();
            this.cboKho = new System.Windows.Forms.ComboBox();
            this.label3 = new System.Windows.Forms.Label();
            this.btnXem = new System.Windows.Forms.Button();
            this.tabControl1 = new System.Windows.Forms.TabControl();
            this.TongHop = new System.Windows.Forms.TabPage();
            this.lblSoPX = new System.Windows.Forms.Label();
            this.lblSoPN = new System.Windows.Forms.Label();
            this.lblTongXuat = new System.Windows.Forms.Label();
            this.lblTongNhap = new System.Windows.Forms.Label();
            this.dgvChiTiet = new System.Windows.Forms.DataGridView();
            this.TonKho = new System.Windows.Forms.TabPage();
            this.dgvTonKho = new System.Windows.Forms.DataGridView();
            this.Top = new System.Windows.Forms.TabPage();
            this.dgvTop = new System.Windows.Forms.DataGridView();
            this.tabControl1.SuspendLayout();
            this.TongHop.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvChiTiet)).BeginInit();
            this.TonKho.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvTonKho)).BeginInit();
            this.Top.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvTop)).BeginInit();
            this.SuspendLayout();
            // 
            // dtTuNgay
            // 
            this.dtTuNgay.Location = new System.Drawing.Point(185, 13);
            this.dtTuNgay.Margin = new System.Windows.Forms.Padding(4);
            this.dtTuNgay.Name = "dtTuNgay";
            this.dtTuNgay.Size = new System.Drawing.Size(249, 28);
            this.dtTuNgay.TabIndex = 0;
            // 
            // dtDenNgay
            // 
            this.dtDenNgay.Location = new System.Drawing.Point(554, 13);
            this.dtDenNgay.Margin = new System.Windows.Forms.Padding(4);
            this.dtDenNgay.Name = "dtDenNgay";
            this.dtDenNgay.Size = new System.Drawing.Size(249, 28);
            this.dtDenNgay.TabIndex = 2;
            // 
            // label1
            // 
            this.label1.AutoSize = true;
            this.label1.Font = new System.Drawing.Font("Times New Roman", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label1.Location = new System.Drawing.Point(102, 19);
            this.label1.Name = "label1";
            this.label1.Size = new System.Drawing.Size(38, 22);
            this.label1.TabIndex = 3;
            this.label1.Text = "Từ ";
            // 
            // label2
            // 
            this.label2.AutoSize = true;
            this.label2.Font = new System.Drawing.Font("Times New Roman", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label2.Location = new System.Drawing.Point(478, 18);
            this.label2.Name = "label2";
            this.label2.Size = new System.Drawing.Size(42, 22);
            this.label2.TabIndex = 4;
            this.label2.Text = "Đến";
            // 
            // cboKho
            // 
            this.cboKho.FormattingEnabled = true;
            this.cboKho.Items.AddRange(new object[] {
            "Tất cả"});
            this.cboKho.Location = new System.Drawing.Point(185, 56);
            this.cboKho.Name = "cboKho";
            this.cboKho.Size = new System.Drawing.Size(238, 28);
            this.cboKho.TabIndex = 5;
            // 
            // label3
            // 
            this.label3.AutoSize = true;
            this.label3.Font = new System.Drawing.Font("Times New Roman", 12F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.label3.Location = new System.Drawing.Point(102, 61);
            this.label3.Name = "label3";
            this.label3.Size = new System.Drawing.Size(43, 22);
            this.label3.TabIndex = 6;
            this.label3.Text = "Kho";
            // 
            // btnXem
            // 
            this.btnXem.BackColor = System.Drawing.Color.Lime;
            this.btnXem.Font = new System.Drawing.Font("Times New Roman", 10.8F, System.Drawing.FontStyle.Bold, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.btnXem.ForeColor = System.Drawing.Color.White;
            this.btnXem.Location = new System.Drawing.Point(606, 48);
            this.btnXem.Name = "btnXem";
            this.btnXem.Size = new System.Drawing.Size(129, 37);
            this.btnXem.TabIndex = 7;
            this.btnXem.Text = "Xem";
            this.btnXem.UseVisualStyleBackColor = false;
            this.btnXem.Click += new System.EventHandler(this.btnXem_Click_1);
            // 
            // tabControl1
            // 
            this.tabControl1.Controls.Add(this.TongHop);
            this.tabControl1.Controls.Add(this.TonKho);
            this.tabControl1.Controls.Add(this.Top);
            this.tabControl1.Location = new System.Drawing.Point(-7, 90);
            this.tabControl1.Name = "tabControl1";
            this.tabControl1.SelectedIndex = 0;
            this.tabControl1.Size = new System.Drawing.Size(970, 511);
            this.tabControl1.TabIndex = 9;
            this.tabControl1.SelectedIndexChanged += new System.EventHandler(this.tabControl1_SelectedIndexChanged);
            // 
            // TongHop
            // 
            this.TongHop.Controls.Add(this.lblSoPX);
            this.TongHop.Controls.Add(this.lblSoPN);
            this.TongHop.Controls.Add(this.lblTongXuat);
            this.TongHop.Controls.Add(this.lblTongNhap);
            this.TongHop.Controls.Add(this.dgvChiTiet);
            this.TongHop.Location = new System.Drawing.Point(4, 29);
            this.TongHop.Name = "TongHop";
            this.TongHop.Padding = new System.Windows.Forms.Padding(3);
            this.TongHop.Size = new System.Drawing.Size(962, 478);
            this.TongHop.TabIndex = 0;
            this.TongHop.Text = "Tổng Hợp";
            this.TongHop.UseVisualStyleBackColor = true;
            this.TongHop.Click += new System.EventHandler(this.TongHop_Click);
            // 
            // lblSoPX
            // 
            this.lblSoPX.AutoSize = true;
            this.lblSoPX.Location = new System.Drawing.Point(239, 21);
            this.lblSoPX.Name = "lblSoPX";
            this.lblSoPX.Size = new System.Drawing.Size(90, 20);
            this.lblSoPX.TabIndex = 4;
            this.lblSoPX.Text = "Phiếu Xuất";
            this.lblSoPX.Click += new System.EventHandler(this.label7_Click);
            // 
            // lblSoPN
            // 
            this.lblSoPN.AutoSize = true;
            this.lblSoPN.Location = new System.Drawing.Point(10, 21);
            this.lblSoPN.Name = "lblSoPN";
            this.lblSoPN.Size = new System.Drawing.Size(94, 20);
            this.lblSoPN.TabIndex = 3;
            this.lblSoPN.Text = "Phiếu Nhập";
            // 
            // lblTongXuat
            // 
            this.lblTongXuat.AutoSize = true;
            this.lblTongXuat.Location = new System.Drawing.Point(445, 21);
            this.lblTongXuat.Name = "lblTongXuat";
            this.lblTongXuat.Size = new System.Drawing.Size(44, 20);
            this.lblTongXuat.TabIndex = 2;
            this.lblTongXuat.Text = "Xuất";
            // 
            // lblTongNhap
            // 
            this.lblTongNhap.AutoSize = true;
            this.lblTongNhap.Location = new System.Drawing.Point(690, 21);
            this.lblTongNhap.Name = "lblTongNhap";
            this.lblTongNhap.Size = new System.Drawing.Size(48, 20);
            this.lblTongNhap.TabIndex = 1;
            this.lblTongNhap.Text = "Nhập";
            // 
            // dgvChiTiet
            // 
            this.dgvChiTiet.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
            this.dgvChiTiet.BackgroundColor = System.Drawing.Color.White;
            this.dgvChiTiet.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvChiTiet.Dock = System.Windows.Forms.DockStyle.Bottom;
            this.dgvChiTiet.Location = new System.Drawing.Point(3, 40);
            this.dgvChiTiet.Name = "dgvChiTiet";
            this.dgvChiTiet.RowHeadersWidth = 51;
            this.dgvChiTiet.RowTemplate.Height = 24;
            this.dgvChiTiet.Size = new System.Drawing.Size(956, 435);
            this.dgvChiTiet.TabIndex = 0;
            // 
            // TonKho
            // 
            this.TonKho.Controls.Add(this.dgvTonKho);
            this.TonKho.Location = new System.Drawing.Point(4, 29);
            this.TonKho.Name = "TonKho";
            this.TonKho.Padding = new System.Windows.Forms.Padding(3);
            this.TonKho.Size = new System.Drawing.Size(962, 478);
            this.TonKho.TabIndex = 1;
            this.TonKho.Text = "Tồn Kho";
            this.TonKho.UseVisualStyleBackColor = true;
            this.TonKho.Click += new System.EventHandler(this.TonKho_Click);
            // 
            // dgvTonKho
            // 
            this.dgvTonKho.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
            this.dgvTonKho.BackgroundColor = System.Drawing.Color.White;
            this.dgvTonKho.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvTonKho.Dock = System.Windows.Forms.DockStyle.Fill;
            this.dgvTonKho.Location = new System.Drawing.Point(3, 3);
            this.dgvTonKho.Name = "dgvTonKho";
            this.dgvTonKho.RowHeadersWidth = 51;
            this.dgvTonKho.RowTemplate.Height = 24;
            this.dgvTonKho.Size = new System.Drawing.Size(956, 472);
            this.dgvTonKho.TabIndex = 0;
            // 
            // Top
            // 
            this.Top.Controls.Add(this.dgvTop);
            this.Top.Location = new System.Drawing.Point(4, 29);
            this.Top.Name = "Top";
            this.Top.Padding = new System.Windows.Forms.Padding(3);
            this.Top.Size = new System.Drawing.Size(962, 478);
            this.Top.TabIndex = 2;
            this.Top.Text = "Top";
            this.Top.UseVisualStyleBackColor = true;
            this.Top.Click += new System.EventHandler(this.Top_Click);
            // 
            // dgvTop
            // 
            this.dgvTop.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
            this.dgvTop.BackgroundColor = System.Drawing.Color.White;
            this.dgvTop.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvTop.Dock = System.Windows.Forms.DockStyle.Fill;
            this.dgvTop.Location = new System.Drawing.Point(3, 3);
            this.dgvTop.Name = "dgvTop";
            this.dgvTop.RowHeadersWidth = 51;
            this.dgvTop.RowTemplate.Height = 24;
            this.dgvTop.Size = new System.Drawing.Size(956, 472);
            this.dgvTop.TabIndex = 1;
            // 
            // frmThongKe
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(10F, 20F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.BackColor = System.Drawing.Color.White;
            this.ClientSize = new System.Drawing.Size(956, 594);
            this.Controls.Add(this.tabControl1);
            this.Controls.Add(this.btnXem);
            this.Controls.Add(this.label3);
            this.Controls.Add(this.cboKho);
            this.Controls.Add(this.label2);
            this.Controls.Add(this.label1);
            this.Controls.Add(this.dtDenNgay);
            this.Controls.Add(this.dtTuNgay);
            this.Font = new System.Drawing.Font("Times New Roman", 10.8F, System.Drawing.FontStyle.Regular, System.Drawing.GraphicsUnit.Point, ((byte)(0)));
            this.FormBorderStyle = System.Windows.Forms.FormBorderStyle.None;
            this.Margin = new System.Windows.Forms.Padding(4);
            this.Name = "frmThongKe";
            this.Text = "frmThongKe";
            this.Load += new System.EventHandler(this.frmThongKe_Load);
            this.tabControl1.ResumeLayout(false);
            this.TongHop.ResumeLayout(false);
            this.TongHop.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)(this.dgvChiTiet)).EndInit();
            this.TonKho.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.dgvTonKho)).EndInit();
            this.Top.ResumeLayout(false);
            ((System.ComponentModel.ISupportInitialize)(this.dgvTop)).EndInit();
            this.ResumeLayout(false);
            this.PerformLayout();

        }

        #endregion

        private System.Windows.Forms.DateTimePicker dtTuNgay;
        private System.Windows.Forms.DateTimePicker dtDenNgay;
        private System.Windows.Forms.Label label1;
        private System.Windows.Forms.Label label2;
        private System.Windows.Forms.ComboBox cboKho;
        private System.Windows.Forms.Label label3;
        private System.Windows.Forms.Button btnXem;
        private System.Windows.Forms.TabControl tabControl1;
        private System.Windows.Forms.TabPage TongHop;
        private System.Windows.Forms.Label lblSoPX;
        private System.Windows.Forms.Label lblSoPN;
        private System.Windows.Forms.Label lblTongXuat;
        private System.Windows.Forms.Label lblTongNhap;
        private System.Windows.Forms.DataGridView dgvChiTiet;
        private System.Windows.Forms.TabPage TonKho;
        private System.Windows.Forms.DataGridView dgvTonKho;
        private System.Windows.Forms.TabPage Top;
        private System.Windows.Forms.DataGridView dgvTop;
    }
}