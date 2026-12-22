#!/bin/bash
# side: app
# The demo web app with hot reload in Chrome; talks to the demo backend on 8091
# (BACKEND_URL, playground model v5 4.3; start it with ../cyrodracs_demo/dev-app.sh start). Builds on ../cyrodracs_frontend (tools/prepare-build.sh);
# on exit the committed pubspec.lock is put back (prepare-build.sh --restore).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"
trap 'tools/prepare-build.sh --restore' EXIT
trap 'exit 130' INT TERM
tools/prepare-build.sh || exit 1
flutter run -d chrome --web-browser-flag "--no-sandbox" \
  --dart-define=BACKEND_URL="${BACKEND_URL:-http://localhost:8091}"
