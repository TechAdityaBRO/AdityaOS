BeforeAll { $repoRoot = Split-Path -Parent $PSScriptRoot }
Describe 'AdityaOS configuration' {
    It 'passes configuration validation' {
        { & (Join-Path $repoRoot 'scripts/Test-Configuration.ps1') -RepositoryRoot $repoRoot } | Should -Not -Throw
    }
    It 'keeps required security protections enabled' {
        $s = Get-Content (Join-Path $repoRoot 'config/security.json') -Raw | ConvertFrom-Json
        $s.preserveSecureBootCompatibility | Should -BeTrue
        $s.preserveTpmRequirements | Should -BeTrue
        $s.disableSecurityMitigations | Should -BeFalse
        $s.removeDefender | Should -BeFalse
        $s.removeFirewall | Should -BeFalse
        $s.bypassActivation | Should -BeFalse
    }
}
