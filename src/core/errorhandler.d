module devkit.core.errorhandler;

import devkit.core.logger;
import devkit.core.exceptions;
import std.stdio;
import std.format;
import std.exception;

/**
 * Error Handler Module
 * 
 * Centralized error handling with logging integration and error recovery strategies
 */

/// Error callback delegate
alias ErrorCallback = void delegate(DevKitException ex);

/// Result type for operations that may fail
struct Result(T) {
    bool success;
    T value;
    DevKitException error;
    
    this(T val) {
        success = true;
        value = val;
        error = null;
    }
    
    this(DevKitException ex) {
        success = false;
        error = ex;
    }
    
    /// Check if operation succeeded
    bool isSuccess() const {
        return success;
    }
    
    /// Get value or throw exception
    T getOrThrow() {
        if (!success) {
            throw error;
        }
        return value;
    }
    
    /// Get value with default
    T getOr(T defaultValue) {
        return success ? value : defaultValue;
    }
    
    /// Apply function if successful
    void ifSuccess(void delegate(T) fn) {
        if (success) {
            fn(value);
        }
    }
    
    /// Apply function if failed
    void ifError(void delegate(DevKitException) fn) {
        if (!success) {
            fn(error);
        }
    }
}

/**
 * Global Error Handler
 */
class ErrorHandler {
    private static ErrorHandler _instance;
    private ErrorCallback[] callbacks;
    private bool throwOnError = true;
    private bool logErrors = true;
    
    private this() {}
    
    /// Get singleton instance
    static ErrorHandler getInstance() {
        if (_instance is null) {
            _instance = new ErrorHandler();
        }
        return _instance;
    }
    
    /// Handle exception with logging and callbacks
    void handle(DevKitException ex, string moduleName = "DevKit") {
        // Log error
        if (logErrors) {
            logException(ex, moduleName);
        }
        
        // Call registered callbacks
        foreach (callback; callbacks) {
            try {
                callback(ex);
            } catch (Exception e) {
                // Prevent callback errors from propagating
                Log.error("ErrorHandler", "Callback error: %s", e.msg);
            }
        }
        
        // Throw if configured
        if (throwOnError) {
            throw ex;
        }
    }
    
    /// Handle standard exception as DevKit exception
    void handle(Exception ex, string moduleName = "DevKit") {
        auto devKitEx = new DevKitException(ex.msg, "UNKNOWN_ERROR", "", ex);
        handle(devKitEx, moduleName);
    }
    
    /// Register error callback
    void registerCallback(ErrorCallback callback) {
        callbacks ~= callback;
    }
    
    /// Remove error callback
    void unregisterCallback(ErrorCallback callback) {
        foreach (i, cb; callbacks) {
            if (cb == callback) {
                callbacks = callbacks[0..i] ~ callbacks[i+1..$];
                break;
            }
        }
    }
    
    /// Clear all callbacks
    void clearCallbacks() {
        callbacks = [];
    }
    
    /// Set whether to throw on error
    void setThrowOnError(bool throw_) {
        throwOnError = throw_;
    }
    
    /// Set whether to log errors
    void setLogErrors(bool log) {
        logErrors = log;
    }
    
    private void logException(DevKitException ex, string moduleName) {
        Log.error(moduleName, "Error [%s]: %s", ex.errorCode, ex.msg);
        
        if (ex.context.length > 0) {
            Log.error(moduleName, "  Context: %s", ex.context);
        }
        
        if (ex.innerException !is null) {
            Log.error(moduleName, "  Caused by: %s", ex.innerException.msg);
        }
    }
}

/// Convenience error handling functions
class ErrorUtils {
    static void handle(DevKitException ex, string moduleName = "DevKit") {
        ErrorHandler.getInstance().handle(ex, moduleName);
    }
    
    static void handle(Exception ex, string moduleName = "DevKit") {
        ErrorHandler.getInstance().handle(ex, moduleName);
    }
    
    static void registerCallback(ErrorCallback callback) {
        ErrorHandler.getInstance().registerCallback(callback);
    }
    
    static void unregisterCallback(ErrorCallback callback) {
        ErrorHandler.getInstance().unregisterCallback(callback);
    }
    
    static void setThrowOnError(bool throw_) {
        ErrorHandler.getInstance().setThrowOnError(throw_);
    }
}

/// Safe execution wrapper
class SafeExecution {
    static Result!(T) execute(T)(T delegate() fn, string moduleName = "DevKit") {
        try {
            return Result!(T)(fn());
        } catch (DevKitException ex) {
            Log.error(moduleName, "Operation failed: %s", ex.msg);
            return Result!(T)(ex);
        } catch (Exception ex) {
            auto devKitEx = new DevKitException(ex.msg, "EXECUTION_ERROR", "", ex);
            Log.error(moduleName, "Operation failed: %s", ex.msg);
            return Result!(T)(devKitEx);
        }
    }
    
    static void executeVoid(void delegate() fn, string moduleName = "DevKit") {
        try {
            fn();
        } catch (DevKitException ex) {
            Log.error(moduleName, "Operation failed: %s", ex.msg);
            throw ex;
        } catch (Exception ex) {
            auto devKitEx = new DevKitException(ex.msg, "EXECUTION_ERROR", "", ex);
            Log.error(moduleName, "Operation failed: %s", ex.msg);
            throw devKitEx;
        }
    }
    
    static Result!(T) tryExecute(T)(T delegate() fn, T defaultValue, string moduleName = "DevKit") {
        try {
            return Result!(T)(fn());
        } catch (Exception ex) {
            Log.warn(moduleName, "Operation failed, using default: %s", ex.msg);
            return Result!(T)(defaultValue);
        }
    }
}

/// Guard implementation for RAII pattern
class Guard {
    alias CleanupFunction = void delegate();
    
    private CleanupFunction cleanup;
    
    this(CleanupFunction fn) {
        cleanup = fn;
    }
    
    ~this() {
        if (cleanup !is null) {
            try {
                cleanup();
            } catch (Exception e) {
                Log.warn("Guard", "Cleanup function failed: %s", e.msg);
            }
        }
    }
}

/// Try-catch helper with automatic logging
T tryCatch(T)(T delegate() fn, T defaultValue = T.init, string operation = "operation") {
    try {
        return fn();
    } catch (DevKitException ex) {
        Log.error("DevKit", "Error during %s: %s", operation, ex.msg);
        return defaultValue;
    } catch (Exception ex) {
        Log.error("DevKit", "Unexpected error during %s: %s", operation, ex.msg);
        return defaultValue;
    }
}

/// Assert with logging
void logAssert(bool condition, string message, string moduleName = "DevKit") {
    if (!condition) {
        Log.fatal(moduleName, "Assertion failed: %s", message);
        throw new ValidationException(format("Assertion failed: %s", message));
    }
}
