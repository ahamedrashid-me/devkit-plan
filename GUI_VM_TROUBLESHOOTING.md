# DevKit GUI VM - Troubleshooting Guide

## Common Issues & Solutions

### Issue: "command not found: python3"

**Problem:** Python 3 is not installed on your system.

**Solutions:**

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install python3 python3-tk
```

**Fedora:**
```bash
sudo dnf install python3 python3-tkinter
```

**macOS:**
```bash
brew install python@3.11
```

**Windows:**
- Download from [python.org](https://www.python.org/downloads/)
- Check "Add Python to PATH" during installation
- Install from Microsoft Store: `python3`

**Verify installation:**
```bash
python3 --version
```

---

### Issue: "No module named 'tkinter'"

**Problem:** Tkinter is not installed (required for GUI).

**Solutions:**

**Ubuntu/Debian:**
```bash
sudo apt install python3-tk
```

**Fedora:**
```bash
sudo dnf install python3-tkinter
```

**macOS:**
Usually included with Python 3 installation. If missing:
```bash
brew install python-tk@3.11
```

**Windows:**
Re-run Python installer and check "tcl/tk and IDLE" option.

**Verify installation:**
```bash
python3 -c "import tkinter; print('OK')"
```

---

### Issue: GUI doesn't open or appears frozen

**Problem:** Application startup or window rendering issue.

**Diagnosis:**
```bash
# Run with verbose output
python3 devkit-gui-vm.py
```

**Solutions:**

1. **Check if process exists:**
   ```bash
   ps aux | grep devkit-gui-vm
   ```

2. **Clear any zombie processes:**
   ```bash
   pkill -9 devkit-gui-vm
   ```

3. **Run with debug output:**
   ```bash
   python3 -u devkit-gui-vm.py 2>&1 | tee debug.log
   ```

4. **On Linux with no display:**
   - Need X11 or Wayland display server
   - Run: `echo $DISPLAY` (should show `:0` or similar)
   - If empty, set: `export DISPLAY=:0`

5. **On WSL (Windows Subsystem for Linux):**
   ```bash
   # Install X11 server (VcXsrv or XMing)
   # Then set display:
   export DISPLAY=:0
   ```

---

### Issue: "Permission denied" when running `./devkit-vm`

**Problem:** Script doesn't have execute permission.

**Solution:**
```bash
chmod +x devkit-vm
chmod +x devkit-gui-vm.py
```

**Verify:**
```bash
ls -l devkit-vm
# Should show: -rwxr-xr-x (or similar with 'x')
```

---

### Issue: Window too small or doesn't resize properly

**Problem:** Display scaling or window manager issue.

**Solutions:**

1. **Try resizing manually:**
   - Drag window corners to make larger
   - Should scale from 600x800 minimum

2. **Check display scaling:**
   - On Linux: `xdpyinfo | grep DPI`
   - On macOS: Check System Preferences > Displays
   - On Windows: Check Display Settings > Scale and layout

3. **Force window size:**
   Edit `devkit-gui-vm.py` line ~70:
   ```python
   # Change default_width and default_height
   default_width = 1000
   default_height = 1200
   ```

---

### Issue: "Cannot read APK file" when installing

**Problem:** APK file not found or not readable.

**Solutions:**

1. **Check file exists:**
   ```bash
   ls -la path/to/your.apk
   ```

2. **Check file format:**
   ```bash
   file your.apk
   # Should show: Zip archive data
   ```

3. **Build new APK:**
   ```bash
   cd /home/void/Documents/tools/devkit
   devkit build
   ```

4. **Use full path:**
   - Instead of relative path `./your.apk`
   - Use absolute path `/home/user/projects/your.apk`

---

### Issue: App output not showing

**Problem:** Command executed but no output appears.

**Solutions:**

1. **Check if app is running:**
   - Look for power button status
   - Check if screen says "POWERED ON"

2. **Try simple command:**
   - Type: `help`
   - Or: `status`

3. **Check app installation:**
   - Click "📋 Apps"
   - Should see your app listed
   - If not, reinstall APK

4. **Clear and restart:**
   - Close GUI VM window
   - Run: `./devkit-vm` again
   - Reinstall APK
   - Try again

---

### Issue: Commands typed but don't execute

**Problem:** Input field not focused or enter key not working.

**Solutions:**

1. **Click input field:**
   - Click in the text box at bottom
   - Type your command
   - Press Enter

2. **Check input focus:**
   - Cursor should blink in input field
   - If not, click there

3. **Use keyboard navigation:**
   - Press Tab to move to input field
   - Should highlight input area
   - Then type and press Enter

4. **Clear input field:**
   - Select all text: Ctrl+A
   - Delete: press Delete key
   - Type new command

---

### Issue: Screen appears all black (lock screen stuck)

**Problem:** Device powered off and UI not responding.

**Solutions:**

1. **Press power button:**
   - Should unlock device
   - Should show status bar

2. **Close and restart:**
   ```bash
   pkill devkit-gui-vm
   ./devkit-vm
   ```

3. **Check power button state:**
   - Look at "Powered" indicator
   - Should toggle when you click power button

---

### Issue: Memory usage too high

**Problem:** GUI VM consuming excessive memory.

**Diagnosis:**
```bash
ps aux | grep devkit-gui-vm
# Check RSS column (resident set size)
```

**Solutions:**

1. **Close other applications:**
   - Free up system memory
   - Try again

2. **Clear output history:**
   - Close GUI VM: `pkill devkit-gui-vm`
   - Restart: `./devkit-vm`
   - Won't carry over large output

3. **Limit output:**
   - Avoid commands that produce >1000 lines
   - Use `head` or `tail` to limit output

---

### Issue: GUI text is blurry or hard to read

**Problem:** Font rendering on high-DPI displays.

**Solutions:**

1. **Adjust font size:**
   Edit `devkit-gui-vm.py` around line 150:
   ```python
   # Find: "Courier", 10
   # Change to: "Courier", 12  (or 14, 16)
   ```

2. **Change font:**
   Replace `"Courier"` with:
   - Linux: `"DejaVu Sans Mono"`
   - macOS: `"Monaco"`
   - Windows: `"Consolas"`

3. **System scaling:**
   - Check OS display scaling settings
   - May need to adjust window size

---

### Issue: Color scheme looks wrong

**Problem:** Terminal colors not displaying correctly.

**Solutions:**

1. **Check terminal color support:**
   ```bash
   echo $TERM
   # Should be: xterm-256color or similar
   ```

2. **Force color mode:**
   ```bash
   export TERM=xterm-256color
   ./devkit-vm
   ```

3. **Use basic colors:**
   Edit `devkit-gui-vm.py`:
   - Find color definitions (lines ~50-60)
   - Change hex values to standard colors

---

### Issue: "APK not a valid Android package"

**Problem:** Corrupted or malformed APK file.

**Solutions:**

1. **Check APK integrity:**
   ```bash
   unzip -t your.apk | head
   # Should show "testing" and "OK"
   ```

2. **Rebuild APK:**
   ```bash
   devkit build --force
   ```

3. **Check manifest:**
   ```bash
   aapt dump badging your.apk
   # Should show package info
   ```

4. **Use test APK:**
   ```bash
   # Use recorder-release.apk from DevKit
   cp /home/void/recorder/build/recorder-release.apk ./
   # Install this version
   ```

---

### Issue: Multiple windows open or can't close

**Problem:** Process management issue.

**Solutions:**

1. **Kill all instances:**
   ```bash
   pkill -f devkit-gui-vm
   ```

2. **Check processes:**
   ```bash
   ps aux | grep devkit
   ```

3. **Use system monitor:**
   - Linux: `gnome-system-monitor`
   - Find "devkit" process
   - Click "End Process"

4. **Restart system (last resort):**
   - Save work first
   - Reboot system
   - Try again

---

## Performance Tips

### Improve Speed

1. **Close other applications:**
   ```bash
   # Free memory
   # Improves responsiveness
   ```

2. **Use SSD storage:**
   - Faster file operations
   - Better GUI responsiveness

3. **Disable system effects:**
   - Reduce visual effects in OS
   - Makes GUI smoother

### Optimize Memory

1. **Limit app output:**
   - Use filtering in commands
   - Avoid huge logs

2. **Regular restart:**
   ```bash
   pkill devkit-gui-vm
   ./devkit-vm  # Fresh start
   ```

---

## Debug Mode

### Enable Debugging

```bash
# Run with Python debug output
python3 -m pdb devkit-gui-vm.py

# Or with verbose output
python3 -u devkit-gui-vm.py 2>&1 | tee debug.log
```

### Check Logs

```bash
# View recent errors
tail -f debug.log

# Search for errors
grep -i error debug.log

# Count warnings
grep -i warning debug.log | wc -l
```

---

## Getting Help

### Collect Debug Info

```bash
# System info
python3 --version
python3 -c "import tkinter; print('Tkinter OK')"

# GUI VM version
head -5 devkit-gui-vm.py

# Device info
ls -la devkit-gui-vm.py

# Run diagnostic
python3 devkit-gui-vm.py 2>&1 | head -20
```

### Report Issues

Include:
1. Error message (full text)
2. Steps to reproduce
3. Operating system (Linux/macOS/Windows)
4. Python version: `python3 --version`
5. Tkinter status: `python3 -c "import tkinter; print('OK')"`

---

## Advanced Troubleshooting

### Strace (Linux only)

```bash
# Trace system calls
strace -e trace=file python3 devkit-gui-vm.py 2>&1 | grep error

# Shows what files GUI tries to access
```

### Valgrind (Linux only)

```bash
# Check for memory leaks
valgrind --leak-check=full python3 devkit-gui-vm.py
```

### Python Profiler

```bash
# Show performance bottlenecks
python3 -m cProfile devkit-gui-vm.py 2>&1 | sort -nrk 3 | head -20
```

---

## Quick Solutions Checklist

- [ ] Python 3 installed? `python3 --version`
- [ ] Tkinter available? `python3 -c "import tkinter"`
- [ ] Script executable? `ls -la devkit-vm`
- [ ] X11/display working? `echo $DISPLAY`
- [ ] File paths correct? `ls -la *.apk`
- [ ] Enough memory? `free -h`
- [ ] No other instances? `pkill devkit-gui-vm`

---

## Still Having Issues?

1. **Check the documentation:**
   - `GUI_VM_SETUP.md` - Setup guide
   - `GUI_VM_GUIDE.md` - Feature guide
   - `README.md` - Main overview

2. **Review the code:**
   - `devkit-gui-vm.py` - Application code
   - Check for comments explaining features

3. **Test with example:**
   - Use: `/home/void/recorder/build/recorder-release.apk`
   - Known working application
   - Helps isolate your APK issues

4. **Rebuild everything:**
   ```bash
   cd /home/void/Documents/tools/devkit
   dub clean
   dub build
   ```

---

**Last Updated:** 2025-12-08
**DevKit Version:** Latest
**GUI VM Version:** Professional Edition
