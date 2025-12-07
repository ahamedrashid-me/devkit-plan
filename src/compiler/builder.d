module devkit.compiler.builder;

import std.stdio;
import std.process;
import std.file;
import std.path;
import std.string;
import std.array;
import devkit.compiler.linker;
import devkit.compiler.apkbuilder;

class ProjectCompiler {
    bool debug_;
    string projectRoot;
    string projectName;

    this(bool debug_ = false) {
        this.debug_ = debug_;
        projectRoot = ".";
        
        // Get the absolute path and extract the last directory name
        string absPath = absolutePath(projectRoot);
        string name = baseName(absPath);
        
        // If baseName returns "." it means we're at root, use last path segment
        if (name.empty || name == ".") {
            // Split the path and get the last non-empty segment
            string[] parts = absPath.split(dirSeparator[0]);
            foreach_reverse (part; parts) {
                if (!part.empty) {
                    projectName = part;
                    break;
                }
            }
        } else {
            projectName = name;
        }
    }

    bool build(string output = "") {
        try {
            writeln("Compiling D code...");
            
            // Check if dub.json exists
            if (!exists(buildPath(projectRoot, "dub.json"))) {
                writeln("Error: dub.json not found. Are you in a DevKit project?");
                return false;
            }

            // Build with dub (try without config first)
            auto result = executeShell("dub build");
            
            if (result.status != 0) {
                writeln("Compilation failed");
                writeln(result.output);
                return false;
            }

            writeln("✓ Compilation successful");

            // Link APK from compiled binary
            writeln("Linking APK...");
            string binaryName = projectName;
            string binaryPath = buildPath(projectRoot, binaryName);
            
            // Check if binary exists
            if (!exists(binaryPath)) {
                writefln("Error: Compiled binary not found at %s", binaryPath);
                return false;
            }

            string apkName = output.length ? output : "app.apk";
            APKLinker linker = new APKLinker(projectRoot);
            
            if (linker.linkAPK(binaryPath, apkName)) {
                writefln("✓ APK created successfully: %s", apkName);
                return true;
            } else {
                writeln("✗ APK linking failed");
                return false;
            }
        } catch (Exception e) {
            writefln("Build error: %s", e.msg);
            return false;
        }
    }

    bool clean() {
        try {
            auto result = executeShell("dub clean");
            if (result.status == 0) {
                return true;
            }
            return false;
        } catch (Exception e) {
            writefln("Clean error: %s", e.msg);
            return false;
        }
    }

    bool buildAPK(string appName = "", string packageName = "") {
        try {
            string finalAppName = appName.length ? appName : projectName;
            
            // If finalAppName is still "." use the directory name
            if (finalAppName == "." || finalAppName.empty) {
                string absPath = absolutePath(projectRoot);
                string[] parts = absPath.split(dirSeparator[0]);
                foreach_reverse (part; parts) {
                    if (!part.empty && part != ".") {
                        finalAppName = part;
                        break;
                    }
                }
            }
            
            string finalPackageName = packageName.length ? packageName : "com.devkit." ~ finalAppName.toLower();

            APKBuilder apkBuilder = new APKBuilder(projectRoot, finalAppName, finalPackageName);
            apkBuilder.printInfo();
            
            return apkBuilder.build(debug_) == 0;
        } catch (Exception e) {
            writefln("APK build error: %s", e.msg);
            return false;
        }
    }
}
