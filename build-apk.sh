#!/bin/bash

# Flutter REZIO — APK Build Script
# Kullanım: ./build-apk.sh [debug|release]

set -e

# Renkler
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Build tipi (default: release)
BUILD_TYPE="${1:-release}"

echo -e "${YELLOW}=== Flutter REZIO APK Build ===${NC}"
echo "Build Type: $BUILD_TYPE"
echo ""

# Adım 1: Flutter Doctor
echo -e "${YELLOW}[1/5] Flutter Doctor kontrol ediliyor...${NC}"
if ! flutter doctor -v | grep -q "Flutter"; then
    echo -e "${RED}❌ Flutter kurulu değil!${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Flutter kurulu${NC}"

# Adım 2: Flutter Clean
echo -e "${YELLOW}[2/5] Proje temizleniyor...${NC}"
flutter clean
echo -e "${GREEN}✓ Proje temizlendi${NC}"

# Adım 3: Pub Get
echo -e "${YELLOW}[3/5] Dependencies indiriliyor...${NC}"
flutter pub get
echo -e "${GREEN}✓ Dependencies indirildi${NC}"

# Adım 4: Flutter Analyze
echo -e "${YELLOW}[4/5] Kod analizi yapılıyor...${NC}"
if flutter analyze --no-fatal-infos; then
    echo -e "${GREEN}✓ Kod analizi başarılı${NC}"
else
    echo -e "${YELLOW}⚠ Kod analizi uyarıları var (devam ediliyor)${NC}"
fi

# Adım 5: APK Build
echo -e "${YELLOW}[5/5] APK build oluşturuluyor (${BUILD_TYPE})...${NC}"

if [ "$BUILD_TYPE" = "debug" ]; then
    flutter build apk --debug
    OUTPUT_FILE="build/app/outputs/apk/debug/app-debug.apk"
elif [ "$BUILD_TYPE" = "release" ]; then
    flutter build apk --release
    OUTPUT_FILE="build/app/outputs/apk/release/app-release.apk"
elif [ "$BUILD_TYPE" = "split" ]; then
    flutter build apk --release --split-per-abi
    OUTPUT_FILE="build/app/outputs/apk/release/"
else
    echo -e "${RED}❌ Geçersiz build tipi: $BUILD_TYPE${NC}"
    echo "Kullanım: ./build-apk.sh [debug|release|split]"
    exit 1
fi

# Sonuç
if [ -f "$OUTPUT_FILE" ] || [ -d "$OUTPUT_FILE" ]; then
    echo -e "${GREEN}✓ APK build başarılı!${NC}"
    echo ""
    echo -e "${GREEN}=== Build Sonucu ===${NC}"
    echo "Output: $OUTPUT_FILE"
    
    if [ "$BUILD_TYPE" = "split" ]; then
        echo ""
        echo "Split APK'lar:"
        ls -lh build/app/outputs/apk/release/*-release.apk
    else
        ls -lh "$OUTPUT_FILE"
    fi
    
    echo ""
    echo -e "${YELLOW}Sonraki Adımlar:${NC}"
    if [ "$BUILD_TYPE" = "debug" ]; then
        echo "1. Cihazı USB ile bağlayın"
        echo "2. flutter install"
        echo "3. flutter run"
    else
        echo "1. Cihazı USB ile bağlayın"
        echo "2. adb install $OUTPUT_FILE"
        echo "3. Uygulamayı cihazda açın"
    fi
else
    echo -e "${RED}❌ APK build başarısız!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}=== Build Tamamlandı ===${NC}"
