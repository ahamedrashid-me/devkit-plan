module devkit.cli.parser;

import std.stdio;
import std.string;
import std.array;

struct ParsedArgs {
    string command;
    string[] positional;
    bool[string] flags;
    string[string] options;
}

class ArgumentParser {
    static ParsedArgs parse(string[] args) {
        ParsedArgs result;
        
        if (args.length < 2) {
            return result;
        }
        
        result.command = args[1].toLower();
        
        for (size_t i = 2; i < args.length; i++) {
            string arg = args[i];
            
            if (arg.startsWith("--")) {
                // Long flag/option
                string[] parts = arg[2..$].split("=");
                if (parts.length == 2) {
                    result.options[parts[0]] = parts[1];
                } else {
                    result.flags[parts[0]] = true;
                }
            } else if (arg.startsWith("-") && arg.length > 1 && arg != "-") {
                // Short flag/option
                result.flags[arg[1..$]] = true;
            } else {
                // Positional argument
                result.positional ~= arg;
            }
        }
        
        return result;
    }
}
