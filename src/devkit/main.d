module devkit.main;

import std.stdio;
import std.string;
import std.array;
import std.process;
import std.datetime;
import devkit.cli.commands;
import devkit.cli.parser;
import devkit.generator.project;
import devkit.generator.templates;
import devkit.compiler.builder;
import devkit.devvm;
// import devkit.hotreload;  // TODO: Fix module path resolution

int main(string[] args) {
    if (args.length < 2) {
        printUsage();
        return 1;
    }

    string command = args[1].toLower();

    try {
        switch (command) {
            case "new":
                if (args.length < 3) {
                    writeln("Usage: devkit new <project_name> [--lang d|supercode]");
                    return 1;
                }
                return handleNew(args);

            case "build":
                return handleBuild(args);

            case "clean":
                return handleClean(args);

            case "deploy":
                return handleDeploy(args);
            
            case "vm":
                return handleVM(args);

            case "version":
                writeln("DevKit v0.1.0");
                return 0;

            case "help":
            case "-h":
            case "--help":
                printHelp();
                return 0;

            default:
                writefln("Unknown command: %s", command);
                writeln("Use 'devkit help' for available commands");
                return 1;
        }
    } catch (Exception e) {
        writefln("Error: %s", e.msg);
        return 1;
    }
}

void printUsage() {
    writeln("DevKit — Android CLI/TUI SDK v0.1.0");
    writeln();
    writeln("Usage: devkit <command> [options]");
    writeln();
    writeln("Commands:");
    writeln("  new <name>          Create a new project");
    writeln("  build               Build APK");
    writeln("  clean               Remove build artifacts");
    writeln("  deploy              Install APK on device");
    writeln("  vm                  Start CLI Virtual Machine");
    writeln("  version             Show version");
    writeln("  help                Show this help");
    writeln();
    writeln("GUI Tools:");
    writeln("  python3 devkit-gui-vm.py     Start graphical Virtual Machine");
    writeln();
    writeln("Examples:");
    writeln("  devkit new myapp --lang d");
    writeln("  devkit build");
    writeln("  python3 devkit-gui-vm.py     # GUI VM for testing");
    writeln("  devkit deploy");
}

void printHelp() {
    writeln("DevKit — Android CLI/TUI SDK v0.1.0");
    writeln();
    writeln("DESCRIPTION:");
    writeln("  Build native Android CLI/TUI applications in D");
    writeln();
    writeln("COMMANDS:");
    writeln();
    writeln("  new <name> [options]");
    writeln("    Create a new DevKit project");
    writeln("    Options:");
    writeln("      --lang d          Use D language (default)");
    writeln("      --lang supercode  Use SuperCode language");
    writeln("      --package PKG     Package name (com.example.name)");
    writeln("      --version VER     App version (default: 1.0.0)");
    writeln();
    writeln("  build [options]");
    writeln("    Build APK from current project");
    writeln("    Options:");
    writeln("      -d, --debug       Debug build");
    writeln("      -r, --release     Release build (default)");
    writeln("      -o OUTPUT         Output file name");
    writeln();
    writeln("  clean");
    writeln("    Remove build artifacts");
    writeln();
    writeln("  deploy [options]");
    writeln("    Install APK on connected Android device");
    writeln("    Options:");
    writeln("      -d <device>       Target device");
    writeln();
    writeln("  vm [options]");
    writeln("    Start CLI Virtual Machine for testing");
    writeln("    Options:");
    writeln("      --name NAME       VM name (default: devkit-vm)");
    writeln("      --api LEVEL       Android API level (default: 33)");
    writeln("      --abi ABI         CPU ABI (default: arm64-v8a)");
    writeln();
    writeln("  version");
    writeln("    Show DevKit version");
    writeln();
    writeln("GUI TOOLS:");
    writeln();
    writeln("  devkit-gui-vm.py");
    writeln("    Graphical Virtual Machine with mobile UI");
    writeln("    Launch: python3 devkit-gui-vm.py");
    writeln("    Features:");
    writeln("      - Real GUI window (looks like Android phone)");
    writeln("      - APK installation and app launch");
    writeln("      - Interactive command input");
    writeln("      - Device controls (power, volume, rotation)");
    writeln("      - Status bar with device info");
    writeln("      - No physical device needed!");
    writeln();
    writeln("  See: GUI_VM_GUIDE.md for complete GUI VM documentation");
    writeln();
    writeln();
    writeln("EXAMPLES:");
    writeln("  devkit new HelloApp --lang d");
    writeln("  cd HelloApp");
    writeln("  devkit build");
    writeln("  python3 ../devkit-gui-vm.py     # Test in GUI VM!");
    writeln("  devkit deploy");
    writeln();
    writeln("WORKFLOW:");
    writeln("  1. Create project:   devkit new myapp --lang d");
    writeln("  2. Edit code:        nano myapp/src/main.d");
    writeln("  3. Build APK:        cd myapp && devkit build");
    writeln("  4. Test in GUI VM:   python3 devkit-gui-vm.py");
    writeln("  5. Deploy to device: devkit deploy");
    writeln();
    writeln("For more info, visit: https://github.com/devkit/devkit");
}

int handleNew(string[] args) {
    string projectName = args[2];
    string language = "d";
    string packageName = "";
    string version_ = "1.0.0";
    string minSdk = "21";
    string targetSdk = "33";
    string authorName = "";
    string authorEmail = "";
    string companyName = "";
    string description = "";
    string license = "MIT";
    bool interactive = true;

    // Parse command line arguments
    for (size_t i = 3; i < args.length; i++) {
        if (args[i] == "--lang" && i + 1 < args.length) {
            language = args[++i].toLower();
        } else if (args[i] == "--package" && i + 1 < args.length) {
            packageName = args[++i];
        } else if (args[i] == "--version" && i + 1 < args.length) {
            version_ = args[++i];
        } else if (args[i] == "--author" && i + 1 < args.length) {
            authorName = args[++i];
        } else if (args[i] == "--company" && i + 1 < args.length) {
            companyName = args[++i];
        } else if (args[i] == "--min-sdk" && i + 1 < args.length) {
            minSdk = args[++i];
        } else if (args[i] == "--target-sdk" && i + 1 < args.length) {
            targetSdk = args[++i];
        } else if (args[i] == "--no-interactive") {
            interactive = false;
        }
    }

    // Interactive setup wizard
    if (interactive) {
        writeln("\n╔════════════════════════════════════════════╗");
        writeln("║   DevKit Project Setup Wizard v1.0         ║");
        writeln("╚════════════════════════════════════════════╝\n");
        
        writefln("Project: %s\n", projectName);
        
        // Language selection
        writeln("▸ Language:");
        writeln("  1) D Language (default, native Android CLI)");
        writeln("  2) SuperCode (experimental)");
        write("  Choice [1]: ");
        string langChoice = readln().strip();
        language = (langChoice == "2") ? "supercode" : "d";
        writefln("  ✓ Selected: %s\n", language);
        
        // Package name
        writef("▸ Package name [com.%s.%s]: ", 
            companyName.empty ? "example" : companyName.toLower(),
            projectName.toLower());
        string pkgInput = readln().strip();
        if (!pkgInput.empty) {
            packageName = pkgInput;
        } else if (packageName.empty) {
            packageName = "com." ~ (companyName.empty ? "example" : companyName.toLower()) 
                        ~ "." ~ projectName.toLower();
        }
        writefln("  ✓ %s\n", packageName);
        
        // Description
        writef("▸ App description: ");
        string descInput = readln().strip();
        if (!descInput.empty) {
            description = descInput;
        } else {
            description = projectName ~ " - DevKit CLI Application";
        }
        writefln("  ✓ %s\n", description);
        
        // Author information
        writef("▸ Author name: ");
        string authInput = readln().strip();
        if (!authInput.empty) {
            authorName = authInput;
        }
        if (!authorName.empty) writefln("  ✓ %s\n", authorName);
        
        writef("▸ Author email: ");
        string emailInput = readln().strip();
        if (!emailInput.empty) {
            authorEmail = emailInput;
        }
        if (!authorEmail.empty) writefln("  ✓ %s\n", authorEmail);
        
        // Company/Organization
        writef("▸ Company/Organization [optional]: ");
        string compInput = readln().strip();
        if (!compInput.empty) {
            companyName = compInput;
        }
        if (!companyName.empty) writefln("  ✓ %s\n", companyName);
        
        // Version info
        writef("▸ App version [1.0.0]: ");
        string verInput = readln().strip();
        version_ = verInput.empty ? "1.0.0" : verInput;
        writefln("  ✓ %s\n", version_);
        
        // License
        writeln("▸ License:");
        writeln("  1) MIT (default, permissive)");
        writeln("  2) Apache 2.0 (permissive)");
        writeln("  3) GPL 3.0 (copyleft)");
        writeln("  4) Proprietary");
        write("  Choice [1]: ");
        string licenseChoice = readln().strip();
        switch (licenseChoice) {
            case "2": license = "Apache-2.0"; break;
            case "3": license = "GPL-3.0"; break;
            case "4": license = "Proprietary"; break;
            default: license = "MIT";
        }
        writefln("  ✓ %s\n", license);
        
        // SDK configuration
        writef("▸ Minimum SDK level [21]: ");
        string minInput = readln().strip();
        minSdk = minInput.empty ? "21" : minInput;
        writefln("  ✓ %s\n", minSdk);
        
        writef("▸ Target SDK level [33]: ");
        string targetInput = readln().strip();
        targetSdk = targetInput.empty ? "33" : targetInput;
        writefln("  ✓ %s\n", targetSdk);
        
        writeln("╔════════════════════════════════════════════╗");
        writeln("║ Project configuration complete!            ║");
        writeln("╚════════════════════════════════════════════╝\n");
    }

    if (language != "d" && language != "supercode") {
        writefln("Error: Unsupported language '%s'. Use: d, supercode", language);
        return 1;
    }

    writefln("Creating new %s project: %s", language, projectName);
    ProjectGenerator generator = new ProjectGenerator(projectName, language, packageName, version_, 
                                                     authorName, authorEmail, companyName, 
                                                     description, license, minSdk, targetSdk);
    generator.setMinSdk(minSdk);
    generator.setTargetSdk(targetSdk);
    
    if (generator.generate()) {
        writefln("✓ Project created at: ./%s", projectName);
        writeln("Next steps:");
        writefln("  cd %s", projectName);
        writeln("  devkit build");
        writeln("  devkit deploy");
        return 0;
    } else {
        writeln("✗ Failed to generate project");
        return 1;
    }
}

int handleBuild(string[] args) {
    bool debug_ = false;
    string output = "";
    string appName = "";
    string packageName = "";

    for (size_t i = 2; i < args.length; i++) {
        if (args[i] == "-d" || args[i] == "--debug") {
            debug_ = true;
        } else if (args[i] == "-o" && i + 1 < args.length) {
            output = args[++i];
        } else if (args[i] == "--app-name" && i + 1 < args.length) {
            appName = args[++i];
        } else if (args[i] == "--package" && i + 1 < args.length) {
            packageName = args[++i];
        }
    }

    writeln("Building APK...");
    ProjectCompiler compiler = new ProjectCompiler(debug_);
    
    if (compiler.buildAPK(appName, packageName)) {
        writeln("✓ APK built successfully");
        return 0;
    } else {
        writeln("✗ Build failed");
        return 1;
    }
}

int handleClean(string[] args) {
    writeln("Cleaning build artifacts...");
    ProjectCompiler compiler = new ProjectCompiler(false);
    
    if (compiler.clean()) {
        writeln("✓ Clean complete");
        return 0;
    } else {
        writeln("✗ Clean failed");
        return 1;
    }
}

int handleDeploy(string[] args) {
    string device = "";

    for (size_t i = 2; i < args.length; i++) {
        if (args[i] == "-d" && i + 1 < args.length) {
            device = args[++i];
        }
    }

    writeln("Deploying APK to device...");
    
    string adbCmd = "adb";
    if (device.length) {
        adbCmd ~= " -s " ~ device;
    }
    adbCmd ~= " install -r app.apk";

    auto result = executeShell(adbCmd);
    if (result.status == 0) {
        writeln("✓ APK installed successfully");
        return 0;
    } else {
        writeln("✗ Installation failed");
        writeln("Make sure adb is installed and device is connected");
        return 1;
    }
}

int handleVM(string[] args) {
    string vmName = "devkit-vm";
    string apiLevel = "33";
    string cpuAbi = "arm64-v8a";
    
    for (size_t i = 2; i < args.length; i++) {
        if (args[i] == "--name" && i + 1 < args.length) {
            vmName = args[++i];
        } else if (args[i] == "--api" && i + 1 < args.length) {
            apiLevel = args[++i];
        } else if (args[i] == "--abi" && i + 1 < args.length) {
            cpuAbi = args[++i];
        }
    }
    
    writeln("Initializing DevKit Virtual Machine...");
    DevVM vm = new DevVM(vmName, apiLevel, cpuAbi);
    vm.start();
    
    return 0;
}
