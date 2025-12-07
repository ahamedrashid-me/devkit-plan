# Contributing to DevKit

We welcome contributions! Here's how you can help:

## Development Setup

```bash
git clone https://github.com/devkit/devkit.git
cd devkit
dub build
```

## Areas for Contribution

### 1. Android API Bindings
Help expand JNI bindings for Android APIs:
- Sensors (GPS, accelerometer, gyroscope)
- Camera and microphone
- Networking
- Database access
- System properties

**Files**: `src/android/`

### 2. Build System
Improve compilation pipeline:
- APK packaging
- Code signing
- Optimization passes
- Cross-compilation support

**Files**: `src/compiler/`

### 3. Templates
Create project templates for common use cases:
- Network utilities
- File management tools
- System monitoring
- Data processing

**Files**: `templates/d/`

### 4. Documentation
- API documentation
- Tutorial guides
- Example projects
- Architecture docs

**Files**: `docs/`, `README.md`, examples

### 5. SuperCode Integration
Prepare DevKit for SuperCode language support:
- Language bindings
- Compiler integration
- Template system updates

**Planned for**: When SuperCode reaches v1.0.0

## Pull Request Process

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make your changes
4. Test thoroughly: `dub test`
5. Commit with clear messages
6. Push to your fork
7. Create a Pull Request with description

## Code Style

- Use D conventions (camelCase for functions/variables)
- Document public APIs with comments
- Keep functions focused and small
- Write unit tests for new functionality

## Reporting Issues

- Use GitHub Issues for bug reports
- Include D compiler version, OS, and steps to reproduce
- For security issues, please email privately

## License

By contributing, you agree that your code will be licensed under the MIT License.

---

Thank you for contributing to DevKit!
