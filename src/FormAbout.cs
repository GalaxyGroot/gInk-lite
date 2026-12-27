using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;

namespace gInk
{
	public partial class FormAbout : Form
	{
		public FormAbout()
		{
			InitializeComponent();
		}

		private void FormAbout_Load(object sender, EventArgs e)
		{
			this.Icon = gInk.Properties.Resources.icon_red;
			string version = Application.ProductVersion;
			while (version.EndsWith(".0") && version.Split('.').Length > 2)
				version = version.Substring(0, version.Length - 2);
			string about = "gInk-lite v" + version + "\r\n";
			about += "Updated and improved by galaxygroot\r\n";
			about += "(c) 2026 galaxygroot\r\n";
			about += "https://github.com/GalaxyGroot/gInk-lite\r\n";
			about += "\r\n";
			about += "Based on gInk by Weizhi Nai\r\n";
			about += "(c) 2016-2020 Weizhi Nai\r\n";
			about += "https://github.com/geovens/gInk\r\n";
			about += "\r\n";
			about += "Licensed under MIT\r\n";
			about += "\r\n";
			about += "Credits:\r\n";
			about += "Some button icons are designed by Freepik.com.\r\n";
			textBox1.Text = about;
			textBox1.Select(textBox1.Text.Length, 0);
		}
	}
}
