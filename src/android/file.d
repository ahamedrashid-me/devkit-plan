module devkit.android.file;

import std.stdio;
import std.file;
import std.path;
import std.string;

/**
 * File I/O Module
 * 
 * Provides comprehensive file operations for Android apps
 */

class FileManager {
    
    /**
     * Read entire file contents
     * 
     * Params:
     *   path = File path
     *   
     * Returns: File contents as string, or empty on error
     */
    static string readFile(string path) {
        try {
            if (!exists(path)) {
                writefln("Error: File not found: %s", path);
                return "";
            }
            return readText(path);
        } catch (Exception e) {
            writefln("Error reading file: %s", e.msg);
            return "";
        }
    }
    
    /**
     * Write data to file
     * 
     * Params:
     *   path = File path
     *   content = Data to write
     *   
     * Returns: true on success, false on error
     */
    static bool writeFile(string path, string content) {
        try {
            // Create directory if needed
            string dir = dirName(path);
            if (dir != "." && !exists(dir)) {
                mkdirRecurse(dir);
            }
            
            std.file.write(path, content);
            return true;
        } catch (Exception e) {
            writefln("Error writing file: %s", e.msg);
            return false;
        }
    }
    
    /**
     * Append to file
     * 
     * Params:
     *   path = File path
     *   content = Data to append
     *   
     * Returns: true on success
     */
    static bool appendFile(string path, string content) {
        try {
            auto file = std.stdio.File(path, "a");
            file.write(content);
            file.close();
            return true;
        } catch (Exception e) {
            writefln("Error appending to file: %s", e.msg);
            return false;
        }
    }
    
    /**
     * Delete file
     * 
     * Params:
     *   path = File path
     *   
     * Returns: true on success
     */
    static bool deleteFile(string path) {
        try {
            if (exists(path)) {
                std.file.remove(path);
                return true;
            }
            return false;
        } catch (Exception e) {
            writefln("Error deleting file: %s", e.msg);
            return false;
        }
    }
    
    /**
     * Check if file exists
     */
    static bool fileExists(string path) {
        return exists(path) && isFile(path);
    }
    
    /**
     * Check if directory exists
     */
    static bool directoryExists(string path) {
        return exists(path) && isDir(path);
    }
    
    /**
     * List directory contents
     * 
     * Params:
     *   path = Directory path
     *   
     * Returns: Array of file/directory names
     */
    static string[] listDirectory(string path) {
        string[] results;
        try {
            if (!exists(path) || !isDir(path)) {
                return results;
            }
            
            foreach (entry; dirEntries(path, SpanMode.shallow)) {
                results ~= baseName(entry.name);
            }
        } catch (Exception e) {
            writefln("Error listing directory: %s", e.msg);
        }
        return results;
    }
    
    /**
     * Get file size in bytes
     */
    static ulong getFileSize(string path) {
        try {
            if (fileExists(path)) {
                return getSize(path);
            }
        } catch (Exception e) {
            writefln("Error getting file size: %s", e.msg);
        }
        return 0;
    }
    
    /**
     * Create directory
     */
    static bool createDirectory(string path) {
        try {
            if (!exists(path)) {
                mkdirRecurse(path);
                return true;
            }
            return true;
        } catch (Exception e) {
            writefln("Error creating directory: %s", e.msg);
            return false;
        }
    }
    
    /**
     * Delete directory recursively
     */
    static bool deleteDirectory(string path) {
        try {
            if (exists(path) && isDir(path)) {
                rmdirRecurse(path);
                return true;
            }
            return false;
        } catch (Exception e) {
            writefln("Error deleting directory: %s", e.msg);
            return false;
        }
    }
    
    /**
     * Get absolute path
     */
    static string getAbsolutePath(string path) {
        try {
            return absolutePath(path);
        } catch (Exception e) {
            return path;
        }
    }
}
