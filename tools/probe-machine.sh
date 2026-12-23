#!/bin/bash
# Read-only inventory for diagnosing the Alcor card-reader profile.
# Run with: bash tools/probe-machine.sh

set -u

if [ "$(uname -s)" != "Darwin" ]; then
    echo "This script requires macOS (ioreg and system_profiler)." >&2
    exit 1
fi

print_section() {
    printf '\n== %s ==\n' "$1"
}

report_macos() {
    print_section "macOS"
    sw_vers
}

report_usb_identity() {
    print_section "USB devices and reader identity"
    echo "Shows USB node names and selected identity/port properties; serial numbers are omitted."
    /usr/sbin/ioreg -p IOUSB -w0 -l 2>/dev/null | /usr/bin/awk '
        index($0, "+-o ") { current = $0 }
        /"(idVendor|idProduct|bConfigurationValue|bInterfaceNumber|USB Vendor Name|USB Product Name|locationID|UsbConnector)"[[:space:]]*=/ {
            if (current != "" && current != printed) {
                print current
                printed = current
            }
            print
        }
    '
}

report_acpi_methods() {
    print_section "ACPI controller paths and reset/power methods"
    /usr/sbin/ioreg -lw0 -p IOACPIPlane -r -c IOACPIPlatformDevice 2>/dev/null |
        /usr/bin/grep -E '"(name|acpi-path|_ADR|SRST|SPWR)"' || true
}

report_acpi_properties() {
    print_section "acpi-path properties visible in the IOService plane"
    /usr/sbin/ioreg -lw0 -p IOService -r 2>/dev/null |
        /usr/bin/grep -B 5 '"acpi-path" =' || true
}

report_card_reader_services() {
    print_section "Apple card-reader service registry entries"
    for service_class in \
        com_apple_driver_AppleUSBCardReaderInterfaceNub \
        com_apple_driver_AppleUSBCardReaderDriverNub \
        com_apple_driver_AppleUSBCardReaderUMC \
        com_apple_driver_AppleUSBCardReaderSBC
    do
        echo "-- ${service_class} --"
        /usr/sbin/ioreg -lw0 -p IOService -r -c "$service_class" 2>/dev/null |
            /usr/bin/grep -E '"(IOClass|IOProbeScore|idVendor|idProduct|Vendor Identification|Product Identification)"' || true
    done
}

report_card_reader() {
    print_section "Card Reader report"
    /usr/sbin/system_profiler SPCardReaderDataType 2>/dev/null || true
}

# Keep the report order stable for existing diagnostic workflows.
report_macos
report_usb_identity
report_acpi_methods
report_acpi_properties
report_card_reader_services
report_card_reader

echo
echo "Review this output and remove identifying hardware details before sharing it publicly."
