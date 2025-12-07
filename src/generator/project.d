module devkit.generator.project;

import std.stdio;
import std.file;
import std.path;
import std.string;
import std.datetime;
import std.format;
import devkit.generator.templates;

class ProjectGenerator {
    string projectName;
    string language;
    string packageName;
    string version_;
    string basePath;
    string minSdk = "21";
    string targetSdk = "33";
    string authorName = "";
    string authorEmail = "";
    string companyName = "";
    string description = "";
    string license = "MIT";

    this(string name, string lang, string pkg, string ver,
         string author = "", string email = "", string company = "",
         string desc = "", string lic = "MIT", string minS = "21", string targetS = "33") {
        projectName = name;
        language = lang;
        version_ = ver;
        basePath = projectName;
        authorName = author;
        authorEmail = email;
        companyName = company;
        description = desc.empty ? (name ~ " - DevKit CLI Application") : desc;
        license = lic;
        minSdk = minS;
        targetSdk = targetS;
        
        // Generate package name if not provided
        if (pkg.empty) {
            packageName = generatePackageName(name);
        } else {
            packageName = pkg;
        }
    }

    void setMinSdk(string sdk) {
        minSdk = sdk;
    }

    void setTargetSdk(string sdk) {
        targetSdk = sdk;
    }

    bool generate() {
        try {
            // Create project directory
            mkdirRecurse(basePath);
            mkdirRecurse(basePath ~ "/src");
            mkdirRecurse(basePath ~ "/android");
            mkdirRecurse(basePath ~ "/build");

            // Generate files
            generateDubFile();
            generateMainFile();
            generateAndroidManifest();
            generateBuildScript();

            return true;
        } catch (Exception e) {
            writefln("Error generating project: %s", e.msg);
            return false;
        }
    }

    private void generateDubFile() {
        // Build authors array
        string authorsJson = "[]";
        if (!authorName.empty) {
            if (!authorEmail.empty) {
                authorsJson = format(`["%s <%s>"]`, authorName, authorEmail);
            } else {
                authorsJson = format(`["%s"]`, authorName);
            }
        }
        
        // Build copyright
        string copyright = format("Copyright © %d", Clock.currTime().year);
        if (!companyName.empty) {
            copyright ~= " " ~ companyName;
        }
        
        string content = format(q"{
{
    "name": "%s",
    "description": "%s",
    "authors": %s,
    "copyright": "%s",
    "license": "%s",
    "version": "%s",
    "targetType": "executable",
    "mainSourceFile": "src/main.d",
    "dependencies": {
        "devkit": "*"
    }
}
}",
            projectName,
            description,
            authorsJson,
            copyright,
            license,
            version_
        );
        
        std.file.write(buildPath(basePath, "dub.json"), content);
    }

    private void generateMainFile() {
        string content;
        
        if (language == "d") {
            // Load template from templates/d/basic.template
            string template_ = TemplateManager.loadTemplate("d", "basic");
            
            if (template_.empty) {
                // Fallback to inline template if file not found
                template_ = q"{
import std.stdio;

void main(string[] args) {
    writeln("=================================");
    writefln("  %s v%s");
    writeln("=================================");
    writeln();
    writeln("DevKit CLI Application");
    writeln();
    writeln("Edit src/main.d to add your code!");
    writeln();
}
}".format(projectName, version_);
            } else {
                // Expand template variables
                string[string] vars = [
                    "APP_NAME": projectName,
                    "APP_VERSION": version_,
                    "PACKAGE": packageName
                ];
                template_ = TemplateManager.expandTemplate(template_, vars);
            }
            
            content = template_;
        }
        
        std.file.write(buildPath(basePath, "src", "main.d"), content);
    }

    private void generateAndroidManifest() {
        // Use minimal manifest that aapt can compile without framework resources
        string content = format(q"{<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="%s">
    <application/>
</manifest>
}".format(packageName));
        
        std.file.write(buildPath(basePath, "android", "AndroidManifest.xml"), content);
    }

    private void generateBuildScript() {
        string content = q"{#!/bin/bash
# DevKit Build Script

set -e

PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$PROJECT_DIR"

echo "Building ${PROJECT_NAME:-$(basename $PROJECT_DIR)}..."

# Build D project
dub build -c release

echo "Build complete!"
}";
        
        std.file.write(buildPath(basePath, "build.sh"), content);
    }

    private string generatePackageName(string name) {
        // Convert project name to package format
        // e.g., "MyApp" -> "com.example.myapp"
        string lower = name.toLower();
        // Replace spaces and special chars with dots
        char[] chars = lower.dup;
        foreach (ref char c; chars) {
            if (c == '-' || c == '_' || c == ' ') c = '.';
        }
        return "com.example." ~ chars.idup;
    }
}
