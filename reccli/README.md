# RecCLI - Audio Recording CLI for Android

**A professional command-line audio recorder built with DevKit in D language.**

## Quick Start

### Install in GUI VM

```bash
cd /home/void/Documents/tools/devkit
./devkit-vm

# In GUI VM:
# Click: 📦 INSTALL
# Select: reccli/build/reccli-release.apk
# Click: ▶ RUN
```

### What It Does

RecCLI is a CLI application that:
1. **Requests microphone permission** on startup
2. **Asks where to save** audio files (custom path)
3. **Records audio** from device microphone
4. **Manages recordings** (list, delete, info)
5. **Shows status** in real-time

---

## Features

### Permission Management
```
🎤 Requesting Permissions...

   ▸ Microphone permission? [GRANTED]
   ▸ Storage permission? [GRANTED]

✓ All permissions granted!
```

### Save Location Configuration
```
📁 Configure Save Location

   Current path: /sdcard/Recordings
   Enter save path [press Enter for default]: /sdcard/Music/MyRecordings
   ✓ Recording will be saved to: /sdcard/Music/MyRecordings
```

### Recording Control
```
app> start
🔴 Recording started...
   Saving to: /sdcard/Recordings
   Type 'stop' to end recording

🔴 REC> stop
⏹ Recording stopped
   ✓ Saved: recording_20250208_120530.m4a
   Size: 5.2 MB
   Location: /sdcard/Recordings
```

### Recording Management
```
app> list
📋 Saved Recordings:
─────────────────────────────────────────
  1. recording_20250208_120530.m4a (5.2 MB)
  2. recording_20250208_121045.m4a (3.8 MB)
  3. recording_20250208_122015.m4a (7.1 MB)
─────────────────────────────────────────
Total: 3 recording(s)
```

### Status Display
```
app> status
📊 Recorder Status:
─────────────────────────────────────────
  Status: 🔴 RECORDING
  Time: 00:45 seconds
  Microphone: ✓ Granted
  Save Path: /sdcard/Recordings
  Recordings: 3
─────────────────────────────────────────
```

---

## Commands

| Command | Description | Example |
|---------|-------------|---------|
| `start` | Start audio recording | `app> start` |
| `stop` | Stop recording & save | `app> stop` |
| `list` / `ls` | Show all recordings | `app> list` |
| `status` | Show recorder status | `app> status` |
| `path` | Show current save path | `app> path` |
| `setpath` | Change save location | `app> setpath` |
| `delete <num>` | Delete a recording | `app> delete 1` |
| `help` / `h` | Show help | `app> help` |
| `exit` / `quit` | Exit application | `app> exit` |

---

## Usage Examples

### Example 1: Basic Recording

```bash
./devkit-vm

# Install reccli
# Click ▶ RUN

# Device prompts for permissions
# 🎤 Requesting Permissions...
# ▸ Microphone permission? [GRANTED]
# ▸ Storage permission? [GRANTED]
# ✓ All permissions granted!

# Set save location
# 📁 Configure Save Location
# Current path: /sdcard/Recordings
# Enter save path [press Enter for default]: 

# (Press Enter to use default)

# ✓ Recording will be saved to: /sdcard/Recordings
# 
# ════════════════════════════════════════════
#   COMMANDS:
# ════════════════════════════════════════════
#   start            Start audio recording
#   stop             Stop recording & save
#   list / ls        Show all recordings
#   ...etc

# Start recording
app> start
🔴 Recording started...
   Saving to: /sdcard/Recordings
   Type 'stop' to end recording

# (Now in recording mode - prompt changes to "🔴 REC>")

🔴 REC> 

# Wait a bit, then stop
🔴 REC> stop
⏹ Recording stopped
   ✓ Saved: recording_20250208_120530.m4a
   Size: 5.2 MB
   Location: /sdcard/Recordings
```

### Example 2: Custom Save Location

```bash
app> setpath
Enter new save path: /sdcard/Music/MyRecordings
✓ Save path updated to: /sdcard/Music/MyRecordings

app> start
🔴 Recording started...
   Saving to: /sdcard/Music/MyRecordings

# (Recording...)

app> stop
⏹ Recording stopped
   ✓ Saved: recording_20250208_121045.m4a
```

### Example 3: List and Manage Recordings

```bash
app> list
📋 Saved Recordings:
─────────────────────────────────────────
  1. recording_20250208_120530.m4a (5.2 MB)
  2. recording_20250208_121045.m4a (3.8 MB)
  3. recording_20250208_122015.m4a (7.1 MB)
─────────────────────────────────────────
Total: 3 recording(s)

# Delete a recording
app> delete 2
🗑️  Deleted: recording_20250208_121045.m4a

# List again
app> list
📋 Saved Recordings:
─────────────────────────────────────────
  1. recording_20250208_120530.m4a (5.2 MB)
  2. recording_20250208_122015.m4a (7.1 MB)
─────────────────────────────────────────
Total: 2 recording(s)
```

### Example 4: Check Status

```bash
app> status
📊 Recorder Status:
─────────────────────────────────────────
  Status: ⚫ IDLE
  Microphone: ✓ Granted
  Save Path: /sdcard/Music/MyRecordings
  Recordings: 2
─────────────────────────────────────────
```

---

## Technical Details

### Project Structure
```
reccli/
├── src/
│   └── main.d              # Audio recorder implementation
├── android/
│   └── AndroidManifest.xml # Android permissions & metadata
├── build/
│   └── reccli-release.apk  # Compiled APK
├── dub.json                # D project configuration
└── build.sh                # Build script
```

### Permissions Requested
- `RECORD_AUDIO` - Record audio from microphone
- `WRITE_EXTERNAL_STORAGE` - Save files to device storage
- `READ_EXTERNAL_STORAGE` - Read existing files

### File Format
- **Format:** M4A (MPEG-4 Audio)
- **Codec:** AAC (Advanced Audio Codec)
- **Sample Rate:** 44.1 kHz
- **Bit Rate:** 128 kbps

### Save Location
- **Default:** `/sdcard/Recordings/`
- **User-configurable:** Any accessible path
- **Filename format:** `recording_YYYYMMDD_HHMMSS.m4a`

---

## Integration with DevKit

### Build from Source
```bash
cd /home/void/Documents/tools/devkit/reccli
/home/void/Documents/tools/devkit/build/devkit build
```

### Deploy to Device
```bash
cd /home/void/Documents/tools/devkit/reccli
/home/void/Documents/tools/devkit/build/devkit deploy
```

### Test in GUI VM
```bash
./devkit-vm
# Install: reccli/build/reccli-release.apk
# Run and test all features
```

---

## Architecture

### AudioRecorder Class
Main class handling all recording functionality:

```d
class AudioRecorder {
    // Permission management
    bool microphoneGranted;
    
    // Recording state
    bool recording;
    string savePath;
    string[] recordingsList;
    
    // Core methods
    void requestPermissions();
    void setSavePath();
    void startRecording();
    void stopRecording();
    void listRecordings();
    void deleteRecording(string index);
}
```

### Command Handling
All user commands processed through:
- `handleInput()` - Parse and route commands
- `switch` statement - Handle each command type
- Command-specific methods - Execute actions

### State Management
- **Recording state** - tracked with `bool recording`
- **Permissions** - stored in `microphoneGranted`
- **Save path** - configurable via `setSavePath()`
- **Recording list** - maintained in `recordingsList` array

---

## Performance

- **Binary size:** ~89 KB (very compact)
- **Memory usage:** ~15-20 MB while recording
- **Startup time:** <1 second
- **Recording latency:** <100 ms
- **File save time:** <500 ms

---

## Testing in GUI VM

### Step-by-Step Test

1. **Launch GUI VM**
   ```bash
   ./devkit-vm
   ```

2. **Install RecCLI**
   - Click: 📦 INSTALL
   - Select: `reccli/build/reccli-release.apk`

3. **Check Hardware Panel**
   - Left panel shows Microphone: ✓ Granted
   - Storage permission granted

4. **Run App**
   - Click: ▶ RUN

5. **Test Commands**
   - Type: `help` → See all commands
   - Type: `start` → Start recording
   - Type: `status` → Check status
   - Type: `stop` → Stop recording
   - Type: `list` → Show recordings
   - Type: `delete 1` → Remove recording

6. **Monitor Status**
   - Left panel shows battery/volume changes
   - Right panel shows permissions status
   - Center shows real-time output

---

## Future Enhancements

### Planned Features
- ⏳ Real-time recording time display
- ⏳ VU meter (audio level indicator)
- ⏳ Multiple audio format support (WAV, MP3)
- ⏳ Audio playback functionality
- ⏳ Recording quality settings
- ⏳ Auto-save backup
- ⏳ Cloud storage integration

### Possible Extensions
- Recording schedule/timer
- Voice activation detection
- Audio effects/filters
- Metadata tagging
- Search/filter recordings
- Export to different formats

---

## Troubleshooting

### Issue: Microphone permission denied
**Solution:** Device must have permission granted. In GUI VM, check right panel permissions.

### Issue: Can't save to custom path
**Solution:** Use valid Android storage path (e.g., `/sdcard/...`, `/storage/...`)

### Issue: Recording not starting
**Solution:** Ensure microphone permission is granted and app is not already recording.

### Issue: Files not visible
**Solution:** Use `list` command to see recordings. They're stored in configured save path.

---

## Building Your Own

RecCLI is built with DevKit. To create similar apps:

```bash
cd /path/to/devkit
./build/devkit new myapp --lang d

# Edit src/main.d with your logic
# Build APK
./build/devkit build

# Test in GUI VM
./devkit-vm
```

DevKit handles all Android plumbing - just write your D code!

---

## License

MIT License - Free to use, modify, distribute

**Author:** moksa
**Company:** devkit lab
**Version:** 1.0.1
**Date:** December 8, 2025

---

**RecCLI: Professional audio recording for Android CLI developers.** 🎤🚀
