# Naren Housing — Android app

Native Android app for **Naren Real Estate Agency** (narenhousing.com), Trichy.
Property listings, filters, saved properties, site-visit enquiries and contact — all
rendered by Flutter, with data pulled from the WordPress REST API.

Not a WebView wrapper: every screen is native Flutter, which is what Google Play
requires for a site-companion app.

## What it does

- **Home** — brand hero, search, live listing counts, call/WhatsApp shortcuts, latest listings.
- **Properties** — full list with text search plus status and property-type filters.
- **Detail** — photo gallery, property specs pulled from the listing body, description,
  call / WhatsApp / share actions.
- **Saved** — favourites stored on the device (`shared_preferences`).
- **About** — company story fetched from the site's About page.
- **Contact** — tap-to-call, WhatsApp, email, map, and an enquiry form that opens WhatsApp pre-filled.

Data source: `https://narenhousing.com/wp-json/wp/v2/property?_embed=1` (public).
Listing photos are read from each published property page, since the REST payload does not
include a gallery. The last good response is cached, so the app opens offline.

## Run and build

```bash
flutter pub get
flutter run -d chrome        # quick UI check in a browser
flutter build apk --release  # needs an x64 host or the CI workflow
flutter build appbundle --release
```

The Pi cannot compile Android binaries (no ARM64 Android engine artifacts), so release
builds run in GitHub Actions: `.github/workflows/android.yml` produces
`app-release.apk` and `app-release.aab` artifacts on every push to `main`.

## Release signing

1. Create an upload key (keep the file and passwords safe and backed up):
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (git-ignored):
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. For CI, add repository secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`,
   `KEY_ALIAS`. Without them the workflow still builds, signed with the debug key.

## Layout

```
lib/
  main.dart                  root shell, 5-tab navigation
  theme.dart                 brand palette (navy #0A1A26, gold #DFB02B)
  api/wp_api.dart            WordPress REST client + page image extraction
  models/property.dart       listing model, HTML flattening, specs parsing
  state/property_store.dart  listings, saved ids, offline cache
  screens/                   home, properties, detail, saved, about, contact
  widgets/                   cards, remote images, pills, action bar
test/property_test.dart      model, parsing and cache round-trip tests
```

## Play Store

See `docs/PLAY-STORE.md` for the publishing checklist.
