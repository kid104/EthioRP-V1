#!/usr/bin/env bash

set -e

echo "Installing Flutter SDK..."

git clone https://github.com/flutter/flutter.git \
  --depth 1 \
  --branch stable \
  "$HOME/flutter"

export PATH="$HOME/flutter/bin:$PATH"

echo "Flutter version:"
flutter --version

echo "Getting dependencies..."
flutter pub get

echo "Building Flutter Web..."
flutter build web --release \
  --dart-define=API_BASE_URL="$API_BASE_URL"

echo "Flutter Web build completed."