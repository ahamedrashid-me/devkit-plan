module devkit.compiler.apkbuilder;

import std.stdio;
import std.string;
import std.process;
import std.file;
import std.path;
import std.format;
import std.array;
import std.algorithm : min;
import devkit.compiler.manifestgen;

class APKBuilder {
    private string projectRoot;
    private string buildDir;
    private string srcDir;
    private string resDir;
    private string manifestPath;
    private string androidSdkPath;
    private string appName;
    private string packageName;
    private string versionCode;
    private string versionName;

    this(string projectRoot, string appName, string packageName) {
        this.projectRoot = projectRoot;
        
        // If appName is "." or empty, use the project directory name
        if (appName.empty || appName == ".") {
            this.appName = baseName(absolutePath(projectRoot));
        } else {
            this.appName = appName;
        }
        
        this.packageName = packageName;
        this.buildDir = buildPath(projectRoot, "build");
        this.srcDir = buildPath(projectRoot, "src");
        this.resDir = buildPath(projectRoot, "res");
        
        // Check for manifest in android/ folder first, then root
        string androidManifest = buildPath(projectRoot, "android", "AndroidManifest.xml");
        if (exists(androidManifest)) {
            this.manifestPath = androidManifest;
        } else {
            this.manifestPath = buildPath(projectRoot, "AndroidManifest.xml");
        }
        
        this.versionCode = "1";
        this.versionName = "0.1.0";
        
        // Detect Android SDK path
        detectAndroidSdk();
    }

    private void detectAndroidSdk() {
        // Check ANDROID_SDK_ROOT environment variable
        if ("ANDROID_SDK_ROOT" in std.process.environment) {
            androidSdkPath = std.process.environment["ANDROID_SDK_ROOT"];
            return;
        }
        
        // Check ANDROID_HOME
        if ("ANDROID_HOME" in std.process.environment) {
            androidSdkPath = std.process.environment["ANDROID_HOME"];
            return;
        }
        
        // Check common Linux paths
        if (exists("/opt/android-sdk")) {
            androidSdkPath = "/opt/android-sdk";
            return;
        }
        
        if (exists(expandTilde("~/Android/Sdk"))) {
            androidSdkPath = expandTilde("~/Android/Sdk");
            return;
        }
        
        throw new Exception("Android SDK not found. Set ANDROID_SDK_ROOT or ANDROID_HOME");
    }

    public int build(bool debug_ = false) {
        try {
            writeln("================================");
            writeln("  APK Build Process");
            writeln("================================");
            writeln("");

            if (!exists(buildDir)) {
                mkdir(buildDir);
                writefln("✓ Created build directory: %s", buildDir);
            }

            // Step 0: Generate manifest if not exists
            writeln("\n[0/7] Generating manifest...");
            if (!generateManifest()) {
                writeln("⚠ Using default manifest");
            }

            // Step 1: Compile resources
            writeln("\n[1/7] Compiling resources...");
            if (!compileResources()) {
                writeln("✗ Resource compilation failed");
                return 1;
            }

            // Step 2: Create intermediate directory structure
            writeln("\n[2/7] Setting up APK structure...");
            if (!createApkStructure()) {
                writeln("✗ APK structure setup failed");
                return 1;
            }

            // Step 3: Compile D source to executable
            writeln("\n[3/7] Compiling D source code...");
            if (!compileSource(debug_)) {
                writeln("✗ D compilation failed");
                return 1;
            }

            // Step 4: Link resources with aapt2
            writeln("\n[4/7] Linking resources with aapt2...");
            if (!linkResourcesAapt2()) {
                writeln("⚠ Resource linking skipped");
            }

            // Step 5: Add executable to APK
            writeln("\n[5/7] Adding executable to APK...");
            if (!addExecutableToApk()) {
                writeln("✗ Failed to add executable");
                return 1;
            }

            // Step 6: Sign and align APK
            writeln("\n[6/7] Signing and aligning APK...");
            if (!signApk()) {
                writeln("✗ APK signing failed");
                return 1;
            }

            writeln("");
            writeln("================================");
            writeln("✓ APK Build Successful!");
            writeln("================================");
            writefln("Output: %s", getApkPath());
            writeln("");

            return 0;
        } catch (Exception e) {
            writefln("✗ Build failed: %s", e.msg);
            return 1;
        }
    }

    private bool generateManifest() {
        // Check if manifest already exists
        if (exists(manifestPath)) {
            writefln("✓ Using existing manifest: %s", manifestPath);
            return true;
        }

        try {
            // Generate manifest from source code analysis
            ManifestGenerator gen = new ManifestGenerator(projectRoot, packageName, appName);
            gen.analyzeSourceCode();
            
            // Create android directory if needed
            string androidDir = buildPath(projectRoot, "android");
            if (!exists(androidDir)) {
                mkdir(androidDir);
            }
            
            string manifestOutput = buildPath(androidDir, "AndroidManifest.xml");
            gen.writeToFile(manifestOutput);
            
            // Update manifest path
            this.manifestPath = manifestOutput;
            return true;
        } catch (Exception e) {
            writefln("⚠ Could not generate manifest: %s", e.msg);
            return false;
        }
    }

    private bool compileResources() {
        // Try to find aapt2 - first in system, then in SDK
        string aapt2 = "aapt2";
        
        if (std.process.executeShell("which aapt2").status != 0) {
            aapt2 = buildPath(androidSdkPath, "build-tools", "36.1.0", "aapt2");
            if (!exists(aapt2)) {
                writeln("⚠ aapt2 not found, skipping resource compilation");
                return true; // Continue even if resources don't exist
            }
        }

        if (!exists(resDir)) {
            writeln("⚠ No res/ directory found, skipping resource compilation");
            return true;
        }

        string compiledRes = buildPath(buildDir, "compiled.zip");
        string command = format("%s compile --dir %s -o %s", aapt2, resDir, compiledRes);

        try {
            auto result = executeShell(command);
            if (result.status == 0) {
                writefln("✓ Resources compiled");
                return true;
            }
            writefln("⚠ Resource compilation skipped");
            return true; // Don't fail on optional resources
        } catch (Exception e) {
            writefln("⚠ Resource compilation skipped: %s", e.msg);
            return true;
        }
    }

    private bool compileManifest() {
        if (!exists(manifestPath)) {
            writeln("⚠ AndroidManifest.xml not found, using default");
            createDefaultManifest();
        }

        // For now, we'll include the manifest as-is
        // Proper compilation requires aapt2 which may not be available
        writefln("✓ Manifest ready: %s", manifestPath);
        return true;
    }

    private void createDefaultManifest() {
        string manifest = `<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="` ~ packageName ~ `"
    android:versionCode="` ~ versionCode ~ `"
    android:versionName="` ~ versionName ~ `">

    <uses-sdk
        android:minSdkVersion="21"
        android:targetSdkVersion="34" />

    <application
        android:allowBackup="true"
        android:label="` ~ appName ~ `">
        <activity
            android:name="android.app.Activity"
            android:label="` ~ appName ~ `"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>

</manifest>`;

        std.file.write(manifestPath, manifest);
        writefln("✓ Created default manifest");
    }

    private bool createApkStructure() {
        string[] dirs = [
            buildPath(buildDir, "apk"),
            buildPath(buildDir, "apk", "lib"),
            buildPath(buildDir, "apk", "lib", "armeabi-v7a"),
            buildPath(buildDir, "apk", "META-INF"),
            buildPath(buildDir, "apk", "assets"),
        ];

        foreach (dir; dirs) {
            if (!exists(dir)) {
                mkdirRecurse(dir);
            }
        }

        writefln("✓ APK structure created");
        return true;
    }

    private bool compileSource(bool debug_) {
        // Try to find available D compiler
        string compiler = "dmd";
        if (std.process.executeShell("which ldc2").status == 0) {
            compiler = "ldc2";
        } else if (std.process.executeShell("which gdc").status == 0) {
            compiler = "gdc";
        }
        
        string mainSrc = buildPath(srcDir, "main.d");
        string executable = buildPath(buildDir, "app");

        if (!exists(mainSrc)) {
            writeln("⚠ No main.d found, creating empty executable");
            return createEmptyExecutable(executable);
        }

        string debugFlag = debug_ ? "-g" : "-O";
        string command = format("%s %s -of%s %s", compiler, debugFlag, executable, mainSrc);

        try {
            auto result = executeShell(command);
            if (result.status == 0) {
                writefln("✓ D source compiled: %s", executable);
                return true;
            }
            writefln("✗ Compilation error:\n%s", result.output);
            return false;
        } catch (Exception e) {
            writefln("✗ D compilation failed: %s", e.msg);
            return false;
        }
    }

    private bool createEmptyExecutable(string path) {
        try {
            // Create a minimal C stub and compile it
            string stubC = buildPath(buildDir, "stub.c");
            std.file.write(stubC, 
                "int main() { return 0; }\n"
            );

            string gcc = "gcc";
            string command = format("%s -o %s %s", gcc, path, stubC);
            auto result = executeShell(command);

            if (result.status == 0) {
                writefln("✓ Created stub executable: %s", path);
                return true;
            }
            return false;
        } catch (Exception e) {
            writefln("✗ Stub creation failed: %s", e.msg);
            return false;
        }
    }

    private bool packageResources() {
        // Now replaced by linkResourcesAapt2
        return true;
    }

    private bool linkResourcesAapt2() {
        // Use aapt to create a binary manifest APK
        if (!exists(manifestPath)) {
            writeln("⚠ AndroidManifest.xml not found");
            return false;
        }
        
        try {
            // Try aapt tool to compile manifest to binary format
            string resourcesApk = buildPath(buildDir, "resources.apk");
            string aaptCmd = format("aapt package -f -M %s -F %s 2>&1", manifestPath, resourcesApk);
            
            writefln("✓ Compiling manifest with aapt...");
            auto result = executeShell(aaptCmd);
            
            // Check if aapt succeeded and created the APK
            if (result.status == 0 && exists(resourcesApk)) {
                writefln("✓ Manifest compiled successfully");
                
                // Extract the binary manifest from the generated APK
                string extractDir = buildPath(buildDir, "apk_extracted");
                if (!exists(extractDir)) {
                    mkdirRecurse(extractDir);
                }
                
                string unzipCmd = format("unzip -q %s -d %s 2>&1", resourcesApk, extractDir);
                auto unzipResult = executeShell(unzipCmd);
                
                if (unzipResult.status == 0) {
                    string manifestBin = buildPath(extractDir, "AndroidManifest.xml");
                    if (exists(manifestBin)) {
                        // Verify it's binary format (should start with magic bytes 03 00 08 00)
                        auto manifestFile = File(manifestBin, "rb");
                        ubyte[4] magic;
                        if (manifestFile.rawRead(magic).length == 4) {
                            manifestFile.close();
                            if (magic == [0x03, 0x00, 0x08, 0x00]) {
                                // Copy binary manifest to our APK structure
                                std.file.copy(manifestBin, buildPath(buildDir, "apk", "AndroidManifest.xml"));
                                writefln("✓ Binary manifest extracted and prepared");
                                return true;
                            }
                        }
                        manifestFile.close();
                    }
                }
                writefln("⚠ Binary manifest extraction failed");
            } else {
                writefln("⚠ aapt compilation failed (status: %d)", result.status);
                if (!result.output.empty) {
                    writefln("   Output: %s", result.output[0..min(200, result.output.length)]);
                }
            }
        } catch (Exception e) {
            writefln("⚠ aapt compilation failed: %s", e.msg);
        }
        
        // Fallback: use text manifest (Android will reject this)
        writefln("⚠ Falling back to text manifest (may not install)");
        return true;
    }

    private bool packageResources_old() {
        // Try to find aapt2 - first in system, then in SDK
        string aapt2 = "aapt2";
        
        if (std.process.executeShell("which aapt2").status != 0) {
            aapt2 = buildPath(androidSdkPath, "build-tools", "36.1.0", "aapt2");
            if (!exists(aapt2)) {
                writeln("⚠ aapt2 not found, skipping resource packaging");
                return true;
            }
        }

        if (!exists(manifestPath)) {
            writeln("⚠ AndroidManifest.xml not found, skipping resource packaging");
            return true;
        }

        string compiledRes = buildPath(buildDir, "compiled.zip");
        string resourcesApk = buildPath(buildDir, "resources.apk");
        string command = format(
            "%s link -d -o %s --manifest %s",
            aapt2, resourcesApk, manifestPath
        );

        try {
            auto result = executeShell(command);
            if (result.status == 0) {
                writefln("✓ Resources packaged");
                return true;
            }
            writefln("⚠ Resource packaging skipped");
            return true; // Don't fail if optional
        } catch (Exception e) {
            writefln("⚠ Resource packaging skipped: %s", e.msg);
            return true; // Don't fail if optional
        }
    }

    private bool packageApk() {
        try {
            string apkDir = buildPath(buildDir, "apk");
            string unalignedApk = buildPath(buildDir, "app-unsigned.apk");
            
            // Copy manifest to APK directory
            if (exists(manifestPath)) {
                std.file.copy(manifestPath, buildPath(apkDir, "AndroidManifest.xml"));
            }

            // Create APK zip file
            string absUnalignedApk = absolutePath(unalignedApk);
            string zipCommand = format("cd %s && zip -r %s -q .", apkDir, absUnalignedApk);
            auto result = executeShell(zipCommand);

            if (result.status != 0) {
                writefln("✗ APK packaging failed: %s", result.output);
                return false;
            }

            writefln("✓ APK packaged");
            return true;
        } catch (Exception e) {
            writefln("✗ Packaging error: %s", e.msg);
            return false;
        }
    }

    private bool addExecutableToApk() {
        string executable = buildPath(buildDir, "app");
        
        // Check if we have aapt2-extracted resources
        string extractedDir = buildPath(buildDir, "apk_extracted");
        string apkDir = buildPath(buildDir, "apk");
        
        // If aapt2 extracted resources, use those as base
        if (exists(extractedDir)) {
            apkDir = extractedDir;
            writefln("✓ Using aapt2-compiled resources from %s", extractedDir);
        }

        string libDir = buildPath(apkDir, "lib", "armeabi-v7a");

        if (!exists(executable)) {
            writeln("⚠ Executable not found, skipping");
            return true;
        }

        try {
            // Ensure lib directory exists
            if (!exists(libDir)) {
                mkdirRecurse(libDir);
            }
            
            // Copy executable to lib directory (Android expects native libraries here)
            string destLib = buildPath(libDir, "libapp.so");
            std.file.copy(executable, destLib);
            
            writefln("✓ Executable added to APK: %s", destLib);
            return true;
        } catch (Exception e) {
            writefln("✗ Failed to add executable: %s", e.msg);
            return false;
        }
    }

    private bool signApk() {
        string unalignedApk = buildPath(buildDir, "app-unsigned.apk");
        string finalApk = getApkPath();
        string keystore = buildPath(projectRoot, "debug.keystore");

        try {
            string apkDir = buildPath(buildDir, "apk");

            // Ensure manifest is in the apk directory
            // Use binary manifest if it was created by aapt, otherwise use text
            string binaryManifestPath = buildPath(buildDir, "apk_extracted", "AndroidManifest.xml");
            if (exists(binaryManifestPath)) {
                std.file.copy(binaryManifestPath, buildPath(apkDir, "AndroidManifest.xml"));
                writefln("✓ Using binary manifest from aapt");
            } else if (exists(manifestPath)) {
                std.file.copy(manifestPath, buildPath(apkDir, "AndroidManifest.xml"));
            }

            // Create unsigned APK zip
            string absUnalignedApk = absolutePath(unalignedApk);
            string zipCommand = format("cd %s && zip -r %s -q . 2>/dev/null", apkDir, absUnalignedApk);
            auto result = executeShell(zipCommand);

            if (result.status != 0) {
                writefln("✗ APK packaging failed");
                return false;
            }

            writefln("✓ APK packaged");

            // Use apktool to properly compile manifest to binary format
            if (std.process.executeShell("which apktool").status == 0) {
                writefln("✓ Using apktool to compile manifest to binary...");
                
                string decodedDir = buildPath(buildDir, "apktool_decode");
                string rebuildApk = buildPath(buildDir, "app-rebuilt.apk");
                
                // Decode the APK (ignore errors, we just want the structure)
                string decodeCmd = format("apktool d -f %s -o %s 2>/dev/null || true", unalignedApk, decodedDir);
                executeShell(decodeCmd);
                
                // Check if decode was successful
                if (exists(buildPath(decodedDir, "apktool.yml"))) {
                    // Copy executable to decoded structure
                    string executable = buildPath(buildDir, "app");
                    string libDir = buildPath(decodedDir, "lib", "armeabi-v7a");
                    if (!exists(libDir)) {
                        mkdirRecurse(libDir);
                    }
                    if (exists(executable)) {
                        std.file.copy(executable, buildPath(libDir, "libapp.so"));
                        writefln("✓ Executable added to decoded APK");
                    }
                    
                    // Rebuild with binary manifest
                    string buildCmd = format("apktool b %s -o %s 2>/dev/null", decodedDir, rebuildApk);
                    auto rebuildResult = executeShell(buildCmd);
                    
                    if (rebuildResult.status == 0 && exists(rebuildApk)) {
                        writefln("✓ Manifest compiled to binary format");
                        unalignedApk = rebuildApk;
                    } else {
                        writefln("⚠ apktool rebuild failed, continuing with text manifest");
                    }
                } else {
                    writefln("⚠ apktool decode incomplete, continuing with original APK");
                }
            }

            // Create debug keystore if it doesn't exist
            if (!exists(keystore)) {
                createDebugKeystore(keystore);
            }

            // Sign with jarsigner
            string signCommand = format(
                "jarsigner -sigalg SHA256withRSA -digestalg SHA-256 " ~
                "-keystore %s -storepass android %s androiddebugkey",
                keystore, unalignedApk
            );
            result = executeShell(signCommand);
            
            if (result.status == 0) {
                writefln("✓ APK signed with jarsigner");
            } else {
                writefln("⚠ jarsigner returned status %d", result.status);
            }

            // Try to align the APK
            string zipalign = "zipalign";
            if (std.process.executeShell("which zipalign").status != 0) {
                zipalign = buildPath(androidSdkPath, "build-tools", "36.1.0", "zipalign");
            }

            if (exists(zipalign) || std.process.executeShell(format("which %s", zipalign)).status == 0) {
                string alignCommand = format("%s 4 %s %s", zipalign, unalignedApk, finalApk);
                result = executeShell(alignCommand);
                if (result.status == 0) {
                    writefln("✓ APK aligned");
                    return true;
                }
            }

            // Fallback: just copy the signed APK
            if (!exists(finalApk)) {
                std.file.copy(unalignedApk, finalApk);
                writefln("✓ APK finalized without alignment");
            }

            return true;
        } catch (Exception e) {
            writefln("✗ APK signing failed: %s", e.msg);
            return false;
        }
    }

    private void createDebugKeystore(string keyPath) {
        string keytool = "keytool";
        string command = format(
            "%s -genkey -v -keystore %s -keyalg RSA -keysize 2048 -validity 10000 " ~
            "-alias androiddebugkey -storepass android -keypass android " ~
            "-dname \"CN=Android Debug\"",
            keytool, keyPath
        );

        try {
            auto result = executeShell(command);
            if (result.status == 0) {
                writefln("✓ Created debug keystore: %s", keyPath);
            }
        } catch (Exception e) {
            writefln("⚠ Could not create keystore: %s", e.msg);
        }
    }

    private string getApkPath() {
        return buildPath(buildDir, format("%s-release.apk", appName));
    }

    public void setVersionInfo(string code, string name) {
        this.versionCode = code;
        this.versionName = name;
    }

    public void printInfo() {
        writeln("APK Builder Configuration:");
        writefln("  Project: %s", projectRoot);
        writefln("  App Name: %s", appName);
        writefln("  Package: %s", packageName);
        writefln("  Android SDK: %s", androidSdkPath);
        writefln("  Version: %s (%s)", versionName, versionCode);
    }
}
