module devkit.core.exceptions;

import std.format;

/**
 * Exception Module
 * 
 * Provides custom exception hierarchy for DevKit with specific exception types
 * for different error scenarios
 */

/**
 * Base DevKit exception
 */
class DevKitException : Exception {
    string errorCode;
    string context;
    Exception innerException;
    
    this(string message, string errorCode = "UNKNOWN", string context = "", 
         Exception inner = null, string file = __FILE__, size_t line = __LINE__) {
        super(message, file, line);
        this.errorCode = errorCode;
        this.context = context;
        this.innerException = inner;
    }
    
    override string toString() const {
        string result = format("[%s] %s", errorCode, msg);
        if (context.length > 0) {
            result ~= format(" (Context: %s)", context);
        }
        return result;
    }
}

/**
 * Network-related exceptions
 */
class NetworkException : DevKitException {
    this(string message, string context = "", Exception inner = null) {
        super(message, "NETWORK_ERROR", context, inner);
    }
}

class ConnectionException : NetworkException {
    this(string message, string context = "") {
        super(message, context);
    }
}

class TimeoutException : NetworkException {
    this(string message, string context = "") {
        super(message, context);
    }
}

class HTTPException : NetworkException {
    int statusCode;
    
    this(int code, string message, string context = "") {
        super(format("HTTP %d: %s", code, message), context);
        statusCode = code;
    }
}

/**
 * File system exceptions
 */
class FileException : DevKitException {
    string filePath;
    
    this(string message, string filePath, Exception inner = null) {
        super(message, "FILE_ERROR", filePath, inner);
        this.filePath = filePath;
    }
}

class FileNotFoundException : FileException {
    this(string filePath) {
        super(format("File not found: %s", filePath), filePath);
    }
}

class DirectoryException : FileException {
    this(string message, string dirPath) {
        super(message, dirPath);
    }
}

class PermissionDeniedException : FileException {
    this(string filePath) {
        super(format("Permission denied: %s", filePath), filePath);
    }
}

/**
 * Permission-related exceptions
 */
class PermissionException : DevKitException {
    string permission;
    
    this(string message, string permission = "") {
        super(message, "PERMISSION_ERROR", permission);
        this.permission = permission;
    }
}

class PermissionNotGrantedException : PermissionException {
    this(string permission) {
        super(format("Permission not granted: %s", permission), permission);
    }
}

class RuntimePermissionException : PermissionException {
    this(string permission) {
        super(format("Runtime permission required: %s", permission), permission);
    }
}

/**
 * Configuration exceptions
 */
class ConfigurationException : DevKitException {
    string configKey;
    
    this(string message, string configKey = "") {
        super(message, "CONFIG_ERROR", configKey);
        this.configKey = configKey;
    }
}

class InvalidConfigurationException : ConfigurationException {
    this(string message, string configKey = "") {
        super(message, configKey);
    }
}

class MissingConfigurationException : ConfigurationException {
    this(string configKey) {
        super(format("Missing configuration: %s", configKey), configKey);
    }
}

/**
 * Build and compilation exceptions
 */
class BuildException : DevKitException {
    this(string message, string context = "") {
        super(message, "BUILD_ERROR", context);
    }
}

class CompilationException : BuildException {
    this(string message, string context = "") {
        super(message, context);
    }
}

class LinkageException : BuildException {
    this(string message) {
        super(message, "LINKAGE_ERROR");
    }
}

/**
 * JNI-related exceptions
 */
class JNIException : DevKitException {
    this(string message, string context = "") {
        super(message, "JNI_ERROR", context);
    }
}

class JNIMethodNotFoundException : JNIException {
    this(string methodName) {
        super(format("JNI method not found: %s", methodName), methodName);
    }
}

class JNICallException : JNIException {
    this(string message, string context = "") {
        super(message, context);
    }
}

/**
 * Database exceptions
 */
class DatabaseException : DevKitException {
    this(string message, string context = "") {
        super(message, "DATABASE_ERROR", context);
    }
}

class DatabaseConnectionException : DatabaseException {
    this(string message) {
        super(message, "CONNECTION_FAILED");
    }
}

class QueryException : DatabaseException {
    string query;
    
    this(string message, string query = "") {
        super(message, query);
        this.query = query;
    }
}

/**
 * Android-specific exceptions
 */
class AndroidException : DevKitException {
    int androidErrorCode;
    
    this(string message, int errorCode = -1, string context = "") {
        super(message, "ANDROID_ERROR", context);
        androidErrorCode = errorCode;
    }
}

class SensorException : AndroidException {
    this(string message) {
        super(message, -1, "SENSOR_ERROR");
    }
}

class CameraException : AndroidException {
    this(string message) {
        super(message, -1, "CAMERA_ERROR");
    }
}

class MediaException : AndroidException {
    this(string message) {
        super(message, -1, "MEDIA_ERROR");
    }
}

/**
 * Parsing exceptions
 */
class ParseException : DevKitException {
    this(string message, string context = "") {
        super(message, "PARSE_ERROR", context);
    }
}

class JSONParseException : ParseException {
    this(string message) {
        super(message, "JSON_PARSE_ERROR");
    }
}

class XMLParseException : ParseException {
    this(string message) {
        super(message, "XML_PARSE_ERROR");
    }
}

/**
 * Validation exceptions
 */
class ValidationException : DevKitException {
    string fieldName;
    
    this(string message, string fieldName = "") {
        super(message, "VALIDATION_ERROR", fieldName);
        this.fieldName = fieldName;
    }
}

class InvalidArgumentException : ValidationException {
    this(string message, string argumentName = "") {
        super(message, argumentName);
    }
}

/**
 * Timeout exceptions
 */
class OperationTimeoutException : DevKitException {
    long timeoutMs;
    
    this(long ms, string operation = "") {
        super(format("Operation timeout after %d ms", ms), "TIMEOUT", operation);
        timeoutMs = ms;
    }
}

/**
 * Resource exceptions
 */
class ResourceException : DevKitException {
    this(string message, string resourceId = "") {
        super(message, "RESOURCE_ERROR", resourceId);
    }
}

class ResourceNotFoundException : ResourceException {
    this(string resourceId) {
        super(format("Resource not found: %s", resourceId), resourceId);
    }
}
