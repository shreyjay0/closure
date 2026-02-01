#!/bin/bash

APP_NAME="closure"

echo "🚀 Building $APP_NAME for Release..."

swift build -c release --arch arm64 --arch x86_64

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    echo "Binary located at: .build/apple/Products/Release/$APP_NAME"
else
    echo "❌ Build failed!"
    exit 1
fi
