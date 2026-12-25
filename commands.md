# Packaging command
Replace the company backend address and public key (`publicKeyRawBase64` from the company backend's `GET /api/v1/config-public-key`, development only; for production, the public half of its `CONFIG_SIGNING_PRIVATE_KEY`).
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -CompanyBackendUrl "https://company.example.com" -ConfigPublicKey "PUBLIC_KEY_RAW_BASE64" -OutputDir "D:\path\to\Cash Client Setups"
```
# Build Command
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -CompanyBackendUrl "https://company.example.com" -ConfigPublicKey "PUBLIC_KEY_RAW_BASE64"
```
# Test build against a local company backend
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -CompanyBackendUrl "http://192.168.1.10:8080" -ConfigPublicKey "PUBLIC_KEY_RAW_BASE64" -AllowHttp
```
# Developer build (skips setup, one credit union backend)
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -ApiBaseUrl "http://192.168.1.10:8080" -CreditUnionName "Test Credit Union" -AllowHttp
```
# Run from IntelliJ without installing
``` bash
flutter run -d windows --dart-define=COMPANY_BACKEND_URL=http://localhost:8080 --dart-define=CONFIG_PUBLIC_KEY=PUBLIC_KEY_RAW_BASE64
```
