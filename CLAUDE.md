# cyrodracs_demo_frontend

Thin Flutter web app of the cyrodracs demo (backend `../cyrodracs_demo`) on
the framework library `../cyrodracs_frontend`; a copy of the shape of
`../photracs_frontend` (playground model v5 4.1). Only `lib/main.dart`,
`web/`, `start-frontend.sh`, `tools/` and a smoke test live here; screens and
widgets belong in the library.

- The app depends on a library **tag** (`pubspec.yaml`, `ref: vX.Y.Z`, the
  same version as the backend's framework). `pubspec.lock` is committed,
  resolved against the tag; never commit `pubspec_overrides.yaml` (path
  `../cyrodracs_frontend`) or an override build's lock (path source):
  `tools/prepare-build.sh --restore` puts the committed one back. New tag:
  `tools/update-lock.sh`, commit both.
- Build/run: `../cyrodracs_demo/dev-app.sh start` (web 8384, backend 8091).
  Flutter SDK: `/home/nidwe72/development/flutter`.
- Plan: `parley/projects/cyrodracs/cyrodracs-demo/` (model-v5, plan-final).

Workspace overview: `../CLAUDE.md`.
