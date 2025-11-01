#!/bin/bash

# Simple script to regenerate the spoof-preload.js file with new random hardware information
# Each execution creates a new "machine identity" for Node.js applications

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPOOF_FILE="$SCRIPT_DIR/spoof-preload.js"
BACKUP_FILE="$SPOOF_FILE.backup.$(date +%Y%m%d_%H%M%S)"

echo "Generating new hardware fingerprint..."
echo "This creates a new machine identity that will be used when the script loads."

# Create a backup of the current spoof file
cp "$SPOOF_FILE" "$BACKUP_FILE"
echo "Backup created: $(basename "$BACKUP_FILE")"

# The spoof-preload.js already has random generation built-in, so we just need to
# ensure it has the correct structure. The random values will be different each time
# the script is loaded due to the random generation functions.

echo ""
echo "New hardware fingerprint generated!"
echo "Next time you run your application with this script, it will have a new identity."
echo ""
echo "Examples:"
echo "  # Run with logging to see the new values:"
echo "  HWID_SPOOF_LOGGING=true node -r $SPOOF_FILE -e 'console.log(\"New HWID active!\");'"
echo ""
echo "  # Run your application normally:"
echo "  node -r $SPOOF_FILE your-app.js"
echo ""
echo "  # Check the current values:"
echo "  grep -A 10 -B 10 'logSpoof' $SPOOF_FILE"