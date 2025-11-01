# HWID Spoof - Advanced Hardware ID Spoofing Tool

A comprehensive Node.js-based hardware identification spoofing solution designed to protect privacy by masking system hardware information from applications and services.

## 🚀 Features

- **Comprehensive Hardware Spoofing**: CPU, GPU, memory, network, disk, BIOS, motherboard, USB, audio, Bluetooth, battery
- **Multiple Library Support**: Handles `systeminformation`, `node-machine-id`, `computer-id`, `macaddress`, and more
- **Dynamic Interface Detection**: Automatically detects and spoofs real network interfaces
- **IPv4 & IPv6 Support**: Full network stack spoofing
- **Randomized Values**: Each run generates new realistic hardware values
- **Safe Operation**: Preserves all system functionality while spoofing only identification info
- **Logging Control**: Toggle logging for debugging with environment variable

## 📋 Requirements

- Node.js (v12 or higher)
- npm (optional, for testing systeminformation)

## 🚀 Installation & Setup

```bash
# Clone or download the repository
git clone <repository-url>
cd hwid-spoof

# Install dependencies (optional, only needed for systeminformation testing)
npm install systeminformation
```

## 🛠️ Usage

### Basic Usage
```bash
# Run your application with spoofed hardware ID
node -r ./spoof-preload.js your-application.js
```

### With Logging Enabled (for verification)
```bash
# Enable logging to see spoofed values
HWID_SPOOF_LOGGING=true node -r ./spoof-preload.js your-application.js

# Or for a quick test
HWID_SPOOF_LOGGING=true node -r ./spoof-preload.js -e 'console.log("HWID spoofing active!");'
```

### Generate New Hardware Fingerprint
```bash
# Generate completely new hardware values
./generate-new-hwid.sh

# Or use the regeneration script
./regenerate-hwid.sh
```

## 🔧 Scripts Overview

### `spoof-preload.js`
Main spoofing module that overrides hardware identification functions and libraries.
- Overwrites `os` module functions
- Intercepts hardware detection libraries
- Generates realistic fake hardware data

### `generate-new-hwid.sh`
Creates new random hardware fingerprint by regenerating the spoof-preload.js with fresh defaults.
- Creates backup automatically
- Generates new machine ID, MAC, hostname, IP, etc.
- Supports various CPU, GPU, and hardware models

### `regenerate-hwid.sh`
Simple script that documents usage and regenerates with backup.

## ⚙️ Supported Hardware Components

### System Information
- Machine ID / UUID
- Hostname
- Operating System info
- Platform, architecture, system type
- System uptime

### CPU & Memory
- CPU model, speed, cores
- Total and free memory
- CPU cache information

### Network
- Network interfaces with MAC addresses
- IPv4 and IPv6 addresses
- Dynamic interface name detection

### Graphics & Display
- GPU model and VRAM
- Graphics controller information

### Storage
- Disk drive information and serials
- Drive models and types

### Firmware & Motherboard
- BIOS/UEFI information
- Motherboard manufacturer and model
- Serial numbers

### Peripherals
- Audio devices
- USB controllers
- Bluetooth adapters
- Battery information

## 🛡️ Privacy Protection

This tool provides protection against:
- Hardware-based tracking
- Machine fingerprinting
- License verification systems
- Anti-cheat hardware checks
- System identification by applications

## 🔍 Detection Evasion

The script handles common detection libraries:
- `systeminformation` - Most comprehensive system info library
- `node-machine-id` - Popular machine ID library
- `computer-id` - Alternative machine ID library
- `macaddress` - MAC address detection
- `os-utils` - OS information utilities
- And more...

## ⚠️ Important Notes

1. **Testing**: Always test thoroughly in a safe environment first
2. **Legal**: Use responsibly and in compliance with applicable laws
3. **Performance**: Minimal performance impact, only affects hardware identification calls
4. **Compatibility**: Maintains all system functionality while spoofing only identification data

## 💡 Troubleshooting

### Logging Issues
Enable logging to see what values are being spoofed:
```bash
HWID_SPOOF_LOGGING=true node -r ./spoof-preload.js your-app.js
```

### Missing Dependencies
If using systeminformation library, make sure it's installed:
```bash
npm install systeminformation
```

## 📄 License

This project is for educational and privacy protection purposes. Use responsibly.

## 🤝 Contributing

Feel free to submit issues and enhancement requests. Contributions that improve detection evasion or add support for additional hardware identification libraries are welcome.