# Release Signing and Android App Bundle Preparation

**Status:** plan only. No signing key, password or credential was generated, committed or published in this task. The Android repository was not modified.

---

## 1. APK vs AAB

| | APK | AAB |
|---|---|---|
| What it is | A directly installable package | A publishing format that Google Play splits per device |
| Play requirement | Not accepted for new apps (new apps must use AAB) | Required for new Play apps |
| Signing | Signed with the app’s key | Signed with the upload key, then re-signed by Play App Signing |
| Use here | Private GitHub test builds | Future Play release |

The current workflows build **debug APKs**. That is useful for private testing but is not a Play release.

---

## 2. Current repository state

- `app/build.gradle.kts` defines a `ciInstall` signing config using `app/ci-debug.keystore`, alias `biyas-ci`, with a test password committed in the build file.
- Both `debug` and `release` use that config.
- `release` has `isMinifyEnabled = false`.
- `.github/workflows/build-apk.yml` runs unit tests and `assembleDebug`, uploading a debug APK artifact.
- `.github/workflows/release-apk.yml` builds another **debug** APK and attaches it to a GitHub Release.
- No `bundleRelease` step, no upload-key secret, no Play App Signing enrolment.

**Do not use the CI test key for Google Play.** Do not remove it until the test distribution path is replaced, and do not commit a production key.

---

## 3. Required signing setup (for approval)

1. **Generate an upload key** on a trusted machine:

```bash
keytool -genkeypair -v -keystore biyas-upload.jks -alias biyas-upload \
  -keyalg RSA -keysize 4096 -validity 10000
```

2. Store the `.jks` outside the repository, in an encrypted vault with an offline backup.
3. Add repository secrets (names are suggestions, not yet created):

| Secret | Value |
|---|---|
| `BIYAS_UPLOAD_KEYSTORE_BASE64` | base64 of the `.jks` |
| `BIYAS_UPLOAD_STORE_PASSWORD` | keystore password |
| `BIYAS_UPLOAD_KEY_ALIAS` | `biyas-upload` |
| `BIYAS_UPLOAD_KEY_PASSWORD` | key password |

4. In a future Android change (not made here), add a release signing config that reads these values from the environment and fails if they are missing.
5. Build a signed bundle:

```bash
./gradlew bundleRelease
```

Output: `app/build/outputs/bundle/release/app-release.aab`.
6. Verify the AAB signature and contents with `jarsigner -verify` and Android Studio’s **Build → Analyze APK/AAB**.
7. Enrol in **Play App Signing** on the first upload and follow Play Console’s upload-key instructions.
8. Store the Play App Signing recovery material securely. Losing the upload key can be recovered through Play support; losing the Play signing key without enrolment recovery is catastrophic.

---

## 4. Proposed release workflow (not implemented)

Do not add this to the Android repository until the owner approves the signing approach and secrets.

```yaml
name: Build signed Android App Bundle

on:
  workflow_dispatch:
    inputs:
      version_name:
        required: true
      version_code:
        required: true

jobs:
  bundle:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: 17
      - uses: android-actions/setup-android@v3
      - name: Decode upload key
        run: |
          mkdir -p keystore
          echo "${{ secrets.BIYAS_UPLOAD_KEYSTORE_BASE64 }}" | base64 -d > keystore/upload.jks
      - name: Build bundle
        env:
          BIYAS_STORE_FILE: keystore/upload.jks
          BIYAS_STORE_PASSWORD: ${{ secrets.BIYAS_UPLOAD_STORE_PASSWORD }}
          BIYAS_KEY_ALIAS: ${{ secrets.BIYAS_UPLOAD_KEY_ALIAS }}
          BIYAS_KEY_PASSWORD: ${{ secrets.BIYAS_UPLOAD_KEY_PASSWORD }}
        run: ./gradlew bundleRelease --no-daemon
      - uses: actions/upload-artifact@v4
        with:
          name: biyas-release-aab
          path: app/build/outputs/bundle/release/*.aab
      - name: Remove key material
        if: always()
        run: rm -rf keystore
```

This is a proposal, not a committed workflow. It also assumes the Gradle file has been updated to read the environment variables.

---

## 5. Versioning

- `versionCode` must increase for every Play upload. Current value: **9**.
- `versionName` should be a user-visible semantic version. Current value: **1.4.0**.
- Do not reuse a version code, even for a rejected upload.
- Keep a release log mapping versionName/versionCode to commit and Play track.

---

## 6. Pre-upload checks

- [ ] targetSdk/compileSdk meet the current Play requirement (API 36 from 31 Aug 2026).
- [ ] Release build uses the upload key, not `ci-debug.keystore`.
- [ ] AAB is signed and verified.
- [ ] Version code incremented.
- [ ] Unit tests pass.
- [ ] No debug logging of secrets or personal data.
- [ ] No test keys or credentials in the repository or bundle.
- [ ] Permissions and Data Safety declarations match the build.
- [ ] ProGuard/R8 decision reviewed (currently minify disabled; enabling it needs testing).
- [ ] 64-bit and 16 KB page-size compatibility checked if native libraries are added.
- [ ] Play App Signing enabled.
- [ ] Internal testing track used before closed/production.

---

## 7. Cost and ownership

- Generating a key is free.
- Google Play’s developer registration fee is a one-time fee (currently US$25), paid by the owner; it has not been paid here.
- Play App Signing is free.
- Do not purchase a signing service or hardware token without approval.

---

## 8. What was deliberately not done

- No production keystore generated.
- No password or base64 secret written to disk in the repository.
- No modification to `app/build.gradle.kts` or the Android workflows.
- No AAB uploaded anywhere.
- No Play Console configuration changed.
