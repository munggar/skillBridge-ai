#!/usr/bin/env bash
set -Eeuo pipefail

# Vercel build entrypoint for the Flutter Web application.
# Only public Supabase client settings are passed to the browser bundle.
: "${SUPABASE_URL:?Set SUPABASE_URL in Vercel Project Environment Variables}"
: "${SUPABASE_PUBLISHABLE_KEY:?Set SUPABASE_PUBLISHABLE_KEY in Vercel Project Environment Variables}"

if [[ "$SUPABASE_URL" != https://*.supabase.co ]]; then
  echo "SUPABASE_URL must be the HTTPS Supabase project URL."
  exit 1
fi

if [[ "$SUPABASE_PUBLISHABLE_KEY" != sb_publishable_* ]]; then
  echo "SUPABASE_PUBLISHABLE_KEY must be a Supabase publishable key."
  exit 1
fi

FLUTTER_HOME="${FLUTTER_HOME:-$HOME/.cache/flutter}"
if [[ ! -x "$FLUTTER_HOME/bin/flutter" ]]; then
  mkdir -p "$(dirname "$FLUTTER_HOME")"
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/bin:$PATH"
flutter config --no-analytics
flutter --version
flutter pub get
flutter build web --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY" \
  --dart-define=REQUIRE_BACKEND=true

test -s build/web/index.html
test -s build/web/main.dart.js
grep -Fq "$SUPABASE_URL" build/web/main.dart.js
grep -Fq "$SUPABASE_PUBLISHABLE_KEY" build/web/main.dart.js

echo "Flutter Web build completed and public backend configuration verified."
