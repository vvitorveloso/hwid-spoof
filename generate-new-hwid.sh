#!/bin/bash

# Script to generate a completely new hardware fingerprint for spoof-preload.js
# This creates new default values that will be used when the JavaScript is loaded

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPOOF_FILE="$SCRIPT_DIR/spoof-preload.js"
TEMPLATE_FILE="$SCRIPT_DIR/template.js"

# Function to generate random hex string
generate_hex_string() {
    local length=$1
    local result=""
    for ((i=0; i<length; i++)); do
        result+=$(printf "%02x" $((RANDOM % 256)))
    done
    echo "$result"
}

# Function to generate random MAC address
generate_mac_address() {
    printf 'AA:BB:CC:%02X:%02X:%02X' $((RANDOM % 256)) $((RANDOM % 256)) $((RANDOM % 256))
}

# Function to generate random IP address
generate_ip_address() {
    echo "10.$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256))"
}

# Function to generate random hostname
generate_hostname() {
    echo "hwid-$(generate_hex_string 8)"
}

# Function to select random CPU model
generate_cpu_model() {
    local cpu_models=(
        "AMD Ryzen 9 5950X 16-Core Processor"
        "AMD Ryzen 7 5800X 8-Core Processor"
        "Intel(R) Core(TM) i9-13900K"
        "Intel(R) Core(TM) i7-13700K"
        "AMD Ryzen 5 5600X 6-Core Processor"
        "Intel(R) Core(TM) i5-13600K"
        "AMD Ryzen 7 3700X 8-Core Processor"
        "Intel(R) Core(TM) i9-12900K"
        "AMD Ryzen 9 3900X 12-Core Processor"
        "Intel(R) Core(TM) i7-12700K"
    )
    local index=$((RANDOM % ${#cpu_models[@]}))
    echo "${cpu_models[$index]}"
}

# Function to select random GPU model
generate_gpu_model() {
    local gpu_models=(
        "NVIDIA GeForce RTX 4090"
        "NVIDIA GeForce RTX 4080"
        "NVIDIA GeForce RTX 3090"
        "AMD Radeon RX 7900 XTX"
        "AMD Radeon RX 6800 XT"
        "NVIDIA GeForce RTX 3080"
        "AMD Radeon RX 6700 XT"
        "NVIDIA GeForce RTX 3070"
    )
    local index=$((RANDOM % ${#gpu_models[@]}))
    echo "${gpu_models[$index]}"
}

# Function to select random BIOS vendor
generate_bios_vendor() {
    local bios_vendors=(
        "American Megatrends Inc."
        "Dell Inc."
        "HP"
        "Lenovo"
        "ASUSTeK COMPUTER INC."
        "Insyde Software"
        "Phoenix Technologies LTD"
    )
    local index=$((RANDOM % ${#bios_vendors[@]}))
    echo "${bios_vendors[$index]}"
}

# Check if the spoof file exists
if [ ! -f "$SPOOF_FILE" ]; then
    echo "Error: spoof-preload.js not found at $SPOOF_FILE"
    exit 1
fi

# Create a backup
BACKUP_FILE="$SPOOF_FILE.backup.$(date +%Y%m%d_%H%M%S)"
cp "$SPOOF_FILE" "$BACKUP_FILE"
echo "Backup created: $BACKUP_FILE"

# Generate new values
NEW_MACHINE_ID=$(generate_hex_string 64)
NEW_MAC=$(generate_mac_address)
NEW_HOSTNAME=$(generate_hostname)
NEW_IP=$(generate_ip_address)
NEW_CPU_MODEL=$(generate_cpu_model)
NEW_GPU_MODEL=$(generate_gpu_model)
NEW_BIOS_VENDOR=$(generate_bios_vendor)

echo "Generating new hardware fingerprint..."
echo "  New Machine ID: ${NEW_MACHINE_ID:0:16}..."
echo "  New MAC Address: $NEW_MAC"
echo "  New Hostname: $NEW_HOSTNAME"
echo "  New IP: $NEW_IP"
echo "  New CPU Model: $NEW_CPU_MODEL"
echo "  New GPU Model: $NEW_GPU_MODEL"
echo "  New BIOS Vendor: $NEW_BIOS_VENDOR"

# Create template with new values
cat > "$TEMPLATE_FILE" << 'EOF'
const os = require('os');

// Logging configuration - set to true to enable logging for debugging
const ENABLE_LOGGING = process.env.HWID_SPOOF_LOGGING === 'true' || false;

// Function to conditionally log messages
function logSpoof(message, value) {
    if (ENABLE_LOGGING) {
        if (value !== undefined) {
            console.log(`[SPOOF] ${message}:`, value);
        } else {
            console.log(`[SPOOF] ${message}`);
        }
    }
}

// Function to generate random hex string of specified length
function randomHexString(length) {
    const chars = '0123456789abcdef';
    let result = '';
    for (let i = 0; i < length; i++) {
        result += chars[Math.floor(Math.random() * chars.length)];
    }
    return result;
}

// Function to generate plausible fake data with consistent relationships
function generateFakeData() {
    // Generate CPU model and related specs consistently
    const cpuOptions = [
        { model: 'AMD Ryzen 9 5950X 16-Core Processor', cores: 16, threads: 32, baseSpeed: 3400, maxSpeed: 4900, memoryRange: [32, 128] },
        { model: 'AMD Ryzen 7 5800X 8-Core Processor', cores: 8, threads: 16, baseSpeed: 3800, maxSpeed: 4700, memoryRange: [16, 64] },
        { model: 'Intel(R) Core(TM) i9-13900K', cores: 24, threads: 32, baseSpeed: 3000, maxSpeed: 5800, memoryRange: [32, 128] },
        { model: 'Intel(R) Core(TM) i7-13700K', cores: 16, threads: 24, baseSpeed: 3400, maxSpeed: 5400, memoryRange: [16, 64] },
        { model: 'AMD Ryzen 5 5600X 6-Core Processor', cores: 6, threads: 12, baseSpeed: 3700, maxSpeed: 4600, memoryRange: [8, 32] },
        { model: 'Intel(R) Core(TM) i5-13600K', cores: 14, threads: 20, baseSpeed: 3500, maxSpeed: 5100, memoryRange: [16, 32] }
    ];
    
    const cpuChoice = cpuOptions[Math.floor(Math.random() * cpuOptions.length)];
    const minMemory = cpuChoice.memoryRange[0];
    const maxMemory = cpuChoice.memoryRange[1];
    const selectedMemory = (minMemory + Math.floor(Math.random() * (maxMemory - minMemory + 1))) * 1024 * 1024 * 1024;
    
    const data = {
        machineId: randomHexString(64),
        mac: 'AA:BB:CC:' + randomHexString(2) + ':' + randomHexString(2) + ':' + randomHexString(2),
        hostname: 'hwid-' + randomHexString(8),
        ip: '10.' + Math.floor(Math.random() * 255) + '.' + Math.floor(Math.random() * 255) + '.' + Math.floor(Math.random() * 255),
        cpuModel: cpuChoice.model,
        cpuCores: cpuChoice.cores,
        cpuThreads: cpuChoice.threads,
        cpuSpeed: Math.floor(cpuChoice.baseSpeed + Math.random() * (cpuChoice.maxSpeed - cpuChoice.baseSpeed)),
        totalMemory: selectedMemory,
        platform: os.platform(), // Keep original platform by default
        arch: os.arch(), // Keep original arch by default
        type: os.type(), // Keep original type by default
        release: os.release() // Keep original release by default
    };
    
    // Log generated data if logging is enabled
    logSpoof('Machine ID', data.machineId.substring(0, 16) + '...');
    logSpoof('MAC', data.mac);
    logSpoof('Hostname', data.hostname);
    logSpoof('IP', data.ip);
    logSpoof('CPU', data.cpuModel);
    logSpoof('Cores', data.cpuCores);
    logSpoof('Memory', Math.floor(data.totalMemory / (1024 * 1024 * 1024)) + 'GB');
    
    return data;
}

const fakeData = generateFakeData();

// Extract values for use in the script
const FAKE_MACHINE_ID = fakeData.machineId;
const FAKE_MAC = fakeData.mac;
const FAKE_HOSTNAME = fakeData.hostname;
const FAKE_IP = fakeData.ip;
const FAKE_CPU_MODEL = fakeData.cpuModel;
const FAKE_CPU_SPEED = fakeData.cpuSpeed;

// Detect real network interfaces and spoof them appropriately
const realInterfaces = os.networkInterfaces();
const interfaceNames = Object.keys(realInterfaces).filter(name => 
    !realInterfaces[name][0].internal && 
    realInterfaces[name][0].mac !== '00:00:00:00:00:00' && 
    (name.startsWith('en') || name.startsWith('eth') || name.startsWith('wlan'))
);

// Use the first real external interface name, fallback to eth0 if none found
const primaryInterfaceName = interfaceNames.length > 0 ? interfaceNames[0] : 'eth0';

const fakeInterfaces = {
    lo: [{
        address: '127.0.0.1',
        netmask: '255.0.0.0',
        family: 'IPv4',
        mac: '00:00:00:00:00:00',
        internal: true,
        cidr: '127.0.0.1/8'
    }]
};

// Add the primary interface with spoofed data
fakeInterfaces[primaryInterfaceName] = [{
    address: FAKE_IP,
    netmask: '255.255.255.0',
    family: 'IPv4',
    mac: FAKE_MAC,
    internal: false,
    cidr: FAKE_IP + '/24'
}];

// Add IPv6 support to the primary interface
fakeInterfaces[primaryInterfaceName].push({
    address: '2001:0db8:85a3:0000:0000:8a2e:0370:7334',
    netmask: 'ffff:ffff:ffff:ffff::',
    family: 'IPv6',
    mac: FAKE_MAC,
    internal: false,
    cidr: '2001:0db8:85a3:0000:0000:8a2e:0370:7334/64',
    scopeid: 0
});

logSpoof('Primary Interface', primaryInterfaceName);
logSpoof('Network Interfaces', Object.keys(fakeInterfaces));

Object.defineProperty(os, 'networkInterfaces', {
    value: () => fakeInterfaces,
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'hostname', {
    value: () => FAKE_HOSTNAME,
    writable: false,
    configurable: false
});

const fakeCpus = [];
for (let i = 0; i < fakeData.cpuCores; i++) {
    fakeCpus.push({
        model: FAKE_CPU_MODEL,
        speed: FAKE_CPU_SPEED,
        times: { user: 3000000, nice: 0, sys: 1000000, idle: 10000000, irq: 0 }
    });
}

Object.defineProperty(os, 'cpus', {
    value: () => fakeCpus,
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'totalmem', {
    value: () => fakeData.totalMemory,
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'freemem', {
    value: () => Math.floor(fakeData.totalMemory * (0.4 + Math.random() * 0.3)), // 40-70% of total memory
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'release', {
    value: () => fakeData.release,
    writable: false,
    configurable: false
});

// Override os.machineId if it exists (Node.js v18.19.0+)
if (typeof os.machineId === 'function') {
    Object.defineProperty(os, 'machineId', {
        value: async () => FAKE_MACHINE_ID,
        writable: false,
        configurable: false
    });
}

// Override os.version if it exists
Object.defineProperty(os, 'version', {
    value: () => os.version(),
    writable: false,
    configurable: false
});

// Override os.platform(), os.arch(), and os.type()
Object.defineProperty(os, 'platform', {
    value: () => fakeData.platform,
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'arch', {
    value: () => fakeData.arch,
    writable: false,
    configurable: false
});

Object.defineProperty(os, 'type', {
    value: () => fakeData.type,
    writable: false,
    configurable: false
});

// GPU information (for libraries like systeminformation)
const fakeGpuInfo = [
    {
        name: [
            'NVIDIA GeForce RTX 4090',
            'NVIDIA GeForce RTX 4080',
            'NVIDIA GeForce RTX 3090',
            'AMD Radeon RX 7900 XTX',
            'AMD Radeon RX 6800 XT'
        ][Math.floor(Math.random() * 5)],
        vendor: Math.random() > 0.5 ? 'NVIDIA' : 'AMD',
        vram: Math.random() > 0.5 ? 24576 : 16384, // 24GB or 16GB
        vramDynamic: true
    }
];

// Audio device information (for systeminformation library)
const fakeAudioDevices = [
    {
        id: 'hw:0,0',
        name: 'HDA Intel PCH, ALC298 Analog',
        driver: 'snd_hda_intel',
        default: true,
        type: 'output'
    }
];

// USB controller information (for systeminformation library)
const fakeUsbControllers = [
    {
        bus: 1,
        deviceId: '1d6b:0002',
        name: 'Linux Foundation 2.0 root hub',
        vendor: 'Linux Foundation',
        model: '2.0 root hub',
        type: 'hub',
        port: 0,
        removable: false
    }
];

// Bluetooth adapter information (for systeminformation library)
const fakeBluetoothInfo = [
    {
        device: 'hci0',
        name: 'Intel Bluetooth Device',
        macDevice: FAKE_MAC.replace(/(..:..:..):(..:..:..)/, '$1:FF:$2').substring(0, 17),
        manufacturer: 'Intel Corp.',
        type: 'bluetooth',
        powered: true,
        discoverable: false,
        pairing: false,
        addressable: true,
        connected: false
    }
];

// Battery information (for systeminformation library)
const fakeBatteryInfo = {
    hasBattery: true,
    cycleCount: 128,
    isCharging: true,
    designedCapacity: 54900,
    maxCapacity: 53100,
    currentCapacity: 48200,
    voltage: 12345,
    capacityUnit: 'mWh',
    manufactureDate: '2023-05-15',
    model: 'Laptop Battery',
    manufacturer: 'Fake Battery Co.',
    serial: 'FAKEBATT' + randomHexString(6)
};

// System uptime information (for systeminformation library)
const fakeUptime = {
    currentTime: Date.now(),
    uptime: 3600 * 2 + 125, // ~2.3 hours
    bootTime: Date.now() - (3600 * 2 + 125) * 1000,
    inSeconds: 3600 * 2 + 125
};

const Module = require('module');
const originalRequire = Module.prototype.require;

Module.prototype.require = function(id) {
    // node-machine-id library override
    if (id === 'node-machine-id' || id.includes('node-machine-id')) {
        return {
            machineIdSync: () => FAKE_MACHINE_ID,
            machineId: async () => FAKE_MACHINE_ID
        };
    }
    
    // systeminformation library override (most common)
    if (id === 'systeminformation' || id.includes('systeminformation')) {
        return {
            cpu: () => Promise.resolve({
                manufacturer: 'AMD',
                brand: 'Ryzen',
                family: 'Ryzen 9',
                model: '5950X',
                stepping: 'Rev 0',
                revision: '',
                voltage: '',
                speed: FAKE_CPU_SPEED / 1000,
                speedMin: FAKE_CPU_SPEED / 1000,
                speedMax: FAKE_CPU_SPEED / 1000,
                cores: fakeData.cpuCores,
                physicalCores: fakeData.cpuCores,
                processors: 1,
                socket: 'AM4',
                cache: {
                    l1d: 32768 * fakeData.cpuCores, // Proportional to core count
                    l1i: 32768 * fakeData.cpuCores,
                    l2: 524288 * fakeData.cpuCores,
                    l3: 67108864 // Shared L3 cache
                }
            }),
            graphics: () => Promise.resolve({
                controllers: fakeGpuInfo,
                displays: []
            }),
            diskLayout: () => Promise.resolve(fakeDiskInfo),
            bios: () => Promise.resolve(fakeBiosInfo),
            motherboard: () => Promise.resolve(fakeMotherboardInfo),
            audio: () => Promise.resolve(fakeAudioDevices),
            usb: () => Promise.resolve(fakeUsbControllers),
            bluetoothDevices: () => Promise.resolve(fakeBluetoothInfo),
            battery: () => Promise.resolve(fakeBatteryInfo),
            osInfo: () => Promise.resolve({
                platform: fakeData.platform,
                distro: 'Ubuntu',
                release: fakeData.release,
                codename: 'Jammy Jellyfish',
                kernel: fakeData.release,
                arch: fakeData.arch,
                hostname: FAKE_HOSTNAME,
                codepage: 'utf8',
                logofile: 'ubuntu'
            }),
            networkInterfaces: () => Promise.resolve(Object.keys(fakeInterfaces).map(name => {
                const iface = fakeInterfaces[name][0];
                return {
                    iface: name,
                    ifaceName: name,
                    ip4: name === 'lo' ? '127.0.0.1' : FAKE_IP,
                    ip4subnet: iface.netmask,
                    ip6: name === 'lo' ? '::1' : '2001:0db8:85a3:0000:0000:8a2e:0370:7334',
                    ip6subnet: 'ffff:ffff:ffff:ffff::',
                    mac: iface.mac,
                    internal: iface.internal,
                    virtual: false,
                    operational: true,
                    type: 'Ethernet',
                    duplex: 'Full',
                    mtu: 1500,
                    speed: 1000,
                    dhcp: true,
                    dnsSuffix: '',
                    ieee8021xAuth: '',
                    ieee8021xState: '',
                    carrierChanges: 1
                };
            })),
            mem: () => Promise.resolve({
                total: fakeData.totalMemory,
                free: fakeData.totalMemory - Math.floor(fakeData.totalMemory * (0.3 + Math.random() * 0.4)), // 30-70% used
                available: fakeData.totalMemory - Math.floor(fakeData.totalMemory * (0.3 + Math.random() * 0.4)),
                active: Math.floor(fakeData.totalMemory * (0.3 + Math.random() * 0.4)),
                buffcache: Math.floor(fakeData.totalMemory * 0.1),
                swaptotal: Math.floor(fakeData.totalMemory * 0.5), // 50% of RAM as swap
                swapused: Math.floor(fakeData.totalMemory * 0.05) // 5% of RAM as used swap
            }),
            system: () => Promise.resolve({
                manufacturer: 'System manufacturer',
                model: 'System Product Name',
                version: 'System Version',
                serial: 'System Serial Number',
                uuid: FAKE_MACHINE_ID.substring(0, 32), // First half of our machine ID
                sku: 'SKU/Part Number',
                virtual: false,
                virtualHost: 'NA'
            }),
            time: () => Promise.resolve(fakeUptime),
        };
    }
    
    // computer-id library override (another common one)
    if (id === 'computer-id' || id.includes('computer-id')) {
        return {
            machineIdSync: () => FAKE_MACHINE_ID,
            machineId: async () => FAKE_MACHINE_ID
        };
    }
    
    // macaddress library override
    if (id === 'macaddress' || id.includes('macaddress')) {
        return {
            one: (callback) => callback(null, FAKE_MAC),
            all: (callback) => {
                const result = {};
                for (const [ifaceName, ifaceDetails] of Object.entries(fakeInterfaces)) {
                    if (ifaceDetails && ifaceDetails[0]) {
                        result[ifaceName] = ifaceDetails[0];
                    }
                }
                callback(null, result);
            }
        };
    }
    
    // system-architecture library override
    if (id === 'system-architecture' || id.includes('system-architecture')) {
        return () => ({
            platform: fakeData.platform,
            arch: fakeData.arch,
            type: fakeData.type
        });
    }
    
    // os-locale library override (sometimes used as part of fingerprinting)
    if (id === 'os-locale' || id.includes('os-locale')) {
        return () => Promise.resolve('en_US');
    }
    
    // hwid library override (if it exists)
    if (id === 'hwid' || id.includes('hwid')) {
        return {
            get: () => FAKE_MACHINE_ID
        };
    }
    
    // system-uuid library override
    if (id === 'system-uuid' || id.includes('system-uuid')) {
        return () => FAKE_MACHINE_ID.substring(0, 32);
    }
    
    // os-utils library override (sometimes used for system info)
    if (id === 'os-utils' || id.includes('os-utils')) {
        const originalModule = originalRequire.apply(this, arguments);
        return {
            platform: () => fakeData.platform,
            hostname: () => FAKE_HOSTNAME,
            uptime: () => fakeUptime.uptime,
            processUptime: () => fakeUptime.uptime,
            freemem: () => Math.floor(fakeData.totalMemory * (0.4 + Math.random() * 0.3)),
            totalmem: () => fakeData.totalMemory,
            cpus: () => fakeCpus.length,
            cpuUsage: () => 0.1 + Math.random() * 0.15, // 10-25%
            loadavg: () => [0.1 + Math.random() * 0.5, 0.1 + Math.random() * 0.5, 0.1 + Math.random() * 0.5],
            interfaces: () => fakeInterfaces
        };
    }

    return originalRequire.apply(this, arguments);
};

// Log the end of the spoof setup if logging is enabled
logSpoof('Hardware ID spoofing initialized successfully');
EOF

# Copy the template to the spoof file
cp "$TEMPLATE_FILE" "$SPOOF_FILE"

# Clean up temporary template
rm "$TEMPLATE_FILE"

echo ""
echo "New hardware fingerprint generated successfully!"
echo "File: $SPOOF_FILE"
echo "Backup: $BACKUP_FILE"
echo ""
echo "To use the new hardware ID, restart your Node.js application with:"
echo "  node -r $SPOOF_FILE your-application.js"
echo ""
echo "To test with logging enabled:"
echo "  HWID_SPOOF_LOGGING=true node -r $SPOOF_FILE -e 'console.log(\"New HWID active!\");'"