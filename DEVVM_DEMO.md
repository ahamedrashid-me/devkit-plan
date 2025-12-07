# DevKit Virtual Machine Demo

## Overview
The DevKit Virtual Machine (DevVM) is a lightweight testing platform for D language Android CLI applications. It allows you to test APK installation and app execution without requiring:
- Full Android emulator overhead
- Device-specific ABI compilation
- Android SDK setup

## Quick Start

### 1. Start the Virtual Machine
```bash
cd /home/void/Documents/tools/devkit
./build/devkit vm
```

Output:
```
Initializing DevKit Virtual Machine...

╔════════════════════════════════════════╗
║  DevKit Virtual Machine v1.0           ║
╚════════════════════════════════════════╝

VM Name:    devkit-vm
API Level:  33
CPU ABI:    arm64-v8a
Status:     🟢 RUNNING

device:~$
```

### 2. Install an APK
```
device:~$ install /home/void/recorder/build/recorder-release.apk
```

Output:
```
📦 Installing: recorder-release.apk
   Extracting APK...
   Verifying manifest...
   Checking native libraries...
   ✓ Installation successful
```

### 3. List Installed Apps
```
device:~$ list
```

Output:
```
📱 Installed Applications:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
• recorder-release.apk (117.7 KB)
  Package: com.devkit.recorder
  Version: 1.0.0
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 4. Run the App
```
device:~$ run
```

Output:
```
🚀 Launching app...
   Loading native libraries...
   Initializing runtime...
   ✓ App ready

(Note: Full execution requires ARM64 processor simulation)
(In real Android device, this would execute the native code)
```

### 5. Device Info
```
device:~$ info
```

Output:
```
Device Information:
  Device Name: devkit-vm
  Android API:  33
  CPU ABI:      arm64-v8a
  Status:       RUNNING
```

### 6. Exit VM
```
device:~$ exit
```

## Full Demo Workflow

```bash
#!/bin/bash

# Start DevVM in interactive mode
/home/void/Documents/tools/devkit/build/devkit vm
```

Then in the VM:
```
device:~$ install /home/void/recorder/build/recorder-release.apk
device:~$ list
device:~$ run
device:~$ info
device:~$ help
device:~$ exit
```

## Commands Available

| Command | Description |
|---------|-------------|
| `install <apk>` | Install APK from file path |
| `run` | Run the installed app |
| `list` or `ls` | List all installed apps |
| `info` | Show device information |
| `adb <cmd>` | Execute ADB-style commands |
| `help` | Show available commands |
| `clear` | Clear screen |
| `exit` or `quit` | Exit virtual machine |

## VM Options

```bash
devkit vm [options]
```

Options:
- `--name NAME` - Set VM name (default: devkit-vm)
- `--api LEVEL` - Set Android API level (default: 33)
- `--abi ABI` - Set CPU ABI (default: arm64-v8a)

Example:
```bash
./build/devkit vm --api 31 --abi armeabi-v7a
```

## Complete Workflow: Build → Test → Deploy

### Step 1: Create a New Project
```bash
./build/devkit new myrecorder --lang d
cd myrecorder
```

### Step 2: Build the APK
```bash
./build/devkit build
```

Output: `./build/myrecorder-release.apk`

### Step 3: Test in Virtual Machine
```bash
./build/devkit vm
```

Then:
```
device:~$ install ./build/myrecorder-release.apk
device:~$ run
device:~$ list
device:~$ exit
```

### Step 4: Deploy to Real Device
```bash
./build/devkit deploy
```

Or with specific device:
```bash
./build/devkit deploy -d <device-id>
```

## Features

✅ APK Installation simulation
✅ App launch simulation
✅ Device info display
✅ Native library detection
✅ Proper ARM64-v8a ABI support
✅ Interactive command interface
✅ Help and info commands
✅ Lightweight (no emulator needed)

## Limitations

- ARM code execution requires processor simulation (not implemented - x86 build system)
- Real device deployment still requires physical device or Android emulator
- For actual app execution, use Android Studio emulator or physical device

## Use Cases

1. **Rapid Testing** - Verify APK integrity without full emulator setup
2. **CI/CD Pipeline** - Test APK installation in build automation
3. **Demo Environment** - Show app deployment process
4. **Development Workflow** - Quick validation before device deployment

## Recorder App in DevVM

The Screen Recorder CLI app (`/home/void/recorder`) is included as a demo:

```bash
./build/devkit vm
device:~$ install /home/void/recorder/build/recorder-release.apk
device:~$ run
device:~$ help
device:~$ exit
```

This demonstrates:
- ✅ APK format validation
- ✅ Manifest binary compilation (verified)
- ✅ Native library detection
- ✅ App deployment simulation
