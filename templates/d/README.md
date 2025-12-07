# DevKit D Language Templates

This directory contains project templates for DevKit D applications.

## Available Templates

### basic
A minimal "Hello World" D CLI application.

```bash
devkit new myapp --lang d
```

### filemanager
A simple file browsing utility demonstrating file I/O.

### calculator
A command-line calculator showing argument parsing.

## Creating Custom Templates

To add a new template:
1. Create a `.template` file in this directory
2. Use `${VARIABLE_NAME}` for template substitution
3. Register in `TemplateManager`

## Planned: SuperCode Support

When SuperCode reaches stable release, template support will be added in `/templates/supercode/`.
