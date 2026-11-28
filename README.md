# SignalMeter 2.5.0 / Signal Meter Firebase 1.14.0

## What's new

- More → Satellite Finder: rear camera, Clarke Belt, GPS, manual satellite/observer location, SNR/dB, true azimuth, elevation, estimated skew and Save Photo.
- Auto selects the orbital slot of the currently tuned DVB-S service. Use Manual if no satellite can be identified from the receiver.
- Local Network and Original Local: Play on VLC in Signal and More. Requires VLC for Android, a reachable receiver and a supported stream.
- Internet: one authenticated Receiver Screenshot with Save Screenshot. No VLC streaming over Firebase.
- Existing saved profiles, meter modes, scroll restoration, orientation and Positioner behavior are retained.

Install the APK over SignalMeter 2.4.1 signed with the same key. Open More and choose Satellite Finder. Grant camera and foreground location permission; the compass is approximate, so calibrate away from metal and fine-tune with SNR. Images are saved on demand to Pictures/SignalMeter. Camera and GPS data never go to the relay.

## Receiver (DreamOS/Open)

Upload the two receiver packages and install-signalmeter.sh to the main branch of SatEnigmaFinder at its root. Then use one command on either image:

```sh
wget -O /tmp/sm.sh https://raw.githubusercontent.com/xximhxx/SatEnigmaFinder/main/install-signalmeter.sh && sh /tmp/sm.sh
```

Restart the Enigma2 interface. Alternatively install the included DEB with dpkg -i on DreamOS, or IPK with opkg install on Open. The installer checks the package SHA-256 before installation. Existing profiles and configuration are retained.

## Firebase

The new app does not need a Hosting deployment for its UI. Its APK bundles the web client. Internet receiver screenshot and the explicit orbital-position field require the updated Realtime Database rules and receiver 1.14.0. An empty/old relay is not configured by the APK. See DEPLOY-AR.txt in the Firebase deployment ZIP for the existing project, with a backup and baseline-match check.

The screenshot uses the receiver's existing /usr/bin/grab; if its decoder cannot capture video or the utility is absent, the feature may be unavailable. LAN screenshots continue to use OpenWebif.

## Verification

The release build is signed with the same certificate as 2.4.1. Flutter, Java geometry, Python 3 and Python 2.7 unit tests, mocked Android bridge/browser regression tests, Firebase emulator authorization/integration, and archive structure checks were performed. Real phone camera, GPS/compass alignment, actual VLC playback, motor movement, receiver screenshot and live Firebase deployment require target-device testing.
