# DevKit GUI Virtual Machine - Complete Guide

## What is DevKit GUI VM?

**DevKit GUI VM** is a graphical Android device simulator for testing D language CLI applications. It provides:

- ✅ **Real GUI Window** - Looks and acts like an Android phone
- ✅ **APK Installation** - Install and test your compiled apps
- ✅ **App Execution** - Run apps with interactive command input
- ✅ **Device Controls** - Power button, volume, screen rotation
- ✅ **Status Bar** - Real-time display of device info (time, battery, volume)
- ✅ **Lock Screen** - Power off/on functionality
- ✅ **Multi-App Support** - Install multiple APKs

## Quick Start

### Launch the GUI VM

```bash
# From anywhere
python3 /home/void/Documents/tools/devkit/devkit-gui-vm.py

# Or from devkit directory
./devkit-gui-vm.py

# Or if you add to PATH
devkit-gui-vm
```

### Basic Workflow

1. **Install an APK**
   - Click "📦 Install APK"
   - Select your built APK file
   - APK loads into the VM

2. **Launch the App**
   - Click "▶ Run App"
   - App interface appears on screen
   - Ready for commands

3. **Control the App**
   - Type commands in the input field
   - Press Enter or click "Send"
   - Output displays on screen

4. **Device Controls**
   - **Power** - Toggle screen on/off (lock/unlock)
   - **Vol+/Vol-** - Adjust volume
   - **🔄 Rotate** - Switch between portrait/landscape
   - **Back/Home/Recents** - Navigation buttons

## Screen Recorder Example

### Step 1: Build the Recorder APK

```bash
cd /home/void/recorder
/home/void/Documents/tools/devkit/build/devkit build
```

Output: `build/recorder-release.apk` (118 KB)

### Step 2: Launch GUI VM

```bash
python3 /home/void/Documents/tools/devkit/devkit-gui-vm.py
```

### Step 3: Install and Test

- Click "📦 Install APK"
- Select `/home/void/recorder/build/recorder-release.apk`
- Click "▶ Run App"
- Type commands:
  ```
  status
  list
  start screen
  stop
  help
  exit
  ```

## GUI VM Features

### Screen Display
- **Home Screen** - Shows when no app is running
- **App Screen** - Displays app output with last 20 lines
- **Lock Screen** - Appears when power is off
- **Status Bar** - Time, API level, Battery %, Volume %

### Device Controls

| Button | Function |
|--------|----------|
| Power | Toggle screen on/off (lock/unlock) |
| Vol+ | Increase volume (0-100%) |
| Vol- | Decrease volume (0-100%) |
| 🔄 Rotate | Switch portrait ↔ landscape |
| ◀ Back | Exit running app |
| ⌂ Home | Return to home screen |
| ⊞ Recents | Show recent apps |

### App Management

| Button | Function |
|--------|----------|
| 📦 Install APK | Browse and install APK |
| ▶ Run App | Launch installed app |
| 📱 List Apps | Show all installed apps |
| ⚙ Info | Display device information |

## Advantages vs Physical Device Testing

| Feature | Physical Device | GUI VM |
|---------|-----------------|--------|
| Screen display | ✅ Real | ✅ Simulated |
| App launch | ✅ Real | ✅ Simulated |
| Device controls | ✅ Real buttons | ✅ GUI buttons |
| ABI compatibility | ⚠️ arm64-v8a required | ✅ Any ABI (simulated) |
| Setup time | ⏱️ 10+ minutes | ⚡ Instant |
| Code changes test | ⏱️ Full rebuild + deploy | ⚡ Instant |
| Cost | 💰 Expensive device | 💻 Free (included) |
| Multiple devices | 💰 Buy each one | ✅ Launch multiple VMs |

## Workflow: Rapid Development Cycle

### Traditional Method (with physical device)
```
Edit code → Build APK → Install on device → Test → Fix → Repeat
         (2-3 min)    (1-2 min)          (1 min)
        Total: ~4-6 minutes per iteration
```

### DevKit GUI VM Method
```
Edit code → Build APK → Install in GUI VM → Test → Fix → Repeat
         (2-3 min)    (10 seconds)       (instant)
        Total: ~2-3 minutes per iteration
```

## Use Cases

### 1. Rapid CLI App Development
- Make source code change
- Build APK (fast)
- Install in GUI VM (instant)
- Test interactive commands
- Iterate quickly

### 2. Testing Multiple Scenarios
- Create test APK variants
- Install multiple APKs in different VM instances
- Compare behavior side-by-side

### 3. CI/CD Pipeline
- Run headless (no X11 needed)
- Automated app testing
- Verify APK integrity
- Record test results

### 4. Demo & Presentation
- Launch GUI VM
- Install your app
- Show live interactive demo
- No real device needed
- No network setup required

### 5. Educational Use
- Learn Android development
- Understand APK structure
- Debug CLI app behavior
- No expensive hardware needed

## Important Notes

⚠️ **What's Simulated:**
- App output display
- Device button presses
- Screen lock/unlock
- Volume changes
- Screen rotation

⚠️ **What's NOT Simulated:**
- Actual ARM code execution (shown in output)
- Real hardware sensors
- Actual file system access
- Network requests (would pass through)
- Actual recording functionality (mocked)

## Tips & Tricks

### Test Multiple APKs
```bash
# Window 1
python3 devkit-gui-vm.py
# Install app-v1.apk, test, then close

# Window 2
python3 devkit-gui-vm.py
# Install app-v2.apk, test, compare behavior
```

### Quick Deployment Cycle
1. Save source code change
2. Run: `devkit build`
3. Switch to GUI VM window
4. Click "Install APK" → select new APK
5. Click "Run App"
6. Test immediately

### Check APK Before Installing
```bash
# Verify binary manifest
hexdump -C build/app-release.apk | head -1
# Look for: 03 00 08 00 (Android binary format)

# List contents
unzip -l build/app-release.apk | head -10

# Then install in GUI VM
```

### Debug App Output
- App output appears on screen
- Up to 20 lines visible at once
- Scroll shows older output
- Command history preserved

## Keyboard Shortcuts

Inside the "Command:" input field:
- `Enter` - Send command to app
- `Ctrl+C` - Exit app (if running)

Note: Keyboard shortcuts for device controls coming soon.

## Advanced Features

### Custom Device Profiles (Future)
```python
# In devkit-gui-vm.py
DEVICES = {
    "pixel-7a": {"api": 33, "abi": "arm64-v8a", ...},
    "pixel-6": {"api": 31, "abi": "arm64-v8a", ...},
    "generic": {"api": 30, "abi": "armeabi-v7a", ...}
}
```

### Recording Session (Future)
- Screenshot capability
- Video recording of interactions
- Save test sessions

### Network Simulation (Future)
- Fake network responses
- Test connectivity errors
- Mock API servers

## Troubleshooting

### GUI doesn't appear
```bash
# Make sure you have tkinter
python3 -m tkinter

# If missing:
sudo apt-get install python3-tk
```

### APK installation fails
- Ensure APK exists at path
- Check file permissions: `ls -l path/to/apk`
- Verify it's a valid ZIP: `unzip -t apk.apk`

### Commands don't execute
- Make sure "Run App" was clicked first
- App must be running (check title bar)
- Type command and press Enter (or click Send)

### High CPU usage
- Reduce update frequency (change line: `self.root.after(500, ...)`)
- Close unnecessary windows
- Check for infinite loops in app code

## Integration with DevKit

### Quick Start Commands

```bash
# Build your app
cd my-app
devkit build

# Test in GUI VM
python3 /home/void/Documents/tools/devkit/devkit-gui-vm.py

# Select build/my-app-release.apk
# Click "Run App"
# Test commands
```

### From DevKit Directory

```bash
cd /home/void/Documents/tools/devkit

# Launch GUI VM
./devkit-gui-vm.py

# Or use with any project
python3 devkit-gui-vm.py
```

## Next Steps

1. ✅ **Test Recorder App** - Already set up
   ```bash
   python3 devkit-gui-vm.py
   # Install /home/void/recorder/build/recorder-release.apk
   ```

2. 🔄 **Create New Project**
   ```bash
   devkit new myapp --lang d
   cd myapp
   devkit build
   # Then test in GUI VM
   ```

3. 📈 **Iterate Rapidly**
   - Edit source code
   - Run `devkit build`
   - Install new APK in GUI VM
   - Test immediately

4. 📚 **Learn from Examples**
   - See how commands work in real app
   - Understand output format
   - Test error handling

## Features Comparison

### CLI VM (`devkit vm`)
- Terminal-based
- No GUI
- Text-only output
- Lightweight

### GUI VM (`devkit-gui-vm.py`)
- Graphical window
- Looks like phone
- Visual feedback
- Better UX

### Physical Device
- Real hardware
- Actual device
- Production ready
- Needs setup

**Recommendation:** Start with **GUI VM** for development, test on physical device before release.

## Performance Notes

- GUI updates every 500ms (configurable)
- Instant APK installation simulation
- No actual ARM code execution needed
- Runs on any system with Python 3 + Tkinter

## License

DevKit GUI VM - Part of DevKit Framework
Licensed under MIT License
