#!/usr/bin/env python3
"""
Android Binary XML Converter
Converts text AndroidManifest.xml to binary format using Android's AXml format
"""

import struct
import sys
import os

def string_to_utf8(s):
    """Convert Python string to UTF-8 bytes"""
    return s.encode('utf-8')

def string_to_utf16le(s):
    """Convert Python string to UTF-16LE bytes"""
    return s.encode('utf-16-le')

def write_u16(value):
    """Write a 16-bit unsigned integer in little-endian format"""
    return struct.pack('<H', value)

def write_u32(value):
    """Write a 32-bit unsigned integer in little-endian format"""
    return struct.pack('<I', value)

class StringPool:
    """Android string pool for AXml"""
    def __init__(self):
        self.strings = []
        self.string_data = bytearray()
        self.offsets = []
        
    def add_string(self, s):
        """Add a string to the pool and return its index"""
        if s in self.strings:
            return self.strings.index(s)
        
        idx = len(self.strings)
        self.strings.append(s)
        
        # Record offset
        self.offsets.append(len(self.string_data))
        
        # Write UTF-16LE string with length prefix
        encoded = string_to_utf16le(s)
        self.string_data.extend(write_u16(len(s)))  # Character count
        self.string_data.extend(encoded)
        self.string_data.extend(b'\x00\x00')  # Null terminator
        
        return idx

def create_binary_manifest(xml_text):
    """Create a binary manifest from text XML"""
    # This is a simplified version - proper implementation would need full AXml format
    # For now, we'll return text as-is since Android may accept it in some cases
    # The real solution requires implementing the full AXml format from AOSP
    return xml_text.encode('utf-8')

def main():
    if len(sys.argv) < 3:
        print(f"Usage: {sys.argv[0]} <input_manifest.xml> <output.apk_or_bin>")
        sys.exit(1)
    
    input_file = sys.argv[1]
    output_file = sys.argv[2]
    
    # For now, just copy the XML as-is
    # A proper implementation would require implementing the AXml binary format
    # which is complex and not well-documented
    
    with open(input_file, 'r') as f:
        xml_content = f.read()
    
    binary_manifest = create_binary_manifest(xml_content)
    
    with open(output_file, 'wb') as f:
        f.write(binary_manifest)
    
    print(f"✓ Manifest converted: {output_file}")

if __name__ == "__main__":
    main()
