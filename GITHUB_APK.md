# GitHub Actions से APK बनाना (Godot install किए बिना)

इस सेटअप में APK **GitHub के cloud runner** पर बनता है, जहाँ Godot 4.7.2 + Android SDK
पहले से हैं (Docker image `barichello/godot-ci:4.7.2`)। तुम्हारे PC पर सिर्फ **Git** चाहिए
(जो पहले से इंस्टॉल है) और एक **GitHub account**।

## 1. GitHub पर repo बनाओ

1. https://github.com/new खोलो
2. नाम दो: `GridBloom`
3. Private या Public कोई भी
4. **Create repository** दबाओ (README/gitignore add मत करो)

## 2. कोड push करो

PowerShell में `C:\Users\ASUS\GridBloom` में जाकर (अपना username डालो):

```powershell
cd C:\Users\ASUS\GridBloom
git remote add origin https://github.com/<YOUR_USERNAME>/GridBloom.git
git branch -M main
git push -u origin main
```

पहली बार push पर GitHub login/Personal Access Token मांगेगा।
(Token: GitHub → Settings → Developer settings → Personal access tokens → repo scope)

## 3. APK build चलाओ

Push होते ही build अपने आप शुरू हो जाएगा। या manually:
- GitHub repo → **Actions** tab → **Build Android APK** → **Run workflow**

Build में ये steps चलते हैं:
1. Godot 4.7.2 version check
2. Export templates install
3. Project import
4. Logic tests (5 tests)
5. Debug keystore बनाना
6. APK export
7. APK को artifact के रूप में upload

## 4. APK download करो

- Actions → latest run → नीचे **Artifacts** → **GridBloom-debug-apk** download
- ZIP खोलो, अंदर `GridBloom.apk` मिलेगा
- फोन में transfer करके install करो (Unknown sources allow करना)

## 5. Approval gate (जैसा तुमने कहा)

हर build से पहले manual approval चाहिए तो:

1. Repo → **Settings → Environments → New environment**
2. नाम: `apk-build` (workflow में यही लिखा है)
3. **Required reviewers** → अपना account add करो
4. Save

अब जब भी build trigger होगा, तुम्हें approve करना पड़ेगा — बिना approval build नहीं चलेगा।

## 6. Branch protection (optional)

Settings → Branches → Add branch protection rule:
- Branch: `main`
- Require pull request before merging
- Require status checks to pass (build-apk)

इससे `main` पर सीधा push नहीं होगा, सिर्फ PR + approval से merge होगा।

## 7. Release APK (बाद में)

Debug APK Play Store पर upload नहीं होता। Play Store के लिए **AAB + release keystore** चाहिए।
तब `build-apk.yml` में `--export-debug` की जगह `--export-release` और release keystore
(secrets में) use करना होगा। यह अलग step है — पहले debug APK test करो।

## Important notes

- हर build पर नया debug keystore बनता है, इसलिए update install के लिए पुराना app uninstall करना पड़ सकता है।
- `build/`, `.godot/`, `debug.keystore` git में नहीं जाते (.gitignore में हैं)।
- Package ID: `com.gridbloom.blockpuzzle`
- App name: `GridBloom`
