# Play Store publishing checklist — Naren Housing

Package id: `com.narenhousing.app` · App name: **Naren Housing** · Version: 1.0.0 (1)

## 1. What only the owner can do

| Item | Why | Cost |
| --- | --- | --- |
| Google Play Console account | Publishing under the agency's name | $25 one-time |
| Identity verification (personal or organisation) | Google checks ID + address; organisation accounts also need a D-U-N-S number | few days |
| Privacy policy at a public URL | Required by Play, must be reachable without login | free |
| Signed release keystore, stored safely | Required for updates; if lost, the app cannot be updated | free |

## 2. Build output to upload

- `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`
- Upload the **AAB**, never the APK. Play generates per-device APKs from it.
- The APK from `flutter build apk --release` is only for testing on a phone or for a direct download link.

## 3. Store listing assets

- App icon 512×512 PNG (32-bit, no transparency) — can be generated from `assets/logo.png`.
- Feature graphic 1024×500 PNG/JPG.
- At least 2 phone screenshots (min 320 px, 16:9 or 9:16).
- Short description ≤ 80 characters; full description ≤ 4000 characters.
- Category: House & Home (or Lifestyle). Contact email, website, phone.

## 4. Declarations in Play Console

- **Data safety**: the app reads public listings over HTTPS and stores saved properties
  locally. No account, no analytics, no ads, no third-party SDKs collecting data.
  Nothing is transmitted to the developer. WhatsApp / phone / email open only when the user taps.
- **Content rating questionnaire**: no user-generated content, no ads, no purchases.
- **App access**: no login required — declare "all functionality available without restrictions".
- **Ads**: no.
- **Government / news / health**: no.

## 5. Testing requirement (new personal accounts)

New personal developer accounts must run a **closed test with at least 12 testers for 14
consecutive days** before production release is unlocked. Organisation accounts are exempt.
Plan for this before announcing a launch date.

## 6. Rejection risks already handled

Play rejects apps that are "a website in a wrapper". This app avoids that:

- native navigation, native lists, native detail pages and filters (no WebView anywhere);
- on-device saved properties and an offline cache;
- native share sheet and platform intents for call, WhatsApp, email, maps.

Keep it that way: adding more native value (push notifications for new listings, an EMI
calculator, an enquiry history) makes the listing stronger still. A pure WebView rewrite
would put the listing at risk.

## 7. Order of operations

1. Create the upload keystore (see README) and back it up — two copies, offline.
2. Add the four keystore secrets to the GitHub repo → CI builds a signed AAB.
3. Create the Play Console account, complete identity verification.
4. Create the app in Play Console with package id `com.narenhousing.app`.
5. Fill store listing, data safety, content rating, app access.
6. Upload the AAB to **internal testing**, install via the test link, verify on real phones.
7. Promote to closed testing (12 testers / 14 days if a personal account).
8. Promote to production, submit for review.
