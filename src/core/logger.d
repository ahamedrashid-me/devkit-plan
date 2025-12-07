module devkit.core.logger;

import std.stdio;
import std.datetime;
import std.string;
import std.format;
import std.file;
import std.path;
import std.conv;

/**
 * Logger Module
 * 
 * Provides comprehensive logging functionality with multiple log levels,
 * file output, and structured logging
 */

/// Log level enumeration
enum LogLevel {
    DEBUG = 0,      /// Detailed debugging information
    INFO = 1,       /// General informational messages
    WARN = 2,       /// Warning messages
    ERROR = 3,      /// Error messages
    FATAL = 4,      /// Fatal/critical errors
}

/// Logger configuration
struct LoggerConfig {
    LogLevel minimumLevel = LogLevel.INFO;
    bool enableConsole = true;
    bool enableFile = false;
    string logFilePath = "devkit.log";
    bool includeTimestamp = true;
    bool includeLevel = true;
    bool includeModuleName = true;
    bool colorOutput = true;
    ulong maxLogFileSize = 10 * 1024 * 1024; // 10MB
    int maxLogFiles = 5;
}

/// ANSI color codes
private class ColorCodes {
    static immutable string RESET = "\033[0m";
    static immutable string DEBUG = "\033[36m";    // Cyan
    static immutable string INFO = "\033[32m";     // Green
    static immutable string WARN = "\033[33m";     // Yellow
    static immutable string ERROR = "\033[31m";    // Red
    static immutable string FATAL = "\033[35m";    // Magenta
}

/**
 * Global Logger Manager
 * 
 * Centralized logging with support for multiple output destinations
 * and configurable formatting
 */
class Logger {
    private static Logger _instance;
    private LoggerConfig config;
    private std.stdio.File logFile;
    private bool logFileOpen;
    
    private this() {
        config = LoggerConfig();
        logFileOpen = false;
    }
    
    /// Get singleton instance
    static Logger getInstance() {
        if (_instance is null) {
            _instance = new Logger();
        }
        return _instance;
    }
    
    /// Configure logger
    void configure(LoggerConfig cfg) {
        config = cfg;
        
        if (config.enableFile && !logFileOpen) {
            openLogFile();
        }
    }
    
    /// Get current configuration
    LoggerConfig getConfig() {
        return config;
    }
    
    /// Log message at DEBUG level
    void debug_(T...)(string moduleName, string format, T args) {
        if (config.minimumLevel <= LogLevel.DEBUG) {
            log(LogLevel.DEBUG, moduleName, format, args);
        }
    }
    
    /// Log message at INFO level
    void info(T...)(string moduleName, string format, T args) {
        if (config.minimumLevel <= LogLevel.INFO) {
            log(LogLevel.INFO, moduleName, format, args);
        }
    }
    
    /// Log message at WARN level
    void warn(T...)(string moduleName, string format, T args) {
        if (config.minimumLevel <= LogLevel.WARN) {
            log(LogLevel.WARN, moduleName, format, args);
        }
    }
    
    /// Log message at ERROR level
    void error(T...)(string moduleName, string format, T args) {
        if (config.minimumLevel <= LogLevel.ERROR) {
            log(LogLevel.ERROR, moduleName, format, args);
        }
    }
    
    /// Log message at FATAL level
    void fatal(T...)(string moduleName, string format, T args) {
        if (config.minimumLevel <= LogLevel.FATAL) {
            log(LogLevel.FATAL, moduleName, format, args);
        }
    }
    
    /// Set minimum log level
    void setLevel(LogLevel level) {
        config.minimumLevel = level;
    }
    
    /// Enable/disable console output
    void setConsoleOutput(bool enabled) {
        config.enableConsole = enabled;
    }
    
    /// Enable/disable file output
    void setFileOutput(bool enabled, string filePath = "devkit.log") {
        config.enableFile = enabled;
        config.logFilePath = filePath;
        
        if (enabled && !logFileOpen) {
            openLogFile();
        } else if (!enabled && logFileOpen) {
            closeLogFile();
        }
    }
    
    /// Get log level name
    static string getLevelName(LogLevel level) {
        final switch(level) {
            case LogLevel.DEBUG:
                return "DEBUG";
            case LogLevel.INFO:
                return "INFO";
            case LogLevel.WARN:
                return "WARN";
            case LogLevel.ERROR:
                return "ERROR";
            case LogLevel.FATAL:
                return "FATAL";
        }
    }
    
    /// Get color code for level
    private string getColorCode(LogLevel level) {
        if (!config.colorOutput) return "";
        
        final switch(level) {
            case LogLevel.DEBUG:
                return ColorCodes.DEBUG;
            case LogLevel.INFO:
                return ColorCodes.INFO;
            case LogLevel.WARN:
                return ColorCodes.WARN;
            case LogLevel.ERROR:
                return ColorCodes.ERROR;
            case LogLevel.FATAL:
                return ColorCodes.FATAL;
        }
    }
    
    private void log(T...)(LogLevel level, string moduleName, string fmt, T args) {
        string message = format(fmt, args);
        string formattedMessage = formatLogMessage(level, moduleName, message);
        
        // Console output
        if (config.enableConsole) {
            string color = getColorCode(level);
            if (color.length > 0) {
                writeln(color ~ formattedMessage ~ ColorCodes.RESET);
            } else {
                writeln(formattedMessage);
            }
        }
        
        // File output
        if (config.enableFile && logFileOpen) {
            try {
                logFile.writeln(formattedMessage);
                logFile.flush();
                checkLogFileSize();
            } catch (Exception e) {
                if (config.enableConsole) {
                    writefln("Warning: Failed to write to log file: %s", e.msg);
                }
            }
        }
    }
    
    private string formatLogMessage(LogLevel level, string moduleName, string message) {
        string output;
        
        if (config.includeTimestamp) {
            auto now = Clock.currTime();
            output ~= format("[%04d-%02d-%02d %02d:%02d:%02d.%03d] ",
                now.year, now.month, now.day,
                now.hour, now.minute, now.second,
                now.fracSecs.total!"msecs");
        }
        
        if (config.includeLevel) {
            output ~= format("[%-5s] ", getLevelName(level));
        }
        
        if (config.includeModuleName && moduleName.length > 0) {
            output ~= format("(%s) ", moduleName);
        }
        
        output ~= message;
        
        return output;
    }
    
    private void openLogFile() {
        try {
            // Create log directory if needed
            string dir = dirName(config.logFilePath);
            if (dir.length > 0 && dir != "." && !exists(dir)) {
                mkdirRecurse(dir);
            }
            
            logFile = std.stdio.File(config.logFilePath, "a");
            logFileOpen = true;
            
            if (config.enableConsole) {
                writefln("Log file opened: %s", config.logFilePath);
            }
        } catch (Exception e) {
            if (config.enableConsole) {
                writefln("Error opening log file: %s", e.msg);
            }
        }
    }
    
    private void closeLogFile() {
        if (logFileOpen && logFile.isOpen) {
            try {
                logFile.close();
                logFileOpen = false;
                
                if (config.enableConsole) {
                    writeln("Log file closed");
                }
            } catch (Exception e) {
                if (config.enableConsole) {
                    writefln("Error closing log file: %s", e.msg);
                }
            }
        }
    }
    
    private void checkLogFileSize() {
        try {
            if (exists(config.logFilePath)) {
                ulong fileSize = getSize(config.logFilePath);
                
                if (fileSize >= config.maxLogFileSize) {
                    rotateLogFile();
                }
            }
        } catch (Exception e) {
            // Silently fail on size check
        }
    }
    
    private void rotateLogFile() {
        try {
            closeLogFile();
            
            // Rotate existing log files
            for (int i = config.maxLogFiles - 1; i > 0; i--) {
                string oldFile = format("%s.%d", config.logFilePath, i);
                string newFile = format("%s.%d", config.logFilePath, i + 1);
                
                if (exists(oldFile)) {
                    if (exists(newFile)) {
                        remove(newFile);
                    }
                    rename(oldFile, newFile);
                }
            }
            
            // Rename current log to .1
            string newFile = format("%s.1", config.logFilePath);
            if (exists(newFile)) {
                remove(newFile);
            }
            rename(config.logFilePath, newFile);
            
            // Reopen log file
            openLogFile();
            
            if (config.enableConsole) {
                writeln("Log file rotated");
            }
        } catch (Exception e) {
            if (config.enableConsole) {
                writefln("Error rotating log file: %s", e.msg);
            }
        }
    }
    
    ~this() {
        closeLogFile();
    }
}

/// Convenience functions for global logger access
class Log {
    static void debug_(T...)(string moduleName, string format, T args) {
        Logger.getInstance().debug_(moduleName, format, args);
    }
    
    static void info(T...)(string moduleName, string format, T args) {
        Logger.getInstance().info(moduleName, format, args);
    }
    
    static void warn(T...)(string moduleName, string format, T args) {
        Logger.getInstance().warn(moduleName, format, args);
    }
    
    static void error(T...)(string moduleName, string format, T args) {
        Logger.getInstance().error(moduleName, format, args);
    }
    
    static void fatal(T...)(string moduleName, string format, T args) {
        Logger.getInstance().fatal(moduleName, format, args);
    }
    
    static void setLevel(LogLevel level) {
        Logger.getInstance().setLevel(level);
    }
    
    static void configure(LoggerConfig config) {
        Logger.getInstance().configure(config);
    }
}
