# Database and application configuration example

Use placeholders only. Do not put actual passwords, tokens, or session cookies in this file or Git.

## Known local finals application settings

| Variable | Example / placeholder | Purpose |
|---|---|---|
| `DB_URL` | `jdbc:mysql://127.0.0.1:3307/infoman1_vetclinic_finals?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC` | JDBC connection |
| `DB_USERNAME` | `capstone_app` | Restricted runtime user used in the local finals setup |
| `DB_PASSWORD` | `<SET_LOCALLY_NOT_IN_GIT>` | Runtime database secret |
| `SESSION_COOKIE_SECURE` | `false` for local HTTP; `true` for HTTPS | Secure cookie setting |

The Week 17 INFOMAN1 release setup also referenced a separate release-source schema/account combination (`infoman1_vetclinic_release_source`, `capstone_release_app`, and `capstone_release_report`). Do not confuse these with the local WEBDEV2 finals schema/user. Verify the exact account host and grants using the actual INFOMAN1 release scripts.

## PowerShell setup for local app

```powershell
$env:DB_URL = "jdbc:mysql://127.0.0.1:3307/infoman1_vetclinic_finals?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
$env:DB_USERNAME = "capstone_app"
$env:SESSION_COOKIE_SECURE = "false"

$secure = Read-Host "MySQL runtime password" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $env:DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}
```

Set `DB_PASSWORD` again when opening a new PowerShell window. The password must not appear in a command literal, screenshot, video, source file, or Git commit.

For a hosted HTTPS deployment, set the secure cookie option appropriately and verify CSRF/session behavior on the deployed origin.
