<div align="center">

# Alcor SD Card Reader for macOS

**A codeless IOKit profile for selected Alcor USB SD card readers on Hackintosh.**

[![Platform](https://img.shields.io/badge/platform-macOS-111827?logo=apple&logoColor=white)](https://github.com/doleanhh/AlcorSDCardReader)
[![Bootloader](https://img.shields.io/badge/bootloader-OpenCore-2563eb)](https://github.com/acidanthera/OpenCorePkg)
[![Verified reader](https://img.shields.io/badge/reader-AU6366-15803d)](profiles/AU6366.md)
[![License: MIT](https://img.shields.io/badge/license-MIT-0f766e)](LICENSE)

[**Installation**](docs/INSTALLATION_OCAT.md) · [**Compatibility**](#compatibility) · [**Porting**](docs/PORTING.md) · [**Contributing**](CONTRIBUTING.md)

</div>

> [!IMPORTANT]
> **Hardware-specific project, not a universal SD card reader driver.**
> The included AU6366 profile was validated on the maintainer's ASUS VivoBook M513UA-EJ710W with macOS Ventura 13.7.8 (`22H730`). Other setups require their own validation. **Do not install the included `SSDT-SDCR.aml` on a different machine.**

## Overview

Some internal USB SD card readers appear to macOS as ordinary USB mass-storage devices. This project provides a **codeless kext**—an IOKit `Info.plist` configuration, **not** an executable driver—to match the tested Alcor AU6366 reader to Apple's existing `AppleUSBCardReader` stack.

When the match succeeds, the reader can appear under **System Information → Card Reader** and use Apple's card-reader service classes. The underlying connection remains **USB**; the project does not convert the device into a PCI/SD host controller.

## Compatibility

| Reader / configuration | Evidence | Notes |
| :-- | :-- | :-- |
| **Alcor AU6366** · `058F:6366` | **Verified on the maintainer's setup** | ASUS VivoBook M513UA-EJ710W · Ryzen 7 5700U · macOS Ventura 13.7.8 (`22H730`). [Profile](profiles/AU6366.md) |
| **Alcor AU6366** · `058F:6366` on ASUS VivoBook X412DA | **Community-reported success; awaiting profile review** | Ryzen 3 3200U · reported macOS Tahoe 26.7.3. Different ACPI/PCI paths and modified kext configuration. [Report #2](https://github.com/doleanhh/AlcorSDCardReader/issues/2) |
| Other Alcor readers / configurations | **Not verified** | Collect reader identity and macOS test evidence before claiming support. |

A community report is **not** the same as a reviewed, bundled profile. See [reader profiles](profiles/README.md) for the accepted profile catalog.

## Getting started

1. **Identify the hardware.** Confirm the exact USB VID:PID, configuration, interface, and (where available) SCSI inquiry strings. Use the [Windows inventory guide](docs/WINDOWS_REPORT.md) or run `bash tools/probe-machine.sh` on macOS.
2. **Check the profile.** The bundled kext targets AU6366 (`058F:6366`) with the documented SCSI identity. A different reader needs its own validation; changing only VID/PID is not enough.
3. **Back up your EFI.** Follow the [step-by-step OpenCore / OCAT installation guide](docs/INSTALLATION_OCAT.md) to add the codeless kext and the **machine-specific** `acpi-path`.
4. **Review ACPI before adding an SSDT.** Check whether the target already provides `SRST` or `SPWR`, and whether the slot needs real reset/power sequencing. Read [Porting](docs/PORTING.md).
5. **Validate the result.** After reboot, confirm the Apple card-reader services, System Information entry, and card insertion, read, write, eject, and reinsertion.

> [!CAUTION]
> The included SSDT contains a **no-op `SRST`** scoped to the maintainer's ACPI namespace. It does not implement reset or power sequencing. Never copy it blindly, replace an existing method, or assume it is safe for another motherboard.

### Windows: quick read-only inventory

Run PowerShell from the repository root:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\windows\New-AlcorWindowsReport.ps1
```

The report is saved to your Desktop. It can help locate Alcor USB identities and candidate PCI topology, **but cannot verify macOS driver matching, SCSI inquiry strings, IORegistry ACPI paths, or SSDT safety**. See the [Windows report guide](docs/WINDOWS_REPORT.md).

## Repository layout

```text
AlcorSDCardReader.kext/      Codeless AU6366 IOKit matching profile
SSDT-SDCR.dsl               Machine-specific ACPI source example
SSDT-SDCR.aml               Compiled table for the original test machine only
profiles/                   Reviewed reader profiles and template
docs/                       Installation, porting, matching, and reporting
tools/probe-machine.sh      Read-only macOS probe
tools/windows/              Read-only Windows inventory tool
.github/                    Issue and pull-request templates
CONTRIBUTING.md             Contribution requirements
LICENSE                     MIT license
```

## Documentation

| I want to… | Read |
| :-- | :-- |
| Set up OpenCore with OCAT | [Installation guide](docs/INSTALLATION_OCAT.md) |
| Find supported reader identities | [Reader profile catalog](profiles/README.md) |
| Adapt the AU6366 profile to my computer | [Porting guide](docs/PORTING.md) |
| Investigate a different Alcor reader | [Adding a reader](docs/ADDING_A_READER.md) |
| Understand the matching mechanism | [IOKit matching explanation](docs/MECHANISM.md) |
| Collect hardware details on Windows | [Windows inventory guide](docs/WINDOWS_REPORT.md) |
| Report a result or submit a change | [Contributing guide](CONTRIBUTING.md) |

## Contributing

**Ported the configuration to another machine?** That's valuable even if it isn't ready to merge.

- Open a [reader report](https://github.com/doleanhh/AlcorSDCardReader/issues/new/choose) with the exact machine, USB/SCSI identity, macOS build, and validation results.
- For a **mergeable configuration**, fork the repository, put your machine-specific profile or documentation on a new branch, and open a pull request using the [PR template](.github/PULL_REQUEST_TEMPLATE.md). Keep the original verified machine configuration intact.
- Remove serial numbers, SMBIOS/MLB values, UUIDs, usernames, and unrelated EFI contents before sharing anything. **Do not upload a complete EFI folder.**

Maintainer-reviewed profiles should distinguish **reported**, **experimental**, and **verified** evidence. See [CONTRIBUTING.md](CONTRIBUTING.md) for the complete requirements.

## Limitations

- No executable kernel driver is provided; this project relies on Apple's existing, implementation-specific card-reader classes.
- A successful USB or SCSI identity match does not guarantee the reader works on another macOS version or hardware revision.
- A working port can require per-machine OpenCore device properties and a carefully reviewed SSDT.
- Windows-only detection cannot validate a working macOS configuration.

## License and references

Released under the [MIT License](LICENSE). Third-party driver names and trademarks belong to their owners.

- [Apple — IOKitPersonalities](https://developer.apple.com/documentation/bundleresources/information-property-list/iokitpersonalities)
- [Apple — Driver and Device Matching](https://developer.apple.com/library/archive/documentation/DeviceDrivers/Conceptual/IOKitFundamentals/Matching/Matching.html)
- [OpenCore Configuration](https://github.com/acidanthera/OpenCorePkg/blob/master/Docs/Configuration.tex)
