module devkit.cli.commands;

import std.stdio;
import std.string;

struct CommandArgs {
    string command;
    string[] arguments;
    bool[string] flags;
    string[string] options;
}

class CommandHandler {
    abstract int execute(CommandArgs args);
    abstract string getName();
    abstract string getDescription();
}

class NewCommand : CommandHandler {
    override int execute(CommandArgs args) {
        if (args.arguments.length == 0) {
            writeln("Usage: devkit new <project_name> [--lang d|supercode]");
            return 1;
        }
        
        string projectName = args.arguments[0];
        string language = args.options.get("lang", "d");
        
        writefln("Creating project: %s (lang: %s)", projectName, language);
        return 0;
    }
    
    override string getName() { return "new"; }
    override string getDescription() { return "Create a new DevKit project"; }
}

class BuildCommand : CommandHandler {
    override int execute(CommandArgs args) {
        bool debug_ = ("debug" in args.flags) !is null;
        writefln("Building project (debug: %s)", debug_);
        return 0;
    }
    
    override string getName() { return "build"; }
    override string getDescription() { return "Build APK from project"; }
}

class CleanCommand : CommandHandler {
    override int execute(CommandArgs args) {
        writeln("Cleaning build artifacts...");
        return 0;
    }
    
    override string getName() { return "clean"; }
    override string getDescription() { return "Remove build artifacts"; }
}

class DeployCommand : CommandHandler {
    override int execute(CommandArgs args) {
        writeln("Deploying APK to device...");
        return 0;
    }
    
    override string getName() { return "deploy"; }
    override string getDescription() { return "Install APK on Android device"; }
}
