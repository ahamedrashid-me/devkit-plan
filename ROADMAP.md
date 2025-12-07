# DevKit Roadmap

## Current Status: **v0.1.0 - Beta**

DevKit is in active development. Current release focuses on D language support with a functional CLI/TUI foundation.

---

## ✅ Completed (v0.1.0)

- [x] D language support
- [x] Project scaffolding (`devkit new`)
- [x] Basic build system (`devkit build`)
- [x] APK generation foundation
- [x] CLI interface
- [x] Android manifest generation
- [x] Basic Android API bindings (JNI stubs)
- [x] Documentation and examples
- [x] Contributing guidelines

## 🔄 In Progress

- [x] Enhanced Android API coverage (v0.1.1)
- [ ] Device deployment via ADB integration
- [ ] Performance optimization
- [ ] Test suite

## 📋 Planned (v0.2.0)

### Android API Expansion

- [x] **File I/O**: Full file system access (read, write, delete)
- [x] **Sensors**: GPS, accelerometer, gyroscope access
- [x] **Camera & Microphone**: Media capture APIs
- [x] **Networking**: Socket, HTTP client integration
- [x] **Storage**: SharedPreferences, database access
- [x] **Telephony**: SMS, call logs, contacts

### Build System

- [ ] Automatic NDK detection
- [ ] Multi-architecture builds (ARM, ARM64, x86)
- [ ] ProGuard/R8 support
- [ ] Code optimization passes
- [ ] Incremental builds

### Developer Experience

- [ ] Better error messages
- [ ] Build progress indicators
- [ ] Debugging support (gdb integration)
- [ ] Profiling tools
- [ ] Plugin system for custom commands

### Documentation

- [ ] Video tutorials
- [ ] Interactive tutorials
- [ ] Architecture guide
- [ ] Performance tuning guide
- [ ] Security best practices

## 📋 Planned (v0.3.0)

### SuperCode Language Support

When SuperCode reaches stable release (v1.0.0):

- [ ] SuperCode compiler integration
- [ ] SuperCode → D transpiler
- [ ] SuperCode template system
- [ ] Mixed D/SuperCode projects
- [ ] SuperCode standard library bindings

### GUI Framework (Optional)

- [ ] Optional lightweight GUI toolkit
- [ ] Material Design components
- [ ] Layout system
- [ ] Event handling

### Package Management

- [ ] Central package repository
- [ ] Dependency resolution
- [ ] Version management
- [ ] Security verification

## 🚀 Long-term Vision (v1.0.0+)

### Cross-Platform Support

- [ ] iOS support (via D/ObjectiveC bridge)
- [ ] Windows Phone support (if applicable)
- [ ] Desktop targets (Linux, macOS, Windows)
- [ ] Web deployment (via WebAssembly)

### Cloud Integration

- [ ] Cloud build pipeline
- [ ] Remote compilation
- [ ] Binary distribution service
- [ ] CI/CD templates

### Community

- [ ] Plugin ecosystem
- [ ] Community templates
- [ ] Package marketplace
- [ ] Developer community tools

### Performance & Optimization

- [ ] LLVM optimization integration
- [ ] Binary size reduction
- [ ] Memory profiling
- [ ] Native performance tuning

---

## Release Timeline

```
v0.1.0 (Current)  ━━━ Dec 2025
  D language, basic CLI, scaffolding

v0.2.0           ━━━ Q1 2026
  Android API expansion, build improvements

v0.3.0           ━━━ Q2 2026
  SuperCode support (pending SuperCode v1.0)

v1.0.0 (Stable)  ━━━ Q4 2026
  Production-ready with full feature set
```

---

## Priorities

### High Priority
1. **Android API Coverage** — Essential APIs for practical apps
2. **Build Reliability** — Robust compilation and signing
3. **Documentation** — Clear guides and examples
4. **Testing** — Unit tests and integration tests

### Medium Priority
1. Performance optimization
2. Development tools (debugger, profiler)
3. Plugin system
4. GUI framework

### Lower Priority
1. Cross-platform support
2. Cloud integration
3. Commercial services

---

## Contribution Areas

We need help in:

1. **Android API Bindings** — JNI wrappers for Android APIs
2. **Build System** — APK packaging, signing, optimization
3. **Documentation** — Tutorials, guides, API docs
4. **Testing** — Unit tests, integration tests, CI/CD
5. **Examples** — Sample projects demonstrating features
6. **Platform Support** — Expanding to other platforms

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to get involved!

---

## Feedback

Have ideas? Found a bug? Want to contribute?

- **Issues**: GitHub Issues
- **Discussions**: GitHub Discussions
- **Email**: feedback@devkit.dev

---

## Version Policy

- **Semantic Versioning**: MAJOR.MINOR.PATCH
- **Stability**: v0.x = unstable, v1.0+ = stable
- **API Compatibility**: Best effort within minor versions
- **Deprecation**: Features deprecated with warning for 2 releases before removal

---

**Last Updated**: December 2025
**Next Review**: March 2026
