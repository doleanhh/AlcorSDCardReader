/*
 * SSDT-SDCR.dsl
 *
 * ACPI companion for the original ASUS VivoBook M513UA-EJ710W setup.
 *
 * SRST is a no-op for this tested internal USB slot. It performs no reset
 * or power sequencing and must never replace a real firmware method.
 *
 * Porting: inspect the target ACPI namespace, check for existing SRST/SPWR
 * methods, confirm hardware requirements, and match the scope to OpenCore's
 * per-machine acpi-path before compiling a separate table.
 *
 * Build: iasl -ve SSDT-SDCR.dsl
 */

DefinitionBlock ("", "SSDT", 2, "ACDT", "SDCRDR", 0x00000000)
{
    Scope (\_SB.PCI0.GP17.XHC1)
    {
        Method (SRST, 0)
        {
            Return (Zero)
        }
    }
}
