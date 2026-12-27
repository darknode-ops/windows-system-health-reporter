# Architecture

- `WindowsSystemHealthReporter.psm1`: module entry point and exports.
- `Private/`: internal logging, CIM safety wrapper, and health assessment logic.
- `Public/`: exported collection and report-generation commands.
- `Templates/`: reserved HTML template location.
- `tests/`: Pester unit and integration tests.

Collection is read-only. Data collection is separated from report serialization so callers can consume the returned PowerShell object directly.
