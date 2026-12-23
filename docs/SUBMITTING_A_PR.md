# Submitting a pull request

Thanks for helping expand AlcorSDCardReader to new hardware. **A tested, machine-specific port is welcome**, but it must not silently replace the maintainer's verified configuration.

## From a working reader report to a PR

1. **Fork** [doleanhh/AlcorSDCardReader](https://github.com/doleanhh/AlcorSDCardReader/fork).
2. Create a descriptive branch, for example `profiles/au6366-x412da`.
3. Add a **separate machine profile** documenting your hardware, USB/SCSI identity, macOS build, PCI and IORegistry paths, and complete card tests. Refer to [the profile template](../profiles/READER_PROFILE_TEMPLATE.md).
4. If you needed a modified kext or SSDT, include its **source and explanation** separately from the original setup. Explain every changed IOKit key. For an SSDT, include `.dsl` source, its scope, and evidence that it does not replace an existing reset or power method.
5. Check all logs, screenshots, and attachments for identifying data. Do **not** upload your complete EFI or an unredacted `config.plist`.
6. Open a pull request against `main` and complete the [PR template](../.github/PULL_REQUEST_TEMPLATE.md). Link the original reader-report issue if one exists.

## What maintainers look for

| Check | Why it matters |
| :-- | :-- |
| Exact USB and SCSI identity | Similar product names do not guarantee identical IOKit matching. |
| Machine-specific paths isolated | A PCI/ACPI path from one laptop may be wrong or unsafe on another. |
| Source for modified files | Reviewers need to understand and reproduce the changes. |
| Explicit validation results | Reported, experimental, and verified setups must not be confused. |
| Redacted evidence | Logs and EFI files can expose unique identifiers. |

If you cannot create a PR, **leave the report issue open and share the configuration details there**. A maintainer may help turn the report into a reviewed profile, with attribution. A report alone does not automatically become a verified bundled configuration.

See [CONTRIBUTING.md](../CONTRIBUTING.md), [Porting](PORTING.md), and [Adding a reader](ADDING_A_READER.md).
