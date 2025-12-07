# DevKit API Reference

## Module Structure

```
devkit/
├── cli/          - Command-line interface
├── compiler/     - Build system
├── generator/    - Project scaffolding
└── android/      - Android API bindings
```

## CLI Commands

### devkit new

Create a new DevKit project.

**Usage:**
```bash
devkit new <name> [options]
```

**Options:**
- `--lang d` (default) — Use D language
- `--lang supercode` — Use SuperCode language
- `--package PKG` — Override package name
- `--version VER` — Set app version (default: 1.0.0)

**Example:**
```bash
devkit new FileManager --lang d --package com.example.fileman
```

### devkit build

Compile the current project and generate APK.

**Usage:**
```bash
devkit build [options]
```

**Options:**
- `-d, --debug` — Debug build (includes symbols)
- `-r, --release` — Release build (optimized)
- `-o FILE` — Output APK filename

**Example:**
```bash
devkit build -r -o myapp-release.apk
```

### devkit deploy

Install APK on connected Android device.

**Usage:**
```bash
devkit deploy [options]
```

**Options:**
- `-d DEVICE` — Target specific device (by serial)

**Example:**
```bash
devkit deploy
devkit deploy -d emulator-5554
```

### devkit clean

Remove all build artifacts.

**Usage:**
```bash
devkit clean
```

## Android API

### AndroidAPI

High-level wrapper for common Android operations.

#### Device Information

```d
import devkit.android.api;

// Get device model
string model = AndroidAPI.getDeviceModel();

// Get Android version
string version_ = AndroidAPI.getAndroidVersion();
```

#### File Operations

```d
// Read file
bool success = AndroidAPI.readFile("/path/to/file", data);

// Write file
success = AndroidAPI.writeFile("/path/to/file", data);
```

#### Permissions

```d
// Check if permission is granted
if (AndroidAPI.hasPermission("android.permission.INTERNET")) {
    writeln("Internet permission granted");
}

// Request permission from user
if (AndroidAPI.requestPermission("android.permission.INTERNET")) {
    writeln("Permission granted");
}
```

#### Network

```d
// Check network connectivity
if (AndroidAPI.checkNetworkConnectivity()) {
    writeln("Connected to network");
}
```

## Standard D Library

DevKit includes full access to the D standard library:

```d
import std.stdio;       // I/O
import std.string;      // String operations
import std.array;       // Array functions
import std.format;      // String formatting
import std.file;        // File operations
import std.path;        // Path manipulation
import std.conv;        // Type conversion
import std.algorithm;   // Algorithms
import std.range;       // Range operations
```

### Common Functions

#### Output

```d
import std.stdio;

writeln("Message");           // Print with newline
write("No newline");          // Print without newline
writef("Format %d", 42);      // Formatted print
writefln("Formatted %s", "text");
```

#### String Operations

```d
import std.string;
import std.array;

string s = "hello";
string upper = s.toUpper();
string lower = s.toLower();

auto parts = s.split(" ");
string joined = parts.join(", ");
```

#### File Operations

```d
import std.file;

// Read entire file
string content = readText("file.txt");

// Write file
write("file.txt", "content");

// Check if exists
if (exists("file.txt")) { }

// List directory
foreach (entry; dirEntries(".", SpanMode.shallow)) {
    writeln(entry.name);
}
```

#### Conversion

```d
import std.conv;

int num = to!int("42");
string text = to!string(42);
double d = to!double("3.14");
```

## Project Configuration (dub.json)

```json
{
    "name": "myapp",
    "description": "My Android CLI app",
    "authors": ["Your Name"],
    "version": "0.1.0",
    "license": "MIT",
    "targetType": "executable",
    "mainSourceFile": "src/main.d",
    "dependencies": {
        "mir-algorithm": "~>3.20.0"
    },
    "dflags": ["-O2"]
}
```

## Android Manifest (AndroidManifest.xml)

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.myapp">

    <uses-sdk
        android:minSdkVersion="21"
        android:targetSdkVersion="33" />

    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />

    <application
        android:label="My App"
        android:icon="@mipmap/ic_launcher">
        
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

    </application>

</manifest>
```

## Advanced Topics

### Building from Command Line

```bash
dub build -c release -brelease
```

### Using External Libraries

Edit `dub.json`:

```json
{
    "dependencies": {
        "vibe-d": "~>0.9.0",
        "openssl": "~>3.0.0"
    }
}
```

Install and link:

```bash
dub fetch
dub build
```

### JNI Bindings

Advanced: Create custom JNI bindings in `src/android/jni.d`:

```d
module devkit.android.jni;

extern(C) {
    // JNI function declarations
    alias void* JNIEnv;
    alias void* jobject;
    // ...
}

class CustomJNI {
    // Custom JNI wrappers
}
```

## Common Patterns

### Command-Line Argument Processing

```d
void main(string[] args) {
    if (args.length < 2) {
        writeln("Usage: app <command>");
        return;
    }

    string command = args[1];
    
    switch (command) {
        case "list":
            // ...
            break;
        case "help":
            writeln("Help text");
            break;
        default:
            writefln("Unknown command: %s", command);
    }
}
```

### Reading User Input

```d
import std.stdio;
import std.string;

write("Enter your name: ");
string name = readln().strip();
writefln("Hello, %s!", name);
```

### File Processing

```d
import std.file;
import std.string;

void processFile(string filename) {
    string content = readText(filename);
    
    foreach (line; content.split("\n")) {
        writeln(line);
    }
}
```

## Troubleshooting

### "import not found"

Ensure the module is imported:
```d
import std.stdio;
import devkit.android.api;
```

### "undefined reference"

Make sure all functions are in the correct module and exported.

### Type mismatch errors

D is statically typed. Ensure types match:
```d
int x = 42;
int y = x + 1;  // ✓
string s = x;   // ✗ use to!string(x) instead
```

## Resources

- **D Language**: https://dlang.org/
- **Dub Package Manager**: https://code.dlang.org/
- **Android SDK**: https://developer.android.com/
- **DevKit GitHub**: https://github.com/devkit/devkit

---

**Happy coding!** 🎯
