# Contributing

1. Open an issue describing the problem or proposed change.
2. Keep changes focused and preserve read-only behavior.
3. Add or update Pester tests for changed behavior.
4. Run PSScriptAnalyzer and Pester locally.
5. Do not commit machine-specific reports, logs, secrets, or personal data.

## Local checks

```powershell
Install-Module Pester -MinimumVersion 5.0 -Scope CurrentUser
Install-Module PSScriptAnalyzer -Scope CurrentUser
Invoke-Pester ./tests
Invoke-ScriptAnalyzer -Path ./src -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
```
