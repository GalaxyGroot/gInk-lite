using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows.Forms;

namespace gInk
{
	public class Hotkey
	{
		public int Key;
		public bool Control;
		public bool Alt;
		public bool Shift;
		public bool Win;

		public static bool IsValidKey(Keys key)
		{
			if (key >= Keys.A && key <= Keys.Z)
				return true;
			if (key >= Keys.D0 && key <= Keys.D9)
				return true;
			if (key >= Keys.NumPad0 && key <= Keys.NumPad9)
				return true;
			return false;
		}

		public static string KeyName(int key)
		{
			if (key >= (int)Keys.NumPad0 && key <= (int)Keys.NumPad9)
				return "NumPad" + (key - (int)Keys.NumPad0).ToString();
			return ((char)key).ToString();
		}

		public override string ToString()
		{
			if (Key > 0)
			{
				string str = "";
				if (Control) str += "Ctrl + ";
				if (Alt) str += "Alt + ";
				if (Shift) str += "Shift + ";
				if (Win) str += "Win + ";
				str += KeyName(Key);
				return str;
			}
			else
			{
				return "None";
			}
		}

		public bool Parse(string para)
		{
			if (para == null)
				return false;
			para = para.Trim();
			if (para.Equals("None", StringComparison.OrdinalIgnoreCase))
			{
				Key = 0;
				Control = false;
				Alt = false;
				Shift = false;
				Win = false;
				return true;
			}
			if (para.Length < 1)
				return false;

			string[] parts = para.Split('+');
			string keytoken = parts[parts.Length - 1].Trim();
			Keys key;
			if (keytoken.Length == 1)
				key = (Keys)char.ToUpperInvariant(keytoken[0]);
			else
			{
				try { key = (Keys)Enum.Parse(typeof(Keys), keytoken, true); }
				catch (ArgumentException) { return false; }
			}
			if (!IsValidKey(key))
				return false;

			bool control = false, alt = false, shift = false, win = false;
			for (int i = 0; i < parts.Length - 1; i++)
			{
				string m = parts[i].Trim();
				if (m.Equals("Ctrl", StringComparison.OrdinalIgnoreCase) || m.Equals("Control", StringComparison.OrdinalIgnoreCase)) control = true;
				else if (m.Equals("Alt", StringComparison.OrdinalIgnoreCase)) alt = true;
				else if (m.Equals("Shift", StringComparison.OrdinalIgnoreCase)) shift = true;
				else if (m.Equals("Win", StringComparison.OrdinalIgnoreCase)) win = true;
			}
			Control = control;
			Alt = alt;
			Shift = shift;
			Win = win;
			Key = (int)key;
			return true;
		}

		public bool ModifierMatch(bool control, bool alt, bool shift, bool win)
		{
			return Control == control && Alt == alt && Shift == shift && Win == win;
		}

		public bool ConflictWith(Hotkey hotkey)
		{
			if (Key == 0 || hotkey.Key == 0)
				return false;
			else if (Control == hotkey.Control && Alt == hotkey.Alt && Shift == hotkey.Shift && Win == hotkey.Win && Key == hotkey.Key)
			{
				return true;
			}
			else
			{
				return false;
			}
		}
	}
}
