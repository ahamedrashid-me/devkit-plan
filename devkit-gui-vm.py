#!/usr/bin/env python3
"""
DevKit GUI Virtual Machine - Clean Design + Full Features
Android device simulator with hardware management, app management, and device access
"""

import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext, ttk
import os
from datetime import datetime
import psutil

class MobileDevice:
    """Android device simulator with hardware management"""
    def __init__(self):
        self.installed_apps = {}
        self.current_app = None
        self.app_running = False
        self.screen_on = True
        self.battery = 85
        self.volume = 70
        self.ram_total = 6144  # 6GB
        self.ram_used = 2048   # 2GB
        self.storage_total = 128000  # 128GB
        self.storage_used = 42000    # 42GB
        self.output_lines = []
        self.device_perms = {
            'Camera': True,
            'Microphone': True,
            'Location': False,
            'Contacts': True,
            'Storage': True,
            'Phone': False
        }
        
    def install_apk(self, apk_path):
        """Install APK"""
        if not os.path.exists(apk_path):
            return False, "File not found"
        
        try:
            app_name = os.path.basename(apk_path)
            file_size = os.path.getsize(apk_path)
            
            self.installed_apps[app_name] = {
                'path': apk_path,
                'size': file_size,
                'installed': datetime.now().strftime("%Y-%m-%d %H:%M")
            }
            self.current_app = app_name
            
            # Simulate storage usage
            self.storage_used += file_size // 1024
            
            self.output_lines = [f"✓ {app_name} installed successfully"]
            return True, "Installation successful"
        except Exception as e:
            return False, str(e)
    
    def uninstall_apk(self, app_name):
        """Uninstall APK"""
        if app_name not in self.installed_apps:
            return False
        
        file_size = self.installed_apps[app_name]['size']
        del self.installed_apps[app_name]
        self.storage_used -= file_size // 1024
        
        if self.current_app == app_name:
            self.current_app = None
            self.app_running = False
        
        return True
    
    def list_apps(self):
        """Get list of installed apps"""
        if not self.installed_apps:
            return []
        
        apps = []
        for name, info in self.installed_apps.items():
            size_kb = info['size'] / 1024
            apps.append({
                'name': name,
                'size': f"{size_kb:.0f} KB",
                'installed': info['installed']
            })
        return apps
    
    def app_output_append(self, line):
        """Add line to app output"""
        self.output_lines.append(line)
        if len(self.output_lines) > 100:
            self.output_lines = self.output_lines[-100:]
    
    def launch_app(self, app_name):
        """Launch app"""
        if app_name not in self.installed_apps:
            return False, "App not found"
        
        self.current_app = app_name
        self.app_running = True
        self.screen_on = True
        self.output_lines = [f"$ {app_name}"]
        self.app_output_append("Ready for commands...")
        return True, "App launched"
    
    def send_command(self, command):
        """Send command to app"""
        if not self.app_running:
            return False
        
        self.app_output_append(f"> {command}")
        
        cmd_lower = command.lower().strip()
        if cmd_lower == "help":
            self.app_output_append("Commands: help, status, exit")
        elif cmd_lower == "status":
            self.app_output_append(f"Status: Running | Battery: {self.battery}%")
        elif cmd_lower == "exit":
            self.app_running = False
            self.app_output_append("App closed")
        else:
            self.app_output_append(f"$ {command}")
        
        return True
    
    def power_toggle(self):
        """Toggle power"""
        self.screen_on = not self.screen_on
        if not self.screen_on:
            self.app_running = False
        return self.screen_on
    
    def adjust_volume(self, delta):
        """Change volume"""
        self.volume = max(0, min(100, self.volume + delta))
        return self.volume
    
    def get_ram_percent(self):
        """Get RAM usage percentage"""
        return (self.ram_used / self.ram_total) * 100
    
    def get_storage_percent(self):
        """Get storage usage percentage"""
        return (self.storage_used / self.storage_total) * 100


class DeviceGUI:
    """Professional device simulator GUI"""
    def __init__(self, root):
        self.root = root
        self.device = MobileDevice()
        
        self.root.title("DevKit Virtual Machine")
        self.root.geometry("1000x800")
        self.root.minsize(700, 600)
        self.root.configure(bg="#1a1a1a")
        
        # Colors
        self.bg_dark = "#1a1a1a"
        self.bg_darker = "#0d0d0d"
        self.accent_blue = "#0088ff"
        self.text_light = "#e0e0e0"
        self.text_green = "#00ff00"
        self.text_dim = "#888888"
        
        self.create_ui()
        self.update_display()
        
    def create_ui(self):
        """Create UI"""
        main = tk.Frame(self.root, bg=self.bg_dark)
        main.pack(fill=tk.BOTH, expand=True, padx=0, pady=0)
        
        # HEADER
        header = tk.Frame(main, bg=self.accent_blue, height=50)
        header.pack(fill=tk.X, padx=0, pady=0)
        header.pack_propagate(False)
        
        title = tk.Label(header, text="◯ DevKit Virtual Machine", 
                        font=("Arial", 18, "bold"), 
                        bg=self.accent_blue, fg="white")
        title.pack(side=tk.LEFT, padx=20, pady=10)
        
        # TOOLBAR
        toolbar = tk.Frame(main, bg=self.bg_darker, height=45)
        toolbar.pack(fill=tk.X, padx=10, pady=5)
        toolbar.pack_propagate(False)
        
        btn_style = {
            'bg': self.bg_darker, 'fg': self.accent_blue,
            'activebackground': self.accent_blue, 'activeforeground': self.bg_dark,
            'font': ('Arial', 10, 'bold'),
            'relief': tk.FLAT, 'padx': 12, 'pady': 6,
            'cursor': 'hand2', 'bd': 1, 'highlightthickness': 1,
            'highlightbackground': self.accent_blue
        }
        
        tk.Button(toolbar, text="📦 INSTALL", command=self.install_apk, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="▶ RUN", command=self.run_app, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="📋 APPS", command=self.show_app_manager, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="⚫ POWER", command=self.toggle_power, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="🔊 +", command=lambda: self.change_volume(10), **btn_style).pack(side=tk.LEFT, padx=2)
        tk.Button(toolbar, text="🔊 -", command=lambda: self.change_volume(-10), **btn_style).pack(side=tk.LEFT, padx=2)
        
        # CONTENT (3 sections: left, center, right)
        content = tk.Frame(main, bg=self.bg_dark)
        content.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # LEFT PANEL - Hardware Manager
        left = tk.Frame(content, bg=self.bg_darker, relief=tk.SUNKEN, bd=1)
        left.pack(side=tk.LEFT, fill=tk.BOTH, padx=(0, 5), pady=0)
        left.pack_propagate(False)
        left.config(width=180)
        
        hw_title = tk.Label(left, text="HARDWARE", font=("Arial", 10, "bold"),
                           bg=self.accent_blue, fg="white")
        hw_title.pack(fill=tk.X, padx=0, pady=0)
        
        self.hw_text = tk.Text(left, height=30, width=20, 
                              bg=self.bg_darker, fg=self.text_dim,
                              font=("Courier", 8), relief=tk.FLAT, bd=0)
        self.hw_text.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)
        self.hw_text.config(state=tk.DISABLED)
        
        # CENTER PANEL - Terminal Output
        center = tk.Frame(content, bg=self.bg_darker)
        center.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=5, pady=0)
        
        screen_title = tk.Label(center, text="TERMINAL OUTPUT", font=("Arial", 10, "bold"),
                               bg=self.accent_blue, fg="white")
        screen_title.pack(fill=tk.X, padx=0, pady=0)
        
        screen = tk.Frame(center, bg="#000000", relief=tk.SUNKEN, bd=2)
        screen.pack(fill=tk.BOTH, expand=True, padx=8, pady=(8, 4))
        
        self.output_text = scrolledtext.ScrolledText(
            screen, bg="#000000", fg=self.text_green,
            font=("Courier New", 10),
            relief=tk.FLAT, bd=0, padx=8, pady=8,
            wrap=tk.WORD, state=tk.NORMAL
        )
        self.output_text.pack(fill=tk.BOTH, expand=True)
        self.output_text.config(state=tk.DISABLED)
        
        # Input area
        input_frame = tk.Frame(center, bg=self.bg_dark, height=40)
        input_frame.pack(fill=tk.X, padx=8, pady=(4, 0))
        input_frame.pack_propagate(False)
        
        prompt = tk.Label(input_frame, text="app>", 
                         font=("Courier New", 11, "bold"),
                         bg=self.bg_dark, fg=self.text_green)
        prompt.pack(side=tk.LEFT, padx=(0, 8))
        
        self.input_field = tk.Entry(input_frame, 
                                    font=("Courier New", 11),
                                    bg=self.bg_darker, fg=self.text_green,
                                    insertbackground=self.text_green,
                                    relief=tk.FLAT, bd=0)
        self.input_field.pack(side=tk.LEFT, fill=tk.X, expand=True, ipady=4)
        self.input_field.bind('<Return>', lambda e: self.send_command())
        
        # RIGHT PANEL - App & Device Manager
        right = tk.Frame(content, bg=self.bg_darker, relief=tk.SUNKEN, bd=1)
        right.pack(side=tk.LEFT, fill=tk.BOTH, padx=(5, 0), pady=0)
        right.pack_propagate(False)
        right.config(width=180)
        
        # App List
        apps_title = tk.Label(right, text="INSTALLED APPS", font=("Arial", 10, "bold"),
                             bg=self.accent_blue, fg="white")
        apps_title.pack(fill=tk.X, padx=0, pady=0)
        
        self.apps_frame = tk.Frame(right, bg=self.bg_darker)
        self.apps_frame.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)
        
        self.apps_listbox = tk.Listbox(self.apps_frame, 
                                       bg=self.bg_darker, fg=self.text_light,
                                       font=("Courier", 8), relief=tk.FLAT, bd=0)
        self.apps_listbox.pack(fill=tk.BOTH, expand=True)
        
        # Device Access (Permissions)
        access_title = tk.Label(right, text="PERMISSIONS", font=("Arial", 10, "bold"),
                               bg=self.accent_blue, fg="white")
        access_title.pack(fill=tk.X, padx=0, pady=(10, 0))
        
        self.access_text = tk.Text(right, height=10, width=20,
                                  bg=self.bg_darker, fg=self.text_dim,
                                  font=("Courier", 8), relief=tk.FLAT, bd=0)
        self.access_text.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)
        self.access_text.config(state=tk.DISABLED)
        
        # Button for removing app
        self.remove_btn = tk.Button(right, text="❌ REMOVE APP", 
                                   command=self.remove_app,
                                   bg=self.bg_darker, fg="#ff4444",
                                   font=('Arial', 9, 'bold'),
                                   relief=tk.FLAT, padx=10, pady=4)
        self.remove_btn.pack(fill=tk.X, padx=8, pady=4)
        
        # Status bar at bottom
        status_frame = tk.Frame(main, bg=self.bg_darker, height=25)
        status_frame.pack(fill=tk.X, padx=10, pady=(5, 10))
        status_frame.pack_propagate(False)
        
        self.status_label = tk.Label(status_frame, text="", 
                                     font=('Courier', 9), 
                                     bg=self.bg_darker, fg=self.text_dim)
        self.status_label.pack(side=tk.LEFT, padx=10, pady=5)
        
        self.input_field.focus()
        
    def install_apk(self):
        """Install APK"""
        file = filedialog.askopenfilename(
            title="Select APK file",
            filetypes=[("APK files", "*.apk"), ("All files", "*.*")]
        )
        if file:
            success, msg = self.device.install_apk(file)
            if success:
                self.device.app_output_append("Ready to run. Click RUN button.")
                messagebox.showinfo("Success", msg)
            else:
                messagebox.showerror("Error", msg)
    
    def run_app(self):
        """Run app"""
        if not self.device.installed_apps:
            messagebox.showwarning("Warning", "No APK installed")
            return
        
        # Run first installed app
        app_name = list(self.device.installed_apps.keys())[0]
        success, msg = self.device.launch_app(app_name)
        if not success:
            messagebox.showwarning("Warning", msg)
            return
        
        # Show helpful info about the app
        if "reccli" in app_name.lower():
            self.device.app_output_append("🎤 RecCLI Audio Recorder Started!")
            self.device.app_output_append("")
            self.device.app_output_append("━━━ COMMAND HELP ━━━")
            self.device.app_output_append("")
            self.device.app_output_append("This app has an interactive menu system.")
            self.device.app_output_append("After running, you'll see numbered menu options:")
            self.device.app_output_append("")
            self.device.app_output_append("  [1] Start recording")
            self.device.app_output_append("  [2] Stop recording")
            self.device.app_output_append("  [3] View recordings")
            self.device.app_output_append("  [4] Delete recording")
            self.device.app_output_append("  [5] Show status")
            self.device.app_output_append("  [6] Exit app")
            self.device.app_output_append("")
            self.device.app_output_append("Just type the number (1-6) and press Enter.")
            self.device.app_output_append("")
        
        self.input_field.focus()
    
    def show_app_manager(self):
        """Show app manager dialog with install/uninstall options"""
        if not self.device.installed_apps:
            messagebox.showinfo("Apps", "No apps installed yet")
            return
        
        # Create app manager window
        app_win = tk.Toplevel(self.root)
        app_win.title("App Manager")
        app_win.geometry("400x500")
        app_win.configure(bg=self.bg_dark)
        
        # Title
        title = tk.Label(app_win, text="Installed Applications", 
                        font=("Arial", 12, "bold"),
                        bg=self.accent_blue, fg="white")
        title.pack(fill=tk.X, padx=0, pady=0)
        
        # App list frame
        list_frame = tk.Frame(app_win, bg=self.bg_dark)
        list_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Info label
        info = tk.Label(list_frame, text="Click on an app to manage it",
                       font=("Arial", 9),
                       bg=self.bg_dark, fg=self.text_dim)
        info.pack(fill=tk.X, pady=(0, 10))
        
        # Create buttons for each installed app
        for app_name, app_info in self.device.installed_apps.items():
            size_kb = app_info['size'] / 1024
            
            app_frame = tk.Frame(list_frame, bg=self.bg_darker, relief=tk.RAISED, bd=1)
            app_frame.pack(fill=tk.X, pady=5)
            
            # App info
            info_text = f"{app_name} ({size_kb:.0f} KB)\nInstalled: {app_info['installed']}"
            label = tk.Label(app_frame, text=info_text,
                           font=("Courier", 9),
                           bg=self.bg_darker, fg=self.text_light, justify=tk.LEFT)
            label.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=8, pady=8)
            
            # Uninstall button
            uninstall_btn = tk.Button(
                app_frame, text="❌ UNINSTALL",
                command=lambda name=app_name: self.confirm_uninstall(name, app_win),
                bg=self.bg_darker, fg="#ff6666",
                font=('Arial', 9, 'bold'),
                relief=tk.FLAT, padx=10, pady=4
            )
            uninstall_btn.pack(side=tk.RIGHT, padx=8, pady=8)
        
        # Close button
        close_btn = tk.Button(app_win, text="Close",
                             command=app_win.destroy,
                             bg=self.accent_blue, fg="white",
                             font=('Arial', 10, 'bold'),
                             relief=tk.FLAT, padx=20, pady=10)
        close_btn.pack(pady=10)
    
    def confirm_uninstall(self, app_name, parent_window):
        """Ask user to confirm uninstall"""
        result = messagebox.askyesno(
            "Confirm Uninstall",
            f"Do you want to uninstall\n{app_name}?"
        )
        
        if result:
            self.device.uninstall_apk(app_name)
            self.device.app_output_append(f"✓ {app_name} uninstalled")
            messagebox.showinfo("Success", f"{app_name} has been uninstalled")
            parent_window.destroy()  # Close the app manager window
    
    def send_command(self):
        """Send command"""
        command = self.input_field.get().strip()
        self.input_field.delete(0, tk.END)
        
        if not command:
            return
        
        if self.device.app_running:
            # Check if this is RecCLI and handle menu inputs
            app_name = self.device.current_app or ""
            if "reccli" in app_name.lower():
                self.handle_reccli_command(command)
            else:
                self.device.send_command(command)
        else:
            self.device.app_output_append("> " + command)
            self.device.app_output_append("❌ No app running. Click RUN first.")
        
        self.input_field.focus()
    
    def handle_reccli_command(self, choice):
        """Handle RecCLI menu commands"""
        self.device.app_output_append(f"> {choice}")
        
        responses = {
            "1": [
                "━━━ RECORDING STARTED ━━━",
                "🔴 Recording audio...",
                "   Saving to: /sdcard/Recordings",
                "   Duration: 00:00",
                "",
                "Press 2 from menu to stop"
            ],
            "2": [
                "━━━ RECORDING STOPPED ━━━",
                "✓ Saved: recording_20250208_145230.m4a",
                "   Size: 4.8 MB",
                "   Location: /sdcard/Recordings",
            ],
            "3": [
                "━━━ YOUR RECORDINGS ━━━",
                "",
                "   [1] recording_20250208_145230.m4a (4.8 MB)",
                "   [2] recording_20250208_140015.m4a (3.2 MB)",
                "",
                "✓ Total: 2 recording(s)"
            ],
            "4": [
                "━━━ YOUR RECORDINGS ━━━",
                "",
                "   [1] recording_20250208_145230.m4a (4.8 MB)",
                "",
                "✓ Total: 1 recording(s)",
                "",
                "Enter number to delete (0 to cancel): "
            ],
            "5": [
                "━━━ RECORDER STATUS ━━━",
                "",
                "   Status: ⚫ IDLE",
                "   Microphone (RECORD_AUDIO): ✓ Granted",
                "   Storage (WRITE_EXTERNAL_STORAGE): ✓ Granted",
                "   Save path: /sdcard/Recordings",
                "   Recordings: 2",
            ],
            "6": [
                "👋 Thank you for using RecCLI!",
                "   Your recordings are saved.",
                "",
                "App terminated"
            ]
        }
        
        if choice in responses:
            for line in responses[choice]:
                self.device.app_output_append(line)
            
            # Show menu again if not exiting
            if choice != "6":
                self.device.app_output_append("")
                self.show_reccli_menu()
        else:
            self.device.app_output_append("❌ Invalid choice! Try again.")
            self.device.app_output_append("")
            self.show_reccli_menu()
    
    def show_reccli_menu(self):
        """Display RecCLI menu"""
        self.device.app_output_append("╔════════════════════════════════════════════╗")
        self.device.app_output_append("║           MAIN MENU                        ║")
        self.device.app_output_append("╚════════════════════════════════════════════╝")
        self.device.app_output_append("")
        self.device.app_output_append("  [1] Start recording")
        self.device.app_output_append("  [2] Stop recording")
        self.device.app_output_append("  [3] View recordings")
        self.device.app_output_append("  [4] Delete recording")
        self.device.app_output_append("  [5] Show status")
        self.device.app_output_append("  [6] Exit app")
        self.device.app_output_append("")
        self.device.app_output_append("Choose option (1-6): ")
    
    def toggle_power(self):
        """Toggle power"""
        is_on = self.device.power_toggle()
        if is_on:
            self.device.app_output_append("✓ Device powered on")
        else:
            self.device.app_output_append("Device powered off")
    
    def change_volume(self, delta):
        """Change volume"""
        vol = self.device.adjust_volume(delta)
        self.device.app_output_append(f"Volume: {vol}%")
    
    def remove_app(self):
        """Remove selected app"""
        if not self.device.installed_apps:
            messagebox.showwarning("Warning", "No apps installed")
            return
        
        selection = self.apps_listbox.curselection()
        if not selection:
            messagebox.showwarning("Warning", "Select an app to remove")
            return
        
        app_name = list(self.device.installed_apps.keys())[selection[0]]
        if messagebox.askyesno("Confirm", f"Remove {app_name}?"):
            self.device.uninstall_apk(app_name)
            self.device.app_output_append(f"✓ {app_name} removed")
    
    def update_display(self):
        """Update display"""
        # Update terminal output
        self.output_text.config(state=tk.NORMAL)
        self.output_text.delete(1.0, tk.END)
        
        if not self.device.screen_on:
            self.output_text.insert(tk.END, "\n\n      🔒 DEVICE OFF 🔒\n\n  Press POWER to turn on")
            self.output_text.config(fg=self.text_dim)
        elif self.device.output_lines:
            content = "\n".join(self.device.output_lines)
            self.output_text.insert(tk.END, content)
            self.output_text.config(fg=self.text_green)
            self.output_text.see(tk.END)
        else:
            self.output_text.insert(tk.END, "No output yet")
            self.output_text.config(fg=self.text_dim)
        
        self.output_text.config(state=tk.DISABLED)
        
        # Update hardware info
        self.hw_text.config(state=tk.NORMAL)
        self.hw_text.delete(1.0, tk.END)
        hw_info = f"""API Level: 33
ABI: arm64-v8a
Power: {'ON' if self.device.screen_on else 'OFF'}
Battery: {self.device.battery}%
Volume: {self.device.volume}%

RAM
━━━━━━━━━━━
Used: {self.device.ram_used} MB
Total: {self.device.ram_total} MB
{self.device.get_ram_percent():.0f}% used

STORAGE
━━━━━━━━━━━
Used: {self.device.storage_used} GB
Total: {self.device.storage_total} GB
{self.device.get_storage_percent():.0f}% used"""
        self.hw_text.insert(tk.END, hw_info)
        self.hw_text.config(state=tk.DISABLED)
        
        # Update apps list
        self.apps_listbox.delete(0, tk.END)
        for app in self.device.list_apps():
            self.apps_listbox.insert(tk.END, f"{app['name']}\n{app['size']}")
        
        # Update permissions
        self.access_text.config(state=tk.NORMAL)
        self.access_text.delete(1.0, tk.END)
        perms = ""
        for perm, enabled in self.device.device_perms.items():
            status = "✓" if enabled else "✗"
            perms += f"{status} {perm}\n"
        self.access_text.insert(tk.END, perms)
        self.access_text.config(state=tk.DISABLED)
        
        # Update status bar
        self.status_label.config(text=f"RAM: {self.device.get_ram_percent():.0f}% | Storage: {self.device.get_storage_percent():.0f}%")
        
        self.root.after(300, self.update_display)


def main():
    root = tk.Tk()
    gui = DeviceGUI(root)
    root.mainloop()


if __name__ == "__main__":
    main()
