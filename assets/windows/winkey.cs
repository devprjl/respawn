// Keeps the Start menu closed after Win+key shortcuts; a plain tap on Win still opens it.
// GlazeWM swallows the second key, so Windows sees only "Win down, Win up" and opens Start (glazewm issue 1215).
// When any key goes down while Win is held, this sends the unassigned key 0xE8 once, and Windows no longer counts a plain tap.
// It reads no text, stores nothing, and has no hook installed while VALORANT runs.
// Build: %WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe /target:winexe /optimize /out:winkey.exe winkey.cs
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

static class WinKey {
    const int WH_KEYBOARD_LL = 13, WM_KEYDOWN = 0x100, WM_SYSKEYDOWN = 0x104;
    const ushort MASK = 0xE8;

    [StructLayout(LayoutKind.Sequential)] struct Key { public uint vk, scan, flags, time; public UIntPtr extra; }
    [StructLayout(LayoutKind.Sequential)] struct KeyInput { public ushort vk, scan; public uint flags, time; public UIntPtr extra; }
    [StructLayout(LayoutKind.Explicit, Size = 40)] struct Input { [FieldOffset(0)] public uint type; [FieldOffset(8)] public KeyInput key; }
    delegate IntPtr Hook(int code, IntPtr msg, IntPtr data);

    [DllImport("user32.dll", SetLastError = true)] static extern IntPtr SetWindowsHookEx(int id, Hook fn, IntPtr module, uint thread);
    [DllImport("user32.dll")] static extern bool UnhookWindowsHookEx(IntPtr hook);
    [DllImport("user32.dll")] static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr msg, IntPtr data);
    [DllImport("user32.dll", SetLastError = true)] static extern uint SendInput(uint count, Input[] inputs, int size);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr GetModuleHandle(string name);

    static readonly Hook callback = OnKey;      // kept in a field so it isn't garbage collected
    static IntPtr hook;
    static bool held, sent;

    static IntPtr OnKey(int code, IntPtr msg, IntPtr data) {
        if (code >= 0) {
            uint vk = (uint)Marshal.ReadInt32(data);
            bool down = (int)msg == WM_KEYDOWN || (int)msg == WM_SYSKEYDOWN;
            if (vk == 0x5B || vk == 0x5C) { if (down && !held) sent = false; held = down; }
            else if (down && held && !sent && vk != MASK) {
                sent = true;
                var i = new Input[2];
                i[0].type = i[1].type = 1;
                i[0].key.vk = i[1].key.vk = MASK;
                i[1].key.flags = 2;             // key up
                SendInput(2, i, Marshal.SizeOf(typeof(Input)));
            }
        }
        return CallNextHookEx(hook, code, msg, data);
    }

    static void Refresh() {
        if (held) return;
        if (hook != IntPtr.Zero) { UnhookWindowsHookEx(hook); hook = IntPtr.Zero; }
        foreach (var name in new[] { "VALORANT", "VALORANT-Win64-Shipping" }) {
            var games = Process.GetProcessesByName(name);
            foreach (var g in games) g.Dispose();
            if (games.Length > 0) return;
        }
        // The newest hook is asked first, and it has to come before GlazeWM's, which swallows the keys.
        hook = SetWindowsHookEx(WH_KEYBOARD_LL, callback, GetModuleHandle(null), 0);
    }

    [STAThread] static void Main() {
        bool first;
        using (new Mutex(true, "respawn-winkey", out first)) {
            if (!first) return;
            var timer = new System.Windows.Forms.Timer { Interval = 5000 };
            timer.Tick += (s, e) => Refresh();
            timer.Start();
            Refresh();
            Application.Run();
        }
    }
}
