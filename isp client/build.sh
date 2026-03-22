#!/bin/bash
cd "E:\isp client\isp client"
echo "Starting Flutter build..."
flutter clean
echo "Getting dependencies..."
flutter pub get
echo "Running analyzer..."
flutter analyze
echo "Building APK..."
flutter build apk --debug
echo "Build complete!"
