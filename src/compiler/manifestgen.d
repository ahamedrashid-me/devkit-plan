module devkit.compiler.manifestgen;

import std.stdio;
import std.file;
import std.string;
import std.path;
import std.array;
import std.regex;
import std.format;
import std.algorithm;

class ManifestGenerator {
    private string projectRoot;
    private string packageName;
    private string appName;
    private string minSdk;
    private string targetSdk;
    private string[] permissions;
    private bool hasFileIO;
    private bool hasNetwork;
    private bool hasStorage;

    this(string root, string pkg, string name) {
        projectRoot = root;
        packageName = pkg;
        appName = name;
        minSdk = "21";
        targetSdk = "34";
        permissions = [];
        hasFileIO = false;
        hasNetwork = false;
        hasStorage = false;
    }

    void analyzeSourceCode() {
        string mainFile = buildPath(projectRoot, "src", "main.d");
        
        if (!exists(mainFile)) {
            writeln("⚠ main.d not found");
            return;
        }

        try {
            string content = readText(mainFile);
            
            // Check for file I/O operations
            if (content.canFind("File") || content.canFind("std.file")) {
                hasFileIO = true;
                permissions ~= "android.permission.READ_EXTERNAL_STORAGE";
                permissions ~= "android.permission.WRITE_EXTERNAL_STORAGE";
            }

            // Check for network operations
            if (content.canFind("Socket") || content.canFind("HTTP") || content.canFind("socket")) {
                hasNetwork = true;
                permissions ~= "android.permission.INTERNET";
            }

            // Check for storage operations
            if (content.canFind("Storage") || content.canFind("SharedPreferences")) {
                hasStorage = true;
            }

            // Check for camera usage
            if (content.canFind("Camera") || content.canFind("camera")) {
                permissions ~= "android.permission.CAMERA";
            }

            // Check for GPS/location
            if (content.canFind("Location") || content.canFind("GPS") || content.canFind("location")) {
                permissions ~= "android.permission.ACCESS_FINE_LOCATION";
                permissions ~= "android.permission.ACCESS_COARSE_LOCATION";
            }

            // Check for contacts
            if (content.canFind("Contacts") || content.canFind("contacts")) {
                permissions ~= "android.permission.READ_CONTACTS";
            }

            // Check for vibration
            if (content.canFind("Vibrator") || content.canFind("vibrate")) {
                permissions ~= "android.permission.VIBRATE";
            }

            writefln("✓ Analyzed main.d - Found: FileIO=%s, Network=%s, Storage=%s", 
                hasFileIO, hasNetwork, hasStorage);

        } catch (Exception e) {
            writefln("⚠ Could not analyze source: %s", e.msg);
        }
    }

    string generateManifest() {
        // Remove duplicates from permissions
        bool[string] permSet;
        foreach (perm; permissions) {
            permSet[perm] = true;
        }
        permissions = permSet.keys.sort.array;

        string permissionsXml = "";
        foreach (perm; permissions) {
            permissionsXml ~= format("    <uses-permission android:name=\"%s\" />\n", perm);
        }

        string manifest = q"{<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="%s"
    android:versionCode="1"
    android:versionName="1.0.0">

    <uses-sdk
        android:minSdkVersion="%s"
        android:targetSdkVersion="%s" />

%s
    <application
        android:allowBackup="true"
        android:debuggable="true"
        android:label="%s">

        <activity
            android:name="android.app.Activity"
            android:label="%s"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

    </application>

</manifest>}".format(
            packageName,
            minSdk,
            targetSdk,
            permissionsXml,
            appName,
            appName
        );

        return manifest;
    }

    void writeToFile(string outputPath) {
        string manifest = generateManifest();
        std.file.write(outputPath, manifest);
        writefln("✓ Generated manifest: %s", outputPath);
    }

    void setSDKVersions(string minVersion, string targetVersion) {
        minSdk = minVersion;
        targetSdk = targetVersion;
    }

    void addPermission(string permission) {
        permissions ~= permission;
    }
}
