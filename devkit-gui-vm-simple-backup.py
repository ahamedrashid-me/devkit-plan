#!/usr/bin/env python3
"""
DevKit GUI Virtual Machine - Simple, Clean Version
Minimalist Android device simulator for testing CLI apps
Focus: Install APK → Run → See Output. That's it.
"""

import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext
import os
from datetime import datetime
import threading
import time

class MobileDevice:
    """Simple Android device simulator"""
    def __init__(self):
        self.installed_apk = None
        self.app_running = False
        self.screen_on = True
        self.battery = 85
        self.volume = 70
        self.output_lines = []
        
    def install_apk(self, apk_path):
        """Install APK"""
        if not os.path.exists(apk_path):
            return False, "File not found"
        
        try:
            self.installed_apk = {
                'name': os.path.basename(apk_path),
                'path': apk_path,
                'size': os.path.getsize(apk_path)
            }
            self.output_lines = []
            self.app_output_append(f"✓ {self.installed_apk['name']} installed successfully")
            return True, "Installation successful"
        except Exception as e:
            return False, str(e)
    
    def app_output_append(self, line):
        """Add line to app output"""
        self.output_lines.append(line)
        # Keep last 100 lines only
        if len(self.output_lines) > 100:
            self.output_lines = self.output_lines[-100:]
    
    def launch_app(self):
        """Launch installed app"""
        if not self.installed_apk:
            return False, "No APK installed"
        
        self.app_running = True
        self.screen_on = True
        self.output_lines = [f"$ {self.installed_apk['name']}"]
        self.app_output_append("Ready for commands...")
        return True, "App launched"
    
    def send_command(self, command):
        """Send command to app"""
        if not self.app_running:
            return False, "App not running"
        
        self.app_output_append(f"> {command}")
        
        # Simulate command response
        if command.lower() == "help":
            self.app_output_append("Available commands: help, status, exit")
        elif command.lower() == "status":
            self.app_output_append(f"Status: Running | Battery: {self.battery}%")
        elif command.lower() == "exit":
            self.app_running = False
            self.app_output_append("App closed")
        else:
            self.app_output_append(f"$ {command}")
        
        return True, ""
    
    def power_toggle(self):
        """Toggle screen on/off"""
        self.screen_on = not self.screen_on
        if not self.screen_on:
            self.app_running = False
        return self.screen_on
    
    def adjust_volume(self, delta):
        """Change volume"""
        self.volume = max(0, min(100, self.volume + delta))
        return self.volume
    
    def get_status_text(self):
        """Get device status"""
        status = f"API 33 | arm64-v8a | 🔋 {self.battery}% | 🔊 {self.volume}%"
        if self.installed_apk:
            status += f" | {self.installed_apk['name']}"
        return status


class DeviceGUI:
    """Professional, minimalist GUI"""
    def __init__(self, root):
        self.root = root
        self.device = MobileDevice()
        
        # Window setup
        self.root.title("DevKit Virtual Machine")
        self.root.geometry("800x700")
        self.root.minsize(600, 500)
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
        """Create the UI layout"""
        # Main container
        main = tk.Frame(self.root, bg=self.bg_dark)
        main.pack(fill=tk.BOTH, expand=True, padx=0, pady=0)
        
        # === HEADER ===
        header = tk.Frame(main, bg=self.accent_blue, height=50)
        header.pack(fill=tk.X, padx=0, pady=0)
        header.pack_propagate(False)
        
        title = tk.Label(header, text="◯ DevKit Virtual Machine", 
                        font=("Arial", 18, "bold"), 
                        bg=self.accent_blue, fg="white")
        title.pack(side=tk.LEFT, padx=20, pady=10)
        
        # === TOOLBAR ===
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
        
        tk.Button(toolbar, text="📦 INSTALL APK", command=self.install_apk, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="▶ RUN APP", command=self.run_app, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="⚫ POWER", command=self.toggle_power, **btn_style).pack(side=tk.LEFT, padx=5)
        tk.Button(toolbar, text="🔊 +", command=lambda: self.change_volume(10), **btn_style).pack(side=tk.LEFT, padx=2)
        tk.Button(toolbar, text="🔊 -", command=lambda: self.change_volume(-10), **btn_style).pack(side=tk.LEFT, padx=2)
        
        # === CONTENT AREA ===
        content = tk.Frame(main, bg=self.bg_dark)
        content.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Status bar
        status_frame = tk.Frame(content, bg=self.bg_darker, height=25)
        status_frame.pack(fill=tk.X, pady=(0, 10))
        status_frame.pack_propagate(False)
        
        self.status_label = tk.Label(status_frame, text="", 
                                     font=('Courier', 9), 
                                     bg=self.bg_darker, fg=self.text_dim)
        self.status_label.pack(side=tk.LEFT, padx=10, pady=5)
        
        # Display area (phone screen)
        display_frame = tk.Frame(content, bg=self.bg_darker, relief=tk.FLAT, bd=1)
        display_frame.pack(fill=tk.BOTH, expand=True, padx=0, pady=0)
        
        # Phone bezel (border)
        bezel = tk.Frame(display_frame, bg=self.bg_darker, relief=tk.SUNKEN, bd=3)
        bezel.pack(fill=tk.BOTH, expand=True, padx=8, pady=8)
        
        # Screen content
        screen = tk.Frame(bezel, bg="#000000")
        screen.pack(fill=tk.BOTH, expand=True, padx=6, pady=6)
        
        # Terminal output
        self.output_text = scrolledtext.ScrolledText(
            screen, 
            bg="#000000", fg=self.text_green,
            font=("Courier New", 10),
            relief=tk.FLAT, bd=0, padx=8, pady=8,
            wrap=tk.WORD, state=tk.NORMAL
        )
        self.output_text.pack(fill=tk.BOTH, expand=True)
        self.output_text.config(state=tk.DISABLED)
        
        # === INPUT AREA ===
        input_frame = tk.Frame(main, bg=self.bg_dark, height=50)
        input_frame.pack(fill=tk.X, padx=10, pady=(5, 10))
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
        self.input_field.pack(side=tk.LEFT, fill=tk.X, expand=True, ipady=8)
        self.input_field.bind('<Return>', lambda e: self.send_command())
        
        # Focus on input field
        self.input_field.focus()
        
    def install_apk(self):
        """Install APK dialog"""
        file = filedialog.askopenfilename(
            title="Select APK file",
            filetypes=[("APK files", "*.apk"), ("All files", "*.*")]
        )
        if file:
            success, msg = self.device.install_apk(file)
            if success:
                self.device.app_output_append("Ready to run. Click RUN APP button.")
                messagebox.showinfo("Success", msg)
            else:
                messagebox.showerror("Error", msg)
    
    def run_app(self):
        """Run installed app"""
        success, msg = self.device.launch_app()
        if not success:
            messagebox.showwarning("Warning", msg)
        self.input_field.focus()
    
    def send_command(self):
        """Send command to app"""
        command = self.input_field.get().strip()
        self.input_field.delete(0, tk.END)
        
        if not command:
            return
        
        if self.device.app_running:
            self.device.send_command(command)
        else:
            self.device.app_output_append("> " + command)
            self.device.app_output_append("❌ No app running. Click RUN APP first.")
        
        self.input_field.focus()
    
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
    
    def update_display(self):
        """Update the display"""
        # Update output
        self.output_text.config(state=tk.NORMAL)
        self.output_text.delete(1.0, tk.END)
        
        if not self.device.screen_on:
            self.output_text.insert(tk.END, "\n\n        🔒 DEVICE OFF 🔒\n\n    Press POWER to turn on")
            self.output_text.config(fg=self.text_dim)
        elif self.device.output_lines:
            content = "\n".join(self.device.output_lines)
            self.output_text.insert(tk.END, content)
            self.output_text.config(fg=self.text_green)
            # Auto-scroll to bottom
            self.output_text.see(tk.END)
        else:
            self.output_text.insert(tk.END, "No output yet")
            self.output_text.config(fg=self.text_dim)
        
        self.output_text.config(state=tk.DISABLED)
        
        # Update status bar
        self.status_label.config(text=self.device.get_status_text())
        
        # Schedule next update
        self.root.after(300, self.update_display)


def main():
    root = tk.Tk()
    gui = DeviceGUI(root)
    root.mainloop()


if __name__ == "__main__":
    main()
