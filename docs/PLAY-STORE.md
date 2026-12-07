# Google Play release

**Naren Estate Agencies** · `com.narenhousing.app` · 1.0.2 (version code 3)

## Build and upload

Upload the signed Android App Bundle from `dist/naren-estate-agencies-1.0.2.aab`
to Play Console. The APK in the same folder is for direct installation and
testing. Play App Signing generates and signs the APKs distributed by Google
Play. Keep an encrypted backup of the upload keystore and its passwords. For
an existing Play listing, the bundle must use that listing's registered upload
key and a version code higher than any previous upload.

[App bundles](https://developer.android.com/studio/publish/upload-bundle) ·
[Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756)

## Main store listing

- App name — Naren Estate Agencies
- Category — House & Home
- Support email — narenestateagency@gmail.com
- Website — https://narenhousing.com/
- Privacy policy — https://narenhousing.com/privacy-policy-2/
- Short description — Browse, save and enquire about properties in Trichy

**Full description**

Browse the Naren Estate Agencies website on Android. Explore property listings
in and around Trichy, view listing photos and details, and contact the agency
about properties and site visits.

Use the 512 × 512 app icon, 1024 × 500 feature graphic, and two phone
screenshots captured from the live website inside the Android release. These
are in `dist/play-listing/` and the versioned listing archive.

[Store assets](https://support.google.com/googleplay/android-developer/answer/9866151)

## App content and review

- App access — Check which website flows are available to guests. Supply working
  reviewer credentials if any app functionality is restricted to an account.
- Ads, content rating and target audience — Complete these declarations based on
  the Android app and the live website shown in it.
- Privacy policy — Include the Android app in the public policy. The app shows
  the site's privacy link in its existing website footer. See
  [privacy-policy.md](privacy-policy.md) for draft wording.
- Data safety — Include data collected or shared through the embedded website,
  including enquiry forms and any analytics or other third-party services in use.
- Account deletion — If users can create an account from the app, provide
  account deletion access in the app and on the web, and add the web link in
  Play Console.

Publish with the website owner's or administrator's permission. Google Play
also checks that the website provides a stable, usable mobile experience. In
reviewer notes, identify the website and explain how to browse listings and
find the enquiry form.

[Developer Program Policy](https://support.google.com/googleplay/android-developer/answer/18265346) ·
[Data safety](https://support.google.com/googleplay/android-developer/answer/10787469) ·
[Account deletion](https://support.google.com/googleplay/android-developer/answer/13327111) ·
[App content](https://support.google.com/googleplay/android-developer/answer/9859455) ·
[Target API](https://support.google.com/googleplay/android-developer/answer/11926878)

## Release track

Start with Play Console internal testing and check the Play-installed build on
a phone. Personal developer accounts created after November 13, 2023 need a
closed test with at least 12 opted-in testers for 14 consecutive days, followed
by a production access application. Submit the production release for Google's
review once the listing and declarations are complete.

[Testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465)
