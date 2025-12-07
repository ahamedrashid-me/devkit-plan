module devkit.src.core.config;

import devkit.core.logger;
import devkit.core.exceptions;
import std.stdio;
import std.file;
import std.string;
import std.format;
import std.path;
import std.json;
import std.array;
import std.algorithm;
import std.conv;
import std.exception;

/**
 * Configuration Management Module
 * 
 * Provides:
 * - Configuration file parsing (JSON, INI, YAML formats)
 * - Build configuration validation
 * - Environment-specific profiles (dev, staging, production)
 * - Settings management and retrieval
 * - Configuration overrides and defaults
 */

/// Configuration file formats
enum ConfigFormat {
    JSON,
    INI,
    YAML,
    PROPERTIES
}

/// Build environment types
enum BuildEnvironment {
    DEVELOPMENT,
    STAGING,
    PRODUCTION,
    TESTING,
    CUSTOM
}

/// Build target platforms
enum BuildTarget {
    ANDROID,
    IOS,
    WEB,
    DESKTOP,
    ALL
}

/// Configuration profile for environment-specific settings
struct ConfigProfile {
    string name;
    BuildEnvironment environment;
    string debugLevel;
    bool optimized;
    bool stripDebugSymbols;
    string[] additionalFlags;
    string outputDirectory;
    bool enableLogging;
    string logLevel;
}

/// Build configuration settings
struct BuildConfig {
    string projectName;
    string projectVersion;
    string targetSDKVersion;
    string minimumSDKVersion;
    BuildTarget[] targets;
    string[] architectures;
    bool enableMultidex;
    bool enableProguard;
    string[] proguardRules;
    string keyStoreFile;
    string keyStorePassword;
    string keyAlias;
    string keyPassword;
}

/// Application configuration settings
struct AppConfig {
    string appName;
    string packageName;
    string versionString;
    string buildNumber;
    bool debugMode;
    bool analyticsEnabled;
    string analyticsUrl;
    string[] permissions;
    string logPath;
    int maxLogSize;
    int logRotationCount;
}

/// Database configuration
struct DatabaseConfig {
    string databasePath;
    string databaseName;
    int maxConnections;
    int connectionTimeout;
    bool enableWAL;
    bool enableForeignKeys;
    string[] migrations;
}

/// Network configuration
struct NetworkConfig {
    string apiBaseUrl;
    int requestTimeout;
    int retryCount;
    int retryDelayMs;
    bool verifySslCertificates;
    string[] proxyServers;
    int maxConnections;
}

/// Singleton configuration manager
class ConfigManager {
    private static ConfigManager instance;
    private ConfigProfile[string] profiles;
    private ConfigProfile activeProfile_;
    private BuildConfig buildConfig_;
    private AppConfig appConfig_;
    private DatabaseConfig dbConfig_;
    private NetworkConfig networkConfig_;
    private JSONValue rootConfig;
    private string configPath;
    
    /**
     * Get ConfigManager singleton instance
     */
    static ConfigManager getInstance() {
        if (!instance) {
            instance = new ConfigManager();
        }
        return instance;
    }
    
    /**
     * Load configuration from file
     */
    void loadConfig(string filePath) {
        if (!exists(filePath)) {
            throw new DevKitException(
                "Configuration file not found: " ~ filePath);
        }
        
        try {
            configPath = filePath;
            string content = readText(filePath);
            
            // Detect format from extension
            string ext = extension(filePath).toLower();
            ConfigFormat format;
            
            if (ext == ".json") {
                format = ConfigFormat.JSON;
            } else if (ext == ".ini" || ext == ".properties") {
                format = ConfigFormat.INI;
            } else if (ext == ".yml" || ext == ".yaml") {
                format = ConfigFormat.YAML;
            } else {
                format = ConfigFormat.JSON; // Default to JSON
            }
            
            loadConfigByFormat(content, format);
        } catch (Exception e) {
            throw new DevKitException(
                "Configuration loading failed: " ~ e.msg);
        }
    }
    
    /**
     * Load configuration by specific format
     */
    private void loadConfigByFormat(string content, 
                                    ConfigFormat format) {
        if (format == ConfigFormat.JSON) {
            loadJsonConfig(content);
        } else if (format == ConfigFormat.INI) {
            loadIniConfig(content);
        } else if (format == ConfigFormat.YAML) {
            loadYamlConfig(content);
        }
    }
    
    /**
     * Load JSON format configuration
     */
    private void loadJsonConfig(string jsonContent) {
        try {
            rootConfig = parseJSON(jsonContent);
            
            // Parse profiles
            if ("profiles" in rootConfig) {
                JSONValue profilesJson = rootConfig["profiles"];
                foreach (string profileName, JSONValue profileJson;
                        profilesJson.object) {
                    profiles[profileName] = parseProfile(profileJson);
                }
            }
            
            // Parse build config
            if ("build" in rootConfig) {
                buildConfig_ = parseBuildConfig(rootConfig["build"]);
            }
            
            // Parse app config
            if ("app" in rootConfig) {
                appConfig_ = parseAppConfig(rootConfig["app"]);
            }
            
            // Parse database config
            if ("database" in rootConfig) {
                dbConfig_ = parseDatabaseConfig(rootConfig["database"]);
            }
            
            // Parse network config
            if ("network" in rootConfig) {
                networkConfig_ = parseNetworkConfig(
                    rootConfig["network"]);
            }
            
            // Set default profile as active
            if ("defaultProfile" in rootConfig &&
                rootConfig["defaultProfile"].type() == 
                JSON_TYPE.STRING) {
                string profileName = 
                    rootConfig["defaultProfile"].str;
                if (profileName in profiles) {
                    activeProfile_ = profiles[profileName];
                }
            }
        } catch (Exception e) {
            throw new DevKitException(
                "JSON parsing error: " ~ e.msg);
        }
    }
    
    /**
     * Load INI format configuration
     */
    private void loadIniConfig(string iniContent) {
        // Parse INI format (key=value)
        string[] lines = iniContent.split("\n");
        string currentSection;
        JSONValue config;
        
        foreach (line; lines) {
            line = line.strip();
            if (line.empty || line.startsWith(";") || 
                line.startsWith("#")) {
                continue;
            }
            
            if (line.startsWith("[") && line.endsWith("]")) {
                currentSection = line[1..$-1].strip();
                continue;
            }
            
            if (line.indexOf("=") != -1) {
                size_t eqPos = line.indexOf("=");
                string key = line[0..eqPos].strip();
                string value = line[eqPos+1..$].strip();
                
                if (currentSection) {
                    if (currentSection !in config.object) {
                        config[currentSection] = 
                            JSONValue(["init": JSONValue(0)]);
                    }
                    config[currentSection][key] = 
                        JSONValue(value);
                }
            }
        }
        
        rootConfig = config;
    }
    
    /**
     * Load YAML format configuration (basic parsing)
     */
    private void loadYamlConfig(string yamlContent) {
        // Basic YAML parsing (indentation-based)
        string[] lines = yamlContent.split("\n");
        JSONValue config;
        JSONValue* currentObj = &config;
        JSONValue*[] stack;
        
        foreach (line; lines) {
            if (line.strip().empty) continue;
            
            size_t indentLevel = 0;
            while (indentLevel < line.length && 
                   line[indentLevel] == ' ') {
                indentLevel++;
            }
            indentLevel /= 2; // Assuming 2-space indent
            
            string content = line.strip();
            if (content.startsWith("-")) {
                content = content[1..$].strip();
            }
            
            if (content.indexOf(":") != -1) {
                size_t colonPos = content.indexOf(":");
                string key = content[0..colonPos].strip();
                string value = content[colonPos+1..$].strip();
                
                if (value.empty) {
                    (*currentObj)[key] = 
                        JSONValue((string[string]).init);
                } else {
                    (*currentObj)[key] = JSONValue(value);
                }
            }
        }
        
        rootConfig = config;
    }
    
    /**
     * Parse a configuration profile
     */
    private ConfigProfile parseProfile(JSONValue json) {
        ConfigProfile profile;
        
        if ("name" in json) profile.name = json["name"].str;
        if ("environment" in json) {
            string env = json["environment"].str;
            profile.environment = 
                env == "development" ? BuildEnvironment.DEVELOPMENT :
                env == "staging" ? BuildEnvironment.STAGING :
                env == "production" ? BuildEnvironment.PRODUCTION :
                BuildEnvironment.TESTING;
        }
        if ("debugLevel" in json) 
            profile.debugLevel = json["debugLevel"].str;
        if ("optimized" in json) 
            profile.optimized = 
                json["optimized"].type() == JSON_TYPE.TRUE;
        if ("stripDebugSymbols" in json) 
            profile.stripDebugSymbols = 
                json["stripDebugSymbols"].type() == JSON_TYPE.TRUE;
        if ("outputDirectory" in json) 
            profile.outputDirectory = 
                json["outputDirectory"].str;
        if ("enableLogging" in json) 
            profile.enableLogging = 
                json["enableLogging"].type() == JSON_TYPE.TRUE;
        if ("logLevel" in json) 
            profile.logLevel = json["logLevel"].str;
        
        return profile;
    }
    
    /**
     * Parse build configuration
     */
    private BuildConfig parseBuildConfig(JSONValue json) {
        BuildConfig config;
        
        if ("projectName" in json) 
            config.projectName = json["projectName"].str;
        if ("projectVersion" in json) 
            config.projectVersion = json["projectVersion"].str;
        if ("targetSDKVersion" in json) 
            config.targetSDKVersion = 
                json["targetSDKVersion"].str;
        if ("minimumSDKVersion" in json) 
            config.minimumSDKVersion = 
                json["minimumSDKVersion"].str;
        if ("enableMultidex" in json) 
            config.enableMultidex = 
                json["enableMultidex"].type() == JSON_TYPE.TRUE;
        if ("enableProguard" in json) 
            config.enableProguard = 
                json["enableProguard"].type() == JSON_TYPE.TRUE;
        if ("keyStoreFile" in json) 
            config.keyStoreFile = json["keyStoreFile"].str;
        if ("keyAlias" in json) 
            config.keyAlias = json["keyAlias"].str;
        
        // Parse arrays
        if ("targets" in json) {
            foreach (JSONValue target; json["targets"].array) {
                string targetName = target.str;
                config.targets ~= 
                    targetName == "android" ? BuildTarget.ANDROID :
                    targetName == "ios" ? BuildTarget.IOS :
                    targetName == "web" ? BuildTarget.WEB :
                    BuildTarget.DESKTOP;
            }
        }
        
        if ("architectures" in json) {
            foreach (JSONValue arch; json["architectures"].array) {
                config.architectures ~= arch.str;
            }
        }
        
        return config;
    }
    
    /**
     * Parse app configuration
     */
    private AppConfig parseAppConfig(JSONValue json) {
        AppConfig config;
        
        if ("appName" in json) config.appName = json["appName"].str;
        if ("packageName" in json) 
            config.packageName = json["packageName"].str;
        if ("version" in json) 
            config.versionString = json["version"].str;
        if ("buildNumber" in json) 
            config.buildNumber = json["buildNumber"].str;
        if ("debugMode" in json) 
            config.debugMode = 
                json["debugMode"].type() == JSON_TYPE.TRUE;
        if ("analyticsEnabled" in json) 
            config.analyticsEnabled = 
                json["analyticsEnabled"].type() == JSON_TYPE.TRUE;
        if ("analyticsUrl" in json) 
            config.analyticsUrl = json["analyticsUrl"].str;
        if ("logPath" in json) 
            config.logPath = json["logPath"].str;
        if ("maxLogSize" in json) 
            config.maxLogSize = to!int(json["maxLogSize"].str);
        if ("logRotationCount" in json) 
            config.logRotationCount = 
                to!int(json["logRotationCount"].str);
        
        if ("permissions" in json) {
            foreach (JSONValue perm; json["permissions"].array) {
                config.permissions ~= perm.str;
            }
        }
        
        return config;
    }
    
    /**
     * Parse database configuration
     */
    private DatabaseConfig parseDatabaseConfig(JSONValue json) {
        DatabaseConfig config;
        
        if ("databasePath" in json) 
            config.databasePath = json["databasePath"].str;
        if ("databaseName" in json) 
            config.databaseName = json["databaseName"].str;
        if ("maxConnections" in json) 
            config.maxConnections = 
                to!int(json["maxConnections"].str);
        if ("connectionTimeout" in json) 
            config.connectionTimeout = 
                to!int(json["connectionTimeout"].str);
        if ("enableWAL" in json) 
            config.enableWAL = 
                json["enableWAL"].type() == JSON_TYPE.TRUE;
        if ("enableForeignKeys" in json) 
            config.enableForeignKeys = 
                json["enableForeignKeys"].type() == JSON_TYPE.TRUE;
        
        return config;
    }
    
    /**
     * Parse network configuration
     */
    private NetworkConfig parseNetworkConfig(JSONValue json) {
        NetworkConfig config;
        
        if ("apiBaseUrl" in json) 
            config.apiBaseUrl = json["apiBaseUrl"].str;
        if ("requestTimeout" in json) 
            config.requestTimeout = 
                to!int(json["requestTimeout"].str);
        if ("retryCount" in json) 
            config.retryCount = to!int(json["retryCount"].str);
        if ("retryDelayMs" in json) 
            config.retryDelayMs = 
                to!int(json["retryDelayMs"].str);
        if ("verifySslCertificates" in json) {
            config.verifySslCertificates =
                json["verifySslCertificates"].type() == 
                JSON_TYPE.TRUE;
        }
        if ("maxConnections" in json) 
            config.maxConnections = 
                to!int(json["maxConnections"].str);
        
        return config;
    }
    
    /**
     * Activate a configuration profile
     */
    void activateProfile(string profileName) {
        if (profileName in profiles) {
            activeProfile_ = profiles[profileName];
        } else {
            throw new DevKitException(
                "Configuration profile not found: " ~ profileName);
        }
    }
    
    /**
     * Get the active profile
     */
    ConfigProfile getActiveProfile() {
        return activeProfile_;
    }
    
    /**
     * Get build configuration
     */
    BuildConfig getBuildConfig() {
        return buildConfig_;
    }
    
    /**
     * Get app configuration
     */
    AppConfig getAppConfig() {
        return appConfig_;
    }
    
    /**
     * Get database configuration
     */
    DatabaseConfig getDatabaseConfig() {
        return dbConfig_;
    }
    
    /**
     * Get network configuration
     */
    NetworkConfig getNetworkConfig() {
        return networkConfig_;
    }
    
    /**
     * Get configuration value by key path
     * Supports dot notation: "app.debug"
     */
    string getConfig(string keyPath) {
        string[] parts = keyPath.split(".");
        JSONValue current = rootConfig;
        
        foreach (part; parts) {
            if (part in current.object) {
                current = current.object[part];
            } else {
                return "";
            }
        }
        
        if (current.type() == JSON_TYPE.STRING) {
            return current.str;
        }
        
        return "";
    }
    
    /**
     * Set configuration value
     */
    void setConfig(string keyPath, string value) {
        string[] parts = keyPath.split(".");
        JSONValue* current = &rootConfig;
        
        foreach (part; parts[0..$-1]) {
            if (part !in current.object) {
                current.object[part] = 
                    JSONValue((string[string]).init);
            }
            *current = current.object[part];
        }
        
        current.object[parts[$-1]] = JSONValue(value);
    }
    
    /**
     * List all available profiles
     */
    string[] listProfiles() {
        return profiles.keys;
    }
    
    /**
     * Validate configuration
     */
    bool validateConfig() {
        try {
            // Validate required fields
            if (appConfig_.appName.empty) {
                return false;
            }
            
            if (buildConfig_.projectName.empty) {
                return false;
            }
            
            // Validate database config
            if (dbConfig_.maxConnections <= 0) {
                dbConfig_.maxConnections = 10; // Default
            }
            
            if (dbConfig_.connectionTimeout <= 0) {
                dbConfig_.connectionTimeout = 5_000; // Default 5s
            }
            
            // Validate network config
            if (networkConfig_.requestTimeout <= 0) {
                networkConfig_.requestTimeout = 30_000; // Default 30s
            }
            
            if (networkConfig_.retryCount < 0) {
                networkConfig_.retryCount = 3; // Default
            }
            
            return true;
        } catch (Exception e) {
            return false;
        }
    }
    
    /**
     * Export configuration to JSON
     */
    string exportToJson() {
        JSONValue config;
        
        // Build profile representation
        foreach (name, profile; profiles) {
            JSONValue profileJson;
            profileJson["name"] = JSONValue(profile.name);
            profileJson["environment"] = 
                JSONValue(to!string(profile.environment));
            profileJson["debugLevel"] = 
                JSONValue(profile.debugLevel);
            profileJson["optimized"] = 
                JSONValue(profile.optimized);
            config.object["profiles"].object[name] = 
                profileJson;
        }
        
        return config.toPrettyString();
    }
    
    /**
     * Reload configuration from file
     */
    void reloadConfig() {
        if (!configPath.empty && exists(configPath)) {
            loadConfig(configPath);
        }
    }
}

