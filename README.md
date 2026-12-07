# Naren Estate Agencies for Android

The Android app opens the live [Naren Estate Agencies website](https://narenhousing.com/)
in Android WebView. Website content and design changes appear as pages reload
through the site's normal HTTP caching rules. The Android activity provides back
navigation, a file picker, external links and an error screen with retry.

## Android build

Use JDK 17 and Android SDK 36.

```sh
./android/gradlew -p android :app:assembleRelease :app:bundleRelease
```

The APK is under `android/app/build/outputs/apk/release/`. The Google Play AAB
is under `android/app/build/outputs/bundle/release/`.

For Play uploads, set the upload key path and credentials in
`android/key.properties`, which is ignored by Git. A relative `storeFile` is
resolved from the `android` directory.

```properties
storeFile=upload-keystore.jks
storePassword=...
keyPassword=...
keyAlias=upload
```

CI builds a test APK with the debug key when signing secrets are absent.
To build a Play upload in CI, configure `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`,
`KEY_PASSWORD` and `KEY_ALIAS`. Keep the upload key and credentials backed up.

See the [Google Play release checklist](docs/PLAY-STORE.md).
