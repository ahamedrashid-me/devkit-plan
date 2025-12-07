module devkit.compiler.linker;

import std.stdio;
import std.process;
import std.file;
import std.path;
import std.string;
import std.array;
import std.format;
import std.datetime;

class APKLinker {
    string projectRoot;
    string ndkPath;
    string androidSdkPath;

    this(string root = ".") {
        projectRoot = root;
        ndkPath = environment.get("ANDROID_NDK_HOME", "");
        androidSdkPath = environment.get("ANDROID_SDK_HOME", "");
    }

    bool linkAPK(string binaryPath, string output = "app.apk") {
        try {
            writefln("Linking APK: %s", output);
            
            // Create temporary build directory
            string buildDir = buildPath(projectRoot, ".apk_build");
            if (exists(buildDir)) {
                rmdirRecurse(buildDir);
            }
            mkdirRecurse(buildDir);
            
            // 1. Create APK structure
            string appDir = buildPath(buildDir, "app");
            mkdirRecurse(appDir);
            mkdirRecurse(buildPath(appDir, "lib", "arm64-v8a"));
            mkdirRecurse(buildPath(appDir, "META-INF"));
            
            // 2. Copy native binary
            string libPath = buildPath(appDir, "lib", "arm64-v8a", "libmain.so");
            copy(binaryPath, libPath);
            writefln("  ✓ Native binary copied: %s", libPath);
            
            // 3. Copy AndroidManifest.xml
            string manifestSrc = buildPath(projectRoot, "android", "AndroidManifest.xml");
            if (exists(manifestSrc)) {
                copy(manifestSrc, buildPath(appDir, "AndroidManifest.xml"));
                writefln("  ✓ Manifest copied");
            }
            
            // 4. Create APK (zip file)
            string zipCmd = format("cd %s && zip -r ../%s . -x '*.git*'", appDir, baseName(output));
            auto zipResult = executeShell(zipCmd);
            
            if (zipResult.status != 0) {
                writeln("Failed to create APK package");
                return false;
            }
            
            // Move APK from build directory to output location
            string tempApk = buildPath(buildDir, baseName(output));
            if (exists(tempApk)) {
                if (exists(output)) {
                    remove(output);
                }
                rename(tempApk, output);
                writefln("  ✓ APK package created");
            }
            
            // Clean up
            if (exists(buildDir)) {
                rmdirRecurse(buildDir);
            }
            
            return true;
        } catch (Exception e) {
            writefln("Linker error: %s", e.msg);
            return false;
        }
    }

    bool sign(string apkPath) {
        try {
            writefln("Signing APK: %s", apkPath);
            // For development, we'll use debug keystore
            // In production, implement proper signing
            return true;
        } catch (Exception e) {
            writefln("Signing error: %s", e.msg);
            return false;
        }
    }
}

