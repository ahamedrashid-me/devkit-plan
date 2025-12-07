# DevKit Quick Reference Guide

## Installation & Setup

DevKit is located at: `/home/void/Documents/tools/devkit/`

The compiled executable is: `/home/void/Documents/tools/devkit/build/devkit`

### Add to PATH (Optional)
```bash
export PATH="/home/void/Documents/tools/devkit/build:$PATH"
devkit help
```

## Basic Commands

### Create a New Project
```bash
devkit new myapp --lang d
```

This will interactively ask for:
- Project name
- Package name (e.g., com.example.myapp)
- Author name and email
- Company/Organization name
- Project description
- License (MIT, Apache 2.0, GPL 3.0, or Proprietary)
- Minimum and target SDK versions

### Build APK
```bash
cd myapp
devkit build
```

Output: `./build/myapp-release.apk` (signed and aligned)

### Test in Virtual Machine
```bash
devkit vm
```

Then in the VM:
```
device:~$ install ./build/myapp-release.apk
device:~$ run
device:~$ list
device:~$ info
device:~$ exit
```

### Deploy to Device
```bash
# Make sure device is connected via USB
devkit deploy

# Or specify a specific device
devkit deploy -d <device-id>
```

### Clean Build
```bash
devkit clean
```

## Complete Workflow Example

```bash
# 1. Create project
devkit new HelloApp --lang d
cd HelloApp

# 2. Edit the app (src/main.d)
# ... add your CLI app logic ...

# 3. Build APK
devkit build

# 4. Test in VM (no device needed!)
devkit vm
# Type: install ./build/HelloApp-release.apk
# Type: run
# Type: exit

# 5. Deploy to physical device
devkit deploy
```

## DevKit Virtual Machine

### Start VM
```bash
devkit vm
```

### VM Options
```bash
devkit vm --name "my-vm" --api 33 --abi arm64-v8a
```

### VM Commands
| Command | Purpose |
|---------|---------|
| `install <path/to/apk>` | Install APK from file |
| `run` | Run the installed app |
| `list` or `ls` | List installed applications |
| `info` | Show device information |
| `adb <command>` | Execute ADB-style commands |
| `help` | Show available commands |
| `clear` | Clear the terminal |
| `exit` or `quit` | Close the virtual machine |

## Project Structure

After running `devkit new myapp --lang d`, you get:

```
myapp/
├── src/
│   └── main.d              # Your app code
├── dub.json                # Package config (with metadata)
├── AndroidManifest.xml     # Android manifest
├── build.sh                # Build script
└── build/
    ├── app                 # Debug executable
    ├── myapp-release.apk   # Signed & aligned APK
    └── ...                 # Build artifacts
```

## Example D App (CLI Calculator)

Create `src/main.d`:

```d
module app.main;

import std.stdio;
import std.string;
import std.conv;
import std.array;

void main() {
    writeln("Welcome to Calculator CLI");
    writeln("Type 'help' for commands, 'exit' to quit\n");
    
    while (true) {
        write("> ");
        string input = readln().strip();
        
        if (input.empty) continue;
        
        auto parts = input.split();
        string cmd = parts[0];
        
        switch (cmd) {
            case "add":
                if (parts.length >= 3) {
                    int a = to!int(parts[1]);
                    int b = to!int(parts[2]);
                    writefln("%d + %d = %d", a, b, a + b);
                }
                break;
                
            case "sub":
                if (parts.length >= 3) {
                    int a = to!int(parts[1]);
                    int b = to!int(parts[2]);
                    writefln("%d - %d = %d", a, b, a - b);
                }
                break;
                
            case "help":
                writeln("Commands: add, sub, exit");
                break;
                
            case "exit":
                writeln("Goodbye!");
                return;
                
            default:
                writefln("Unknown command: %s", cmd);
                break;
        }
    }
}
```

Then build:
```bash
devkit build
```

Test in VM:
```bash
devkit vm
device:~$ install ./build/calculator-release.apk
device:~$ run
device:~$ exit
```

Deploy to device:
```bash
devkit deploy
```

## Screen Recorder Example

A complete working example is included:

```bash
# Test the existing recorder app
devkit vm
device:~$ install /home/void/recorder/build/recorder-release.apk
device:~$ list
device:~$ run
device:~$ info
device:~$ exit
```

Run the demo script:
```bash
/home/void/Documents/tools/devkit/demo.sh
```

## Troubleshooting

### APK Installation Fails on Device

**Error:** `INSTALL_FAILED_NO_MATCHING_ABIS`

This means the compiled app's CPU architecture doesn't match the device. Current limitation: LDC2 compiles to 32-bit ARM (armeabi-v7a), but some modern devices only support 64-bit (arm64-v8a).

**Solution:** 
- Use DevKit Virtual Machine for testing (no device needed)
- For device deployment, wait for 64-bit ARM support (requires Android NDK setup)

### APK is Not Binary Manifest

The binary manifest format is critical for Android compatibility. All DevKit APKs are verified to use the correct binary format (`03 00 08 00` magic bytes).

### Build Fails

Make sure you have:
- ✅ LDC2 D compiler installed
- ✅ dub package manager installed
- ✅ Android SDK tools available
- ✅ aapt and zipalign in PATH

## Additional Resources

- 📄 `/home/void/Documents/tools/devkit/README.md` - Project overview
- 📄 `/home/void/Documents/tools/devkit/DEVVM_DEMO.md` - Virtual Machine guide
- 📄 `/home/void/Documents/tools/devkit/STATUS.md` - Detailed status report
- 📄 `/home/void/Documents/tools/devkit/API.md` - Android API reference
- 🔗 `devkit help` - Built-in help command

## Command Aliases

These commands work:
```bash
devkit new         # Create project
devkit build       # Build APK
devkit clean       # Clean artifacts
devkit deploy      # Install on device
devkit vm          # Start virtual machine
devkit help        # Show help
devkit version     # Show version
```

## Tips & Tricks

### Use DevVM for Testing
Always test in DevVM first:
```bash
devkit build
devkit vm
device:~$ install ./build/app-release.apk
device:~$ run
```

### Check APK Contents
```bash
unzip -l build/app-release.apk
```

### Verify Binary Manifest
```bash
hexdump -C build/app-release.apk | head -5
# Look for: 03 00 08 00
```

### Connect to Device
```bash
adb devices
adb shell
```

### Install on Device Without DevKit
```bash
adb install -r ./build/app-release.apk
```

## Getting Help

Inside DevKit:
```bash
devkit help
```

Inside DevVM:
```bash
device:~$ help
```

For specific command help:
```bash
devkit new --help
devkit build --help
devkit deploy --help
```

## Next Steps

1. ✅ **Learn D Language** - Quick to pick up if you know C/C++
2. ✅ **Create Your First App** - Use the calculator example above
3. ✅ **Test in DevVM** - No device needed for testing
4. ✅ **Deploy to Device** - Once you have a compatible device

## Summary

DevKit provides a complete, streamlined workflow for building Android CLI applications in D:

- 📦 Project creation with full metadata collection
- 🔨 Automated 7-step APK build pipeline
- ✅ Binary manifest verification
- 🧪 Virtual machine testing without emulator overhead
- 📱 Device deployment support
- 📚 Complete CLI interface

Enjoy building Android apps in D! 🚀
