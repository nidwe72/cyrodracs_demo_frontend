# cyrodracs demo: web app

The web app of the **cyrodracs demo**, a small contact book on the cyrodracs
framework (backend: the sibling repo `cyrodracs_demo`). It is a thin Flutter
application: all screens come from the framework library
[cyrodracs_frontend](https://github.com/nidwe72/cyrodracs_frontend); this repo
holds only `lib/main.dart` (`runCyrodracsApp(fallbackName: 'cyrodracs demo')`),
`web/` (page title, manifest, icons) and the scripts to build it. It has the
same shape as photracs' web app `photracs_frontend`.

## How the app gets the library

- `pubspec.yaml` names a **release tag** of the library
  (`git: url: …/cyrodracs_frontend.git, ref: v0.10.0`). A clone builds on that
  released version.
- `pubspec.lock` is **committed**, resolved against that tag: a fresh clone
  builds with a plain `flutter pub get` and gets the tested versions.
- For local work an ignored `pubspec_overrides.yaml` points the dependency
  to the sibling folder `../cyrodracs_frontend`, so the app builds on the
  library's working copy without network. `tools/prepare-build.sh` writes it
  when it is missing and the library folder exists, copies the library's
  committed `pubspec.lock` and runs `flutter pub get`. That rewrites the lock;
  `tools/prepare-build.sh --restore` (called after every build by the scripts
  below) puts the committed one back. Never commit `pubspec_overrides.yaml`
  or an override build's lock.
- After moving `pubspec.yaml` to a new library tag, `tools/update-lock.sh`
  regenerates the lock against it (offline, through `file://` to
  `../cyrodracs_frontend`, so it works before the tag is pushed); commit both.
- The tag is the **framework version**: the backend `../cyrodracs_demo/pom.xml`
  names the same `vX.Y.Z` of the framework backend.

## Running

- Daily use: `../cyrodracs_demo/dev-app.sh start` builds this app and serves
  it on port 8384 together with the demo backend on 8091
  (`http://localhost:8384`).
- `./start-frontend.sh`: hot reload in Chrome, talks to the demo backend on
  8091 (`BACKEND_URL` to change it).
- `flutter test` (after `tools/prepare-build.sh`): smoke test (fallback name
  without a backend).

The browser tab and the app bar show the backend's configured name
(`cyrodracs.app.name`, `cyrodracs demo`); the same name is the fallback until
it answers.
