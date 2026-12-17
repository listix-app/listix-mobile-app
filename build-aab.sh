#!/bin/bash
set -euo pipefail

: "${API_BASE_URL:?Set API_BASE_URL before building, e.g. API_BASE_URL=https://api.example.com ./build-aab.sh}"
: "${ADMOB_APP_ID:?Set ADMOB_APP_ID (production AdMob app ID, ca-app-pub-XXXX~YYYY)}"
: "${ADMOB_BANNER_ID:?Set ADMOB_BANNER_ID (production banner ad unit ID, ca-app-pub-XXXX/YYYY)}"
: "${ADMOB_INTERSTITIAL_ID:?Set ADMOB_INTERSTITIAL_ID (production interstitial ad unit ID, ca-app-pub-XXXX/YYYY)}"

PACKAGE_NAME="com.nmenag.listix" flutter build appbundle --flavor preview --release \
  --dart-define=APP_ENV=preview \
  --dart-define=API_BASE_URL="$API_BASE_URL"

PACKAGE_NAME="com.nmenag.listix" flutter build appbundle --flavor prod --release \
  --build-number=2 \
  --build-name=1.0.0 \
  --dart-define=APP_ENV=prod \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=ADMOB_APP_ID="$ADMOB_APP_ID" \
  --dart-define=ADMOB_BANNER_ID="$ADMOB_BANNER_ID" \
  --dart-define=ADMOB_INTERSTITIAL_ID="$ADMOB_INTERSTITIAL_ID"


  PACKAGE_NAME="com.nmenag.listix" flutter build appbundle --flavor prod --release \
        --build-number=13 \
        --build-name=1.0.2 \
        --dart-define=APP_ENV=prod \
        --dart-define=API_BASE_URL="https://listix-worker.onrender.com" \
        --dart-define=ADMOB_APP_ID="ca-app-pub-8163282310843834~5294771159" \
        --dart-define=ADMOB_BANNER_ID="ca-app-pub-8163282310843834/7050620239" \
        --dart-define=ADMOB_INTERSTITIAL_ID="ca-app-pub-8163282310843834/4035950794"
