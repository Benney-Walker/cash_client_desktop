# Packaging command
Replace the address with the backend this build should talk to.
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -ApiBaseUrl "https://api.example.com" -OutputDir "D:\path\to\Cash Client Setups"
```
# Build Command
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -ApiBaseUrl "https://api.example.com"
```
# Test build against a local backend
``` bash
powershell -ExecutionPolicy Bypass -File installer\build_installer.ps1 -ApiBaseUrl "http://192.168.1.10:8080" -AllowHttp
```
