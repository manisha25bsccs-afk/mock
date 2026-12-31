# apk/

Release APKs are copied here after a build. Generated artifacts — do not edit by hand.

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\groom_go-1.0.0.apk
```
