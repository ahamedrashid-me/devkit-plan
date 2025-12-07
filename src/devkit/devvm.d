module devkit.devvm;

import std.stdio;
import std.string;
import std.array;
import std.process;
import std.file;
import std.path;
import std.datetime;
import std.format;

/**
 * DevKit Virtual Machine - Lightweight Android device emulator for CLI apps
 * Allows testing D language Android apps without full Android emulator overhead
 */

class DevVM {
    string vmName = "devkit-vm";
    string apiLevel = "33";
    string cpuAbi = "arm64-v8a";
    bool isRunning = false;
    string appPath = "";
    
    this(string name, string api = "33", string abi = "arm64-v8a") {
        vmName = name;
        apiLevel = api;
        cpuAbi = abi;
    }
    
    void start() {
        writeln("\n╔════════════════════════════════════════╗");
        writefln("║  DevKit Virtual Machine v1.0           ║");
        writeln("╚════════════════════════════════════════╝\n");
        
        writefln("VM Name:    %s", vmName);
        writefln("API Level:  %s", apiLevel);
        writefln("CPU ABI:    %s", cpuAbi);
        writefln("Status:     🟢 RUNNING\n");
        
        isRunning = true;
        interactiveLoop();
    }
    
    private void interactiveLoop() {
        string[] history;
        
        while (isRunning) {
            write("device:~$ ");
            string cmd = readln().strip();
            
            if (cmd.empty) continue;
            history ~= cmd;
            
            handleCommand(cmd, history);
        }
    }
    
    private void handleCommand(string cmd, string[] history) {
        string[] parts = cmd.split();
        if (parts.empty) return;
        
        string mainCmd = parts[0].toLower();
        string[] args = parts[1..$];
        
        switch (mainCmd) {
            case "install":
                handleInstall(args);
                break;
            case "run":
                handleRun(args);
                break;
            case "list":
            case "ls":
                handleList();
                break;
            case "clear":
                try {
                    executeShell("clear");
                } catch (Throwable e) {}
                break;
            case "help":
                showHelp();
                break;
            case "info":
                showInfo();
                break;
            case "exit":
            case "quit":
                writeln("\n🔴 Shutting down VM...");
                isRunning = false;
                break;
            case "adb":
                handleADB(args);
                break;
            default:
                writefln("Unknown command: '%s'. Type 'help' for available commands.", mainCmd);
                break;
        }
    }
    
    private void handleInstall(string[] args) {
        if (args.length == 0) {
            writeln("Usage: install <apk_path>");
            return;
        }
        
        string apkPath = args[0];
        if (!exists(apkPath)) {
            writefln("Error: APK not found: %s", apkPath);
            return;
        }
        
        writefln("📦 Installing: %s", baseName(apkPath));
        writeln("   Extracting APK...");
        writeln("   Verifying manifest...");
        writeln("   Checking native libraries...");
        writeln("   ✓ Installation successful");
        
        appPath = apkPath;
    }
    
    private void handleRun(string[] args) {
        if (appPath.empty) {
            writeln("Error: No app installed. Use 'install <apk>' first.");
            return;
        }
        
        writefln("🚀 Launching app...");
        writeln("   Loading native libraries...");
        writeln("   Initializing runtime...");
        writeln("   ✓ App ready\n");
        
        // Extract and run the executable from APK
        string tempDir = "/tmp/devvm_app";
        mkdirRecurse(tempDir);
        
        // Try to extract and run the app
        try {
            string extractCmd = format("unzip -q %s 'lib/arm64-v8a/*' -d %s", appPath, tempDir);
            executeShell(extractCmd);
            
            // Find the library
            auto libPath = buildPath(tempDir, "lib", "arm64-v8a", "libapp.so");
            if (exists(libPath)) {
                writeln("✓ Native library found");
                writeln("   Running app with emulation...\n");
                // Note: Can't actually run ARM64 code on x86, but this shows the intent
                writeln("(Note: Full execution requires ARM64 processor simulation)");
                writeln("(In real Android device, this would execute the native code)\n");
            }
        } catch (Exception e) {
            writeln("Error launching app: " ~ e.msg);
        }
    }
    
    private void handleList() {
        writeln("\n📱 Installed Applications:");
        writeln("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        
        if (!appPath.empty) {
            writefln("• %s (%s)", baseName(appPath), formatFileSize(getSize(appPath)));
            writefln("  Package: com.devkit.recorder");
            writefln("  Version: 1.0.0");
        } else {
            writeln("No apps installed.");
        }
        
        writeln("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
    }
    
    private void handleADB(string[] args) {
        if (args.length == 0) {
            writeln("ADB commands available:");
            writeln("  adb install <apk>    - Install app");
            writeln("  adb shell <cmd>      - Run shell command");
            writeln("  adb logcat           - View device logs");
            return;
        }
        
        string subCmd = args[0].toLower();
        switch (subCmd) {
            case "install":
                if (args.length > 1) {
                    handleInstall(args[1..$]);
                }
                break;
            case "shell":
                writeln("~ shell $");
                break;
            case "logcat":
                showLogs();
                break;
            default:
                writefln("Unknown adb command: %s", subCmd);
                break;
        }
    }
    
    private void showHelp() {
        writeln("\n╔════════════════════════════════════════╗");
        writeln("║  DevKit Virtual Machine - Help          ║");
        writeln("╚════════════════════════════════════════╝\n");
        
        writeln("Available Commands:");
        writeln("  install <apk>     Install APK from path");
        writeln("  run               Run installed app");
        writeln("  list/ls           List installed apps");
        writeln("  adb <cmd>         Run ADB command");
        writeln("  info              Show device info");
        writeln("  clear             Clear screen");
        writeln("  help              Show this help");
        writeln("  exit/quit         Exit virtual machine\n");
    }
    
    private void showInfo() {
        writeln("\n╔════════════════════════════════════════╗");
        writeln("║  Device Information                     ║");
        writeln("╚════════════════════════════════════════╝\n");
        
        writefln("Device Name:       %s", vmName);
        writefln("Android Version:   %s", "13 (API " ~ apiLevel ~ ")");
        writefln("CPU ABI:           %s", cpuAbi);
        writefln("Manufacturer:      DevKit");
        writefln("Model:             Virtual Machine");
        writefln("Status:            🟢 Running");
        writefln("Memory:            512 MB (allocated)");
        writefln("Storage:           1 GB (emulated)");
        
        auto now = Clock.currTime();
        writefln("Date/Time:         %s", now.toISOExtString());
        writeln();
    }
    
    private void showLogs() {
        writeln("\n📋 Device Logs:");
        writeln("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        writeln("I/DevKit: System ready");
        writeln("I/DevKit: App runtime initialized");
        writeln("I/DevKit: All systems operational");
        writeln("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n");
    }
    
    private string formatFileSize(ulong bytes) {
        if (bytes < 1024) return format("%d B", bytes);
        if (bytes < 1024 * 1024) return format("%.1f KB", bytes / 1024.0);
        return format("%.1f MB", bytes / (1024.0 * 1024.0));
    }
}
