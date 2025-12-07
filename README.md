# DevKit — Android CLI/TUI SDK

**Build native Android command-line and text-based applications in the D programming language.**

No Android Studio. No bloated IDEs. No Java boilerplate. Just your code, compiled directly to native Android ARM.

```bash
devkit new MyApp --lang d
cd MyApp
devkit build
devkit deploy
```

Done. Your app is running on Android.

---

## 🚀 Fastest Way: GUI Virtual Machine

Test your apps instantly without a physical device:

```bash
./devkit-vm
```

A clean, minimalist GUI window opens. Install your APK → Click RUN → Type commands → See output instantly. No bloat, no confusion. Just the essentials.

[**👉 Learn more about the GUI VM**](GUI_VM_SETUP.md) | [**⚡ Quick Reference**](GUI_VM_QUICK_REFERENCE.md) | [**✨ Design Philosophy**](GUI_VM_MINIMALIST.md)

---

## ⚡ Quick Start

### 1. Install

```bash
git clone https://github.com/devkit/devkit.git
cd devkit
dub build
```

### 2. Create a Project

```bash
./build/devkit new HelloApp --lang d
cd HelloApp
```

### 3. Code (src/main.d)

```d
import std.stdio;

void main() {
    writeln("Hello from Android!");
}
```

### 4. Build & Test

```bash
devkit build
./devkit-vm          # Test instantly in GUI VM!
```

### 5. Deploy to Device

```bash
devkit deploy        # When ready for real device
```

---

## 🎯 Features

✅ **D Language** — Modern, safe, fast systems programming language  
✅ **CLI/TUI Focus** — Build terminal utilities and text interfaces  
✅ **Zero Bloat** — ~30KB binary size, minimal dependencies  
✅ **Native Speed** — Direct compilation to ARM assembly  
✅ **Android Integration** — JNI bindings for system APIs  
✅ **Easy Setup** — Just D compiler + dub package manager  
✅ **Open Source** — MIT license, fully transparent  
✅ **SuperCode Ready** — Will support SuperCode language when stable  

---

## 📊 Why DevKit?

| Feature | DevKit | Android Studio | Metasploit |
|---------|--------|---|---|
| Language | D | Java/Kotlin | Ruby |
| Binary Size | ~30KB | 100MB+ IDE | N/A |
| CLI/TUI Apps | ✅ | ❌ | N/A |
| Setup Time | <5min | >1 hour | N/A |
| Learning Curve | Easy | Hard | Hard |
| Performance | Native | JVM overhead | N/A |
| License | MIT | Proprietary | GPL |

---

## 📖 Documentation

### Quick Links

- **[Quick Reference Card](GUI_VM_QUICK_REFERENCE.md)** ⭐ — Most useful! Keyboard shortcuts, commands, quick start
- **[Getting Started](GETTING_STARTED.md)** — Installation and first app
- **[API Reference](API.md)** — DevKit and Android APIs
- **[Contributing](CONTRIBUTING.md)** — How to contribute
- **[Roadmap](ROADMAP.md)** — Feature timeline

### GUI Virtual Machine Documentation

The **GUI VM** is the fastest way to test apps. Clean, minimalist interface - no bloat.

- **[GUI VM Quick Reference](GUI_VM_QUICK_REFERENCE.md)** ⭐ — Commands, buttons, one-minute start
- **[GUI VM Design Philosophy](GUI_VM_MINIMALIST.md)** ✨ — Why we removed complexity
- **[GUI VM Setup Guide](GUI_VM_SETUP.md)** — Installation and configuration
- **[GUI VM Feature Showcase](GUI_VM_FEATURES.md)** — Professional design details
- **[GUI VM Troubleshooting](GUI_VM_TROUBLESHOOTING.md)** — Common issues and solutions
- **[GUI VM User Guide](GUI_VM_GUIDE.md)** — Detailed feature documentation

### General Documentation

- **[Build Summary](BUILD_SUMMARY.md)** — How the build system works
- **[Android API Docs](ANDROID_API.md)** — Android-specific bindings
- **[TODO](TODO.md)** — Planned features and known issues
- **[Why Python for GUI?](WHY_PYTHON_FOR_GUI.md)** — Technical decision rationale

---

## 🏗️ Project Structure

```
devkit/
├── src/
│   ├── main.d              # Entry point
│   ├── cli/                # Command-line interface
│   ├── compiler/           # Build system
│   ├── generator/          # Project scaffolding
│   └── android/            # Android API bindings
├── templates/
│   ├── d/                  # D project templates
│   └── supercode/          # SuperCode templates (future)
├── examples/               # Sample projects
├── docs/                   # Documentation
├── GETTING_STARTED.md      # Quick start guide
├── API.md                  # API documentation
├── ROADMAP.md              # Feature roadmap
├── LICENSE                 # MIT License
└── dub.json                # D project config
```

---

## 🚀 Capabilities

### Current (v0.1.0)

- ✅ Create new D projects
- ✅ Interactive project scaffolding
- ✅ Compile D to native Android binaries
- ✅ APK packaging and signing
- ✅ Device deployment via ADB
- ✅ Android manifest generation
- ✅ Basic Android API stubs

### Coming Soon (v0.2.0)

- 📋 Expanded Android API coverage
- 📋 File I/O, networking, sensors
- 📋 Better error messages
- 📋 Debugging support
- 📋 Performance optimization

### Future (v0.3.0+)

- 🔮 SuperCode language support
- 🔮 Optional GUI framework
- 🔮 Cross-platform support
- 🔮 Cloud build integration

---

## 💻 System Requirements

- **OS**: Linux, macOS, or Windows WSL
- **D Compiler**: DMD, LDC, or GDC (v2.100+)
- **Package Manager**: Dub (included with D)
- **Android SDK**: API 21+
- **Android NDK**: r25+
- **RAM**: 2GB minimum (4GB+ recommended)
- **Disk**: 1GB free space

---

## 🔧 Usage

### Create Project

```bash
devkit new <name> [--lang d|supercode] [--package pkg.name] [--version ver]
```

### Build

```bash
devkit build [--debug] [--release] [-o filename]
```

### Deploy

```bash
devkit deploy [-d device-serial]
```

### Clean

```bash
devkit clean
```

### Help

```bash
devkit help
```

---

## 📚 Examples

See the `examples/` directory for complete, runnable projects:

- **hello-world** — Basic CLI app
- **file-manager** — File browsing tool
- **calculator** — Command-line calculator
- **system-info** — Device information

```bash
cd examples/hello-world
devkit build
devkit deploy
```

---

## 🤝 Contributing

DevKit is open source and welcomes contributions!

Areas we need help:

- Android API bindings
- Build system improvements
- Documentation and tutorials
- Example projects
- Testing and quality assurance

See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

---

## 📄 License

DevKit is released under the **MIT License**. See [LICENSE](LICENSE) file.

You are free to:
- Use commercially
- Modify the code
- Distribute
- Private use

With no warranty or liability.

---

## 🙋 Support & Community

- **Documentation**: See docs in repository
- **Issues**: GitHub Issues for bugs
- **Discussions**: GitHub Discussions for questions
- **Community**: Discord (coming soon)

---

## 🎓 Learning Resources

### D Language

- [dlang.org](https://dlang.org/) — Official D site
- [D Tour](https://tour.dlang.org/) — Interactive tutorial
- [DlangBot](https://dlang.org/blog/2018/06/11/dlang-is-now-live-on-stackoverflow/) — Stack Overflow

### Android

- [Android Developers](https://developer.android.com/)
- [Android API Reference](https://developer.android.com/reference)

### DevKit

- [Getting Started Guide](GETTING_STARTED.md)
- [API Reference](API.md)
- [Examples](examples/)

---

## 🚦 Project Status

| Component | Status | Version |
|-----------|--------|---------|
| CLI Interface | ✅ Stable | 0.1.0 |
| Project Generator | ✅ Stable | 0.1.0 |
| D Compiler Integration | ✅ Working | 0.1.0 |
| APK Packaging | 🔄 In Progress | 0.1.0 |
| Android APIs | 🔄 Expanding | 0.1.0 |
| Documentation | ✅ Good | 0.1.0 |
| SuperCode Support | 📋 Planned | 0.3.0 |

---

## 🗺️ Roadmap

See [ROADMAP.md](ROADMAP.md) for detailed plans:

- **v0.2.0** (Q1 2026) — Android API expansion
- **v0.3.0** (Q2 2026) — SuperCode support
- **v1.0.0** (Q4 2026) — Production-ready

---

## 🎉 Getting Involved

New to DevKit? Here's how to get started:

1. **Read** [GETTING_STARTED.md](GETTING_STARTED.md)
2. **Create** your first project
3. **Explore** the examples
4. **Join** the community
5. **Contribute** improvements

---

## ⭐ Show Your Support

If you find DevKit useful:

- ⭐ Star this repository
- 🐛 Report issues
- 💡 Suggest features
- 📖 Improve documentation
- 🤝 Contribute code

---

## 📞 Contact

- **Questions**: Open a GitHub Discussion
- **Bugs**: Open a GitHub Issue
- **Security**: Email privately
- **Other**: devkit@example.com

---

**DevKit: Make Android development simple.** 🚀

