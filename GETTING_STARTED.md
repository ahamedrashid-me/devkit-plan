# DevKit Getting Started Guide

## What is DevKit?

**DevKit** is an Android CLI/TUI SDK that lets you build native Android command-line and text-based user interface applications in **D language**.

No Android Studio. No bloated IDEs. Just your code, compiled directly to ARM.

## Features

- ✅ **D Language** — Write Android apps in modern D
- ✅ **CLI/TUI Focus** — Build command-line tools and terminal UIs
- ✅ **Minimal Setup** — Just D compiler + dub
- ✅ **Fast Compilation** — Direct to native code
- ✅ **Auto Scaffolding** — Interactive project setup
- ✅ **Android Integration** — JNI bindings for Android APIs
- ✅ **SuperCode Ready** — Will support SuperCode once stable

## Requirements

### Minimum

- **D Compiler**: DMD, LDC, or GDC (v2.100+)
- **Dub**: D's package manager
- **Android SDK**: API Level 21+
- **Android NDK**: r25+ (for native compilation)
- **Linux/macOS/Windows WSL** - DevKit runs on Unix-like systems

### Installation

#### Ubuntu/Debian

```bash
# Install D compiler and dub
sudo apt install ldc dub

# Verify installation
ldc2 --version
dub --version
```

#### macOS (Homebrew)

```bash
brew install ldc dub
```

#### Other Systems

See [dlang.org](https://dlang.org/download.html) for downloads.

## Quick Start

### 1. Install DevKit

```bash
cd /path/to/devkit
dub build
export PATH="$PATH:$(pwd)/build"
```

### 2. Create Your First App

```bash
devkit new MyApp --lang d
cd MyApp
```

### 3. Edit Your Code

Open `src/main.d`:

```d
import std.stdio;

void main(string[] args) {
    writeln("Hello from DevKit!");
    writeln("This is an Android CLI app written in D");
}
```

### 4. Build

```bash
devkit build
```

This generates an APK file ready for installation.

### 5. Deploy to Device

Connect an Android device with USB debugging enabled:

```bash
devkit deploy
```

The app will install and run on your device.

## Project Structure

When you create a new project with `devkit new`, you get:

```
MyApp/
├── src/
│   └── main.d          # Your application code
├── android/
│   └── AndroidManifest.xml  # Android configuration
├── dub.json            # D project configuration
├── build.sh            # Build script
└── build/              # Compiled output (created after build)
```

## Common Tasks

### Configure Permissions

Edit `android/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### Add Dependencies

Edit `dub.json` and add to `dependencies`:

```json
{
    "dependencies": {
        "mir-algorithm": "~>3.20.0",
        "vibe-d": "~>0.9.0"
    }
}
```

Then run:

```bash
dub fetch
devkit build
```

### Build for Release

```bash
devkit build -r
```

### Clean Build Artifacts

```bash
devkit clean
```

## D Language Basics

If you're new to D, here's a quick example:

```d
import std.stdio;
import std.string;
import std.conv;

void main(string[] args) {
    // Print output
    writeln("DevKit Android App");
    
    // Variables
    int count = 10;
    string name = "MyApp";
    double pi = 3.14159;
    
    // Conditionals
    if (count > 5) {
        writeln("Count is greater than 5");
    }
    
    // Loops
    foreach (i; 0..5) {
        writefln("Iteration %d", i);
    }
    
    // Functions
    int result = add(3, 4);
    writefln("3 + 4 = %d", result);
}

int add(int a, int b) {
    return a + b;
}
```

Learn more: [dlang.org](https://dlang.org/)

## Android APIs

DevKit provides D bindings for common Android functions. Example:

```d
import std.stdio;
import devkit.android.api;

void main() {
    // Check device model
    string model = AndroidAPI.getDeviceModel();
    writefln("Device: %s", model);
    
    // Check Android version
    string version_ = AndroidAPI.getAndroidVersion();
    writefln("Android: %s", version_);
    
    // Check network
    if (AndroidAPI.checkNetworkConnectivity()) {
        writeln("Device is connected to network");
    }
}
```

## Troubleshooting

### "dub: command not found"

Install the D compiler:

```bash
sudo apt install dub ldc
```

### "android-sdk not found"

Set the `ANDROID_SDK_ROOT` environment variable:

```bash
export ANDROID_SDK_ROOT=/path/to/android-sdk
```

### "No connected devices"

Ensure:
1. Device has USB debugging enabled (Settings → Developer Options)
2. Device is connected via USB
3. `adb` is installed: `sudo apt install android-tools-adb`

Test with: `adb devices`

### APK won't install

Check Android version compatibility in `android/AndroidManifest.xml`:

```xml
<uses-sdk
    android:minSdkVersion="21"
    android:targetSdkVersion="33" />
```

## Next Steps

- Explore examples in `/examples/`
- Read the [API Reference](../API.md)
- Join the community on Discord (coming soon)
- Contribute! See [CONTRIBUTING.md](../CONTRIBUTING.md)

## Support

- **Issues**: GitHub Issues
- **Discussions**: GitHub Discussions
- **Email**: devkit-support@example.com

---

**Happy hacking! 🚀**
