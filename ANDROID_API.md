# Android API Reference - Expanded

DevKit provides comprehensive D bindings for essential Android APIs.

## Overview

```d
import devkit.android.api;

void main() {
    // Initialize APIs
    AndroidAPI.initialize();
    
    // Now use:
    // - AndroidAPI.files    - File I/O
    // - AndroidAPI.network  - Networking
    // - AndroidAPI.sensors  - Sensors (GPS, accelerometer, etc.)
    // - AndroidAPI.media    - Camera & microphone
    // - AndroidAPI.cache    - Caching system
    // - AndroidAPI.telephony - SMS, calls, contacts
}
```

---

## File I/O (FileManager)

Complete file system access for Android apps.

### Reading Files

```d
import devkit.android.file;

FileManager files;

// Read entire file
string content = files.readFile("/path/to/file.txt");

// Check if file exists
if (files.fileExists("/storage/myfile.txt")) {
    writeln("File exists");
}

// Get file size
ulong size = files.getFileSize("/path/to/file.txt");
writefln("File size: %d bytes", size);
```

### Writing Files

```d
// Write file (creates if doesn't exist)
files.writeFile("/path/to/output.txt", "Hello, Android!");

// Append to file
files.appendFile("/path/to/log.txt", "New log entry\n");
```

### Directory Operations

```d
// List directory contents
string[] entries = files.listDirectory("/storage/");
foreach (entry; entries) {
    writefln("- %s", entry);
}

// Create directory
files.createDirectory("/storage/myapp/cache");

// Check if directory exists
if (files.directoryExists("/storage/myapp")) {
    writeln("Directory exists");
}

// Delete directory (recursive)
files.deleteDirectory("/storage/myapp/temp");
```

### File Management

```d
// Delete file
files.deleteFile("/storage/old_file.txt");

// Get absolute path
string absPath = files.getAbsolutePath("relative/path/file.txt");
```

### Permissions Required

In `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

---

## Networking

Complete network operations: sockets, HTTP, connectivity.

### Connectivity Check

```d
import devkit.android.network;

// Check if device is connected
if (NetworkManager.isConnected()) {
    writeln("Device has network access");
}

// Check WiFi
if (NetworkManager.isWiFiConnected()) {
    writeln("WiFi is connected");
}

// Check mobile data
if (NetworkManager.isMobileDataEnabled()) {
    writeln("Mobile data is available");
}
```

### Get Device IP

```d
string ipAddr = NetworkManager.getLocalIPAddress();
writefln("Device IP: %s", ipAddr);
```

### Socket Operations

```d
// Create TCP socket
Socket tcpSocket = NetworkManager.createTCPSocket();
if (tcpSocket) {
    try {
        tcpSocket.connect(new InternetAddress("example.com", 80));
        // Use socket...
        tcpSocket.close();
    } catch (Exception e) {
        writefln("Connection failed: %s", e.msg);
    }
}

// Create UDP socket
Socket udpSocket = NetworkManager.createUDPSocket();
```

### HTTP Client (Planned)

```d
// Simple HTTP GET (when implemented)
auto client = new SimpleHTTPClient();
string response = client.get("http://api.example.com/data");

// HTTP POST
string postData = `{"key": "value"}`;
response = client.post("http://api.example.com/submit", postData);

// Custom headers
client.setHeader("Authorization", "Bearer token123");
client.setTimeout(5000); // 5 seconds
```

### DNS Resolution

```d
string ipAddress = DNSResolver.resolveHost("example.com");
writefln("Resolved to: %s", ipAddress);
```

### Permissions Required

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

---

## Sensors

Access device sensors: GPS, accelerometer, gyroscope, light, proximity.

### GPS/Location Services

```d
import devkit.android.sensors;

auto gps = new GPSManager();

// Get current location
Location loc = gps.getCurrentLocation();
writefln("Location: %.4f, %.4f", loc.latitude, loc.longitude);
writefln("Altitude: %.1f m", loc.altitude);
writefln("Accuracy: ±%.1f m", loc.accuracy);

// Check if GPS is enabled
if (gps.isGPSEnabled()) {
    writeln("GPS is available");
}

// Start listening for updates
gps.startLocationUpdates(
    1000,  // min time in ms
    10     // min distance in meters
);

// Get last known location
Location last = gps.getLastLocation();

// Stop listening
gps.stopLocationUpdates();

// Calculate distance between points (Haversine)
double distance = GPSManager.calculateDistance(
    40.7128, -74.0060,  // NYC
    34.0522, -118.2437  // LA
);
writefln("Distance: %.1f km", distance / 1000);
```

### Accelerometer

```d
auto accel = new AccelerometerManager();

// Get acceleration values
SensorData data = accel.getAcceleration();
writefln("Acceleration: X=%.2f, Y=%.2f, Z=%.2f", 
         data.x, data.y, data.z);

// Get magnitude of acceleration
float magnitude = accel.getMagnitude();

// Detect shake (simple threshold)
if (accel.isShaking(threshold = 50.0)) {
    writeln("Device is being shaken!");
}

// Start listening
accel.startListening();
```

### Gyroscope

```d
auto gyro = new GyroscopeManager();

// Get rotation rates
SensorData rotation = gyro.getRotation();
writefln("Rotation: X=%.2f°/s, Y=%.2f°/s, Z=%.2f°/s",
         rotation.x, rotation.y, rotation.z);

// Get rotation magnitude
float rotSpeed = gyro.getRotationMagnitude();
```

### Light Sensor

```d
auto light = new LightSensorManager();

// Get ambient light level (lux)
float lux = light.getAmbientLight();
writefln("Ambient light: %f lux", lux);

// Check if dark
if (light.isDark(threshold = 50.0)) {
    writeln("Environment is dark");
}
```

### Proximity Sensor

```d
auto proximity = new ProximitySensorManager();

// Get distance to nearest object
float distance = proximity.getDistance();
writefln("Proximity: %f cm", distance);

// Check if something is near
if (proximity.isNear(threshold = 5.0)) {
    writeln("Object detected nearby");
}
```

### Sensor Manager

```d
auto sensorMgr = new SensorManager();

// Get available sensors
SensorType[] available = sensorMgr.getAvailableSensors();

// Check specific sensor
if (sensorMgr.isSensorAvailable(SensorType.GPS)) {
    writeln("GPS sensor available");
}

// Access individual managers
sensorMgr.gps;
sensorMgr.accelerometer;
sensorMgr.gyroscope;
```

### Permissions Required

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.BODY_SENSORS" />
```

---

## Media (Camera & Microphone)

Camera and audio recording capabilities.

### Camera Operations

```d
import devkit.android.media;

auto camera = new CameraManager();

// Get camera count
int count = camera.getCameraCount();
writefln("Device has %d camera(s)", count);

// Get camera info
CameraInfo info = camera.getCameraInfo(0);
writefln("Front camera: %s", info.isFront ? "yes" : "no");
writefln("Has flash: %s", info.hasFlash ? "yes" : "no");
if (info.canZoom) {
    writefln("Max zoom: %dx", info.maxZoom);
}

// Open camera
if (camera.openCamera(0)) {
    writeln("Camera opened");
    
    // Enable flash
    camera.setFlash(true);
    
    // Set zoom
    camera.setZoom(2.0);
    
    // Set focus mode
    camera.setFocusMode("auto");
    
    // Take photo
    camera.takePhoto("/storage/myapp/photo.jpg");
    
    // Or record video
    camera.startRecording("/storage/myapp/video.mp4");
    // ... recording ...
    camera.stopRecording();
    
    // Close camera
    camera.closeCamera();
}
```

### Microphone/Audio Recording

```d
auto mic = new MicrophoneManager();

// Check if microphone is available
if (MicrophoneManager.isMicrophoneAvailable()) {
    // Start recording
    if (mic.startRecording("/storage/myapp/audio.m4a")) {
        writeln("Recording started");
        
        // Monitor audio level
        for (int i = 0; i < 10; i++) {
            int level = mic.getAudioLevel();
            writefln("Audio level: %d%%", level);
        }
        
        // Stop recording
        mic.stopRecording();
        
        long duration = mic.getRecordingDuration();
        writefln("Recorded %d ms", duration);
    }
}
```

### Audio Playback

```d
auto audio = new AudioManager();

// Play audio file
if (AudioManager.play("/storage/myapp/sound.mp3")) {
    writeln("Playing audio...");
    
    // Control playback
    AudioManager.pause();
    AudioManager.resume();
    AudioManager.stop();
    
    // Volume control
    AudioManager.setVolume(80);
    int vol = AudioManager.getVolume();
}
```

### Permissions Required

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

---

## Storage

SharedPreferences, databases, and caching.

### SharedPreferences (App Settings)

```d
import devkit.android.storage;

// Create or get preferences
auto prefs = new SharedPreferences("app_settings");

// Store values
prefs.setString("username", "john_doe");
prefs.setInt("score", 1000);
prefs.setFloat("rating", 4.5);
prefs.setBoolean("first_run", false);

// Retrieve values
string username = prefs.getString("username", "default_user");
int score = prefs.getInt("score", 0);
float rating = prefs.getFloat("rating", 0.0);
bool firstRun = prefs.getBoolean("first_run", true);

// Check if key exists
if (prefs.contains("username")) {
    writeln("Username is set");
}

// Remove value
prefs.remove("username");

// Get all keys
string[] keys = prefs.getKeys();
foreach (key; keys) {
    writefln("Preference: %s", key);
}

// Clear all
prefs.clear();

// Save (if using file backend)
prefs.save();
```

### Simple Database

```d
// Create database
auto db = new SimpleDatabase("/storage/myapp/data.db");

// Insert/update
db.put("user_id_1", "John Doe");
db.put("user_id_2", "Jane Smith");

// Retrieve
string name = db.get("user_id_1");
writefln("User: %s", name);

// Get all records
auto all = db.getAll();
foreach (id, name; all) {
    writefln("%s: %s", id, name);
}

// Delete
db.delete_("user_id_1");

// Clear database
db.clear();

// Save to disk
db.save();
```

### Cache Management

```d
// Create cache
auto cache = new CacheManager("/storage/myapp/cache");

// Cache data
cache.cache("api_response_1", jsonData);

// Retrieve from cache
string cached = cache.getCached("api_response_1");

// Clear cache
cache.clearCache();

// Get cache path
string cachePath = cache.getCachePath();
```

### Permissions Required

```xml
<!-- StorageManager requires READ_EXTERNAL_STORAGE for access -->
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

---

## Telephony (SMS, Calls, Contacts)

SMS messaging, phone calls, and contact management.

### Send/Receive SMS

```d
import devkit.android.telephony;

// Send SMS
if (SMSManager.sendSMS("+1234567890", "Hello from DevKit!")) {
    writeln("SMS sent successfully");
}

// Read messages
SMSMessage[] messages = SMSManager.readMessages(limit = 20);
foreach (msg; messages) {
    writefln("From: %s - %s", msg.phoneNumber, msg.messageBody);
    writefln("Time: %d", msg.timestamp);
}

// Get message counts
int inbox = SMSManager.getInboxCount();
int sent = SMSManager.getSentCount();
writefln("Inbox: %d, Sent: %d", inbox, sent);

// Mark as read
SMSManager.markAsRead(messageId);

// Delete SMS
SMSManager.deleteSMS(messageId);
```

### Phone Calls

```d
auto calls = new CallManager();

// Make a call
if (CallManager.makeCall("+1234567890")) {
    writeln("Call initiated");
}

// Get call history
CallInfo[] history = CallManager.getCallHistory(limit = 50);
foreach (call; history) {
    string type = call.type == 1 ? "incoming" : "outgoing";
    writefln("%s call: %s (%d sec)", type, call.phoneNumber, call.duration);
}

// Missed calls
int missed = CallManager.getMissedCallsCount();

// Total call duration
long totalSecs = CallManager.getTotalCallDuration();
writefln("Total call time: %d minutes", totalSecs / 60);

// Clear call log
CallManager.clearCallHistory();
```

### Contact Management

```d
auto contacts = new ContactManager();

// Get all contacts
Contact[] allContacts = ContactManager.getAllContacts();
writefln("Total contacts: %d", allContacts.length);

// Search contacts
Contact[] results = ContactManager.searchContacts("John");
foreach (contact; results) {
    writefln("Found: %s (%s)", contact.name, contact.phoneNumber);
}

// Get contact by phone
Contact contact = ContactManager.getContactByPhone("+1234567890");
writefln("Contact: %s", contact.name);

// Get favorites
Contact[] favorites = ContactManager.getFavoriteContacts();

// Add contact
Contact newContact = Contact(
    0,                      // id (auto)
    "Alice",                // name
    "+9876543210",          // phone
    "alice@example.com"     // email
);
ContactManager.addContact(newContact);

// Delete contact
ContactManager.deleteContact(contactId);
```

### Device Information

```d
auto tel = new TelephonyManager();

// Device phone number
string phoneNumber = TelephonyManager.getDevicePhoneNumber();

// IMEI
string imei = TelephonyManager.getDeviceIMEI();

// Check if in call
if (TelephonyManager.isInCall()) {
    writeln("Phone is currently in a call");
}
```

### Permissions Required

```xml
<uses-permission android:name="android.permission.SEND_SMS" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.WRITE_SMS" />
<uses-permission android:name="android.permission.DELETE_SMS" />
<uses-permission android:name="android.permission.CALL_PHONE" />
<uses-permission android:name="android.permission.READ_CALL_LOG" />
<uses-permission android:name="android.permission.WRITE_CALL_LOG" />
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.WRITE_CONTACTS" />
<uses-permission android:name="android.permission.READ_PHONE_STATE" />
```

---

## Example: Complete Application

```d
import std.stdio;
import devkit.android.api;
import devkit.android.file;
import devkit.android.sensors;
import devkit.android.storage;

void main() {
    writeln("DevKit Android App with Full API Access");
    writeln("========================================");
    
    // Initialize APIs
    AndroidAPI.initialize();
    
    // 1. File I/O
    writeln("\n1. File Operations:");
    auto files = AndroidAPI.files;
    files.writeFile("/storage/test.txt", "Hello, Android!");
    string content = files.readFile("/storage/test.txt");
    writefln("   Read: %s", content);
    
    // 2. Sensors (GPS)
    writeln("\n2. Sensors:");
    auto gps = new GPSManager();
    if (gps.isGPSEnabled()) {
        gps.startLocationUpdates();
        Location loc = gps.getCurrentLocation();
        writefln("   Location: %.4f, %.4f", loc.latitude, loc.longitude);
        gps.stopLocationUpdates();
    }
    
    // 3. Storage
    writeln("\n3. Storage:");
    auto prefs = new SharedPreferences("app");
    prefs.setString("app_name", "MyApp");
    prefs.setInt("version", 1);
    writefln("   Stored: %s v%d", 
             prefs.getString("app_name"),
             prefs.getInt("version"));
    
    // 4. Network
    writeln("\n4. Network:");
    if (AndroidAPI.network.isConnected()) {
        writeln("   Device is connected to network");
        string ip = AndroidAPI.network.getLocalIPAddress();
        writefln("   IP: %s", ip);
    }
}
```

---

## Permissions Cheat Sheet

Add to `AndroidManifest.xml`:

```xml
<!-- File Access -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />

<!-- Network -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<!-- Location -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<!-- Camera & Audio -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />

<!-- Contacts & SMS -->
<uses-permission android:name="android.permission.READ_CONTACTS" />
<uses-permission android:name="android.permission.WRITE_CONTACTS" />
<uses-permission android:name="android.permission.SEND_SMS" />
<uses-permission android:name="android.permission.READ_SMS" />
<uses-permission android:name="android.permission.READ_CALL_LOG" />
<uses-permission android:name="android.permission.CALL_PHONE" />

<!-- Phone State -->
<uses-permission android:name="android.permission.READ_PHONE_STATE" />

<!-- Sensors -->
<uses-permission android:name="android.permission.BODY_SENSORS" />
```

---

## Next Steps

1. Import the modules you need
2. Initialize AndroidAPI
3. Use the appropriate managers
4. Add required permissions to AndroidManifest.xml
5. Handle runtime permissions (API 23+)

**Happy coding with DevKit!** 🚀
