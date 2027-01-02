// Light <-> dark for Windows and every program that follows it, including Neovim in WSL.
// Build: %WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe /target:winexe /optimize /out:theme.exe theme.cs
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Win32;

static class Theme {
    delegate bool EnumProc(IntPtr window, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc fn, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr SendMessageTimeout(IntPtr window, uint msg, UIntPtr w, string l, uint flags, uint ms, out UIntPtr result);

    static void Main() {
        const string key = @"HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize";
        int light = (int)Registry.GetValue(key, "AppsUseLightTheme", 1) == 1 ? 0 : 1;
        Registry.SetValue(key, "AppsUseLightTheme", light, RegistryValueKind.DWord);
        Registry.SetValue(key, "SystemUsesLightTheme", light, RegistryValueKind.DWord);

        // Tell all windows at the same time: one after another, a slow program delays all the others.
        var windows = new List<IntPtr>();
        EnumWindows((w, l) => { windows.Add(w); return true; }, IntPtr.Zero);
        ThreadPool.SetMinThreads(64, 64);
        Parallel.ForEach(windows, new ParallelOptions { MaxDegreeOfParallelism = 64 }, w => {
            UIntPtr r;
            SendMessageTimeout(w, 0x1A, UIntPtr.Zero, "ImmersiveColorSet", 2, 300, out r);
        });

        // Windows Terminal doesn't report the change, so ask running Neovims to look again (system_theme.lua).
        // Only if Linux is already running: this must not start it. Twice, in case the terminal repaints late.
        if (Process.GetProcessesByName("vmmemWSL").Length > 0)
            Process.Start(new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "wsl.exe"),
                "--exec sh -c \"pkill -USR1 -x nvim; sleep 0.7; pkill -USR1 -x nvim\"") { CreateNoWindow = true, UseShellExecute = false });
    }
}
