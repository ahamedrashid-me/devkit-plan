module devkit.generator.templates;

import std.stdio;
import std.file;
import std.path;
import std.string;
import std.process;

class TemplateManager {
    static string loadTemplate(string language, string templateName) {
        // Try multiple possible paths
        string[] possiblePaths = [
            buildPath("templates", language, templateName ~ ".template"),
            buildPath(".", "templates", language, templateName ~ ".template"),
            buildPath(getcwd(), "templates", language, templateName ~ ".template"),
            // Try relative to executable location
            buildPath(dirName(thisExePath()), "..", "templates", language, templateName ~ ".template"),
        ];
        
        foreach (templatePath; possiblePaths) {
            if (exists(templatePath)) {
                return readText(templatePath);
            }
        }
        
        // Last resort - try to find from devkit's known location
        string devkitHome = "/home/void/Documents/tools/devkit";
        string fallbackPath = buildPath(devkitHome, "templates", language, templateName ~ ".template");
        if (exists(fallbackPath)) {
            return readText(fallbackPath);
        }
        
        return "";
    }

    static string expandTemplate(string template_, string[string] variables) {
        string result = template_;
        
        foreach (key, value; variables) {
            string placeholder = "${" ~ key ~ "}";
            result = result.replace(placeholder, value);
        }
        
        return result;
    }
}

