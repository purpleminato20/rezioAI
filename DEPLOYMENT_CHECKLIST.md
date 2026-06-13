# REZIO Deployment Checklist

## Pre-Deployment (Ön Hazırlık)

### Code Quality
- [ ] `flutter analyze` çalıştırıldı ve hata yok
- [ ] `flutter test` çalıştırıldı ve tüm testler geçti
- [ ] Code formatting: `flutter format lib/`
- [ ] Unused imports kaldırıldı
- [ ] Console warnings temizlendi

### Configuration
- [ ] pubspec.yaml version güncellendi
- [ ] app.config.ts (iOS) bundle ID doğru
- [ ] android/app/build.gradle (Android) package name doğru
- [ ] Firebase konfigürasyonu tamamlandı
- [ ] Backend API URL doğru
- [ ] Environment variables ayarlandı

### Documentation
- [ ] README.md güncelleştirildi
- [ ] FIREBASE_SETUP.md tamamlandı
- [ ] BACKEND_INTEGRATION.md tamamlandı
- [ ] IOS_SIGNING_GUIDE.md tamamlandı
- [ ] ANDROID_SIGNING_GUIDE.md tamamlandı
- [ ] CHANGELOG.md oluşturuldu

### Testing
- [ ] Manual testing (Chat, Admin Panel, tüm ekranlar)
- [ ] Offline mode test edildi
- [ ] Error handling test edildi
- [ ] Push notifications test edildi
- [ ] Backend entegrasyonu test edildi
- [ ] WhatsApp webhook test edildi
- [ ] Google Calendar entegrasyonu test edildi

---

## iOS Deployment

### Pre-Build
- [ ] Xcode 14+ yüklü
- [ ] iOS 12+ deployment target
- [ ] Apple Developer account aktif
- [ ] Signing certificate oluşturuldu
- [ ] Provisioning profile oluşturuldu
- [ ] Push notification certificate oluşturuldu

### Build
- [ ] `flutter build ios --release` başarılı
- [ ] Archive oluşturuldu
- [ ] Signing sorunları yok
- [ ] Build size kontrol edildi

### App Store Connect
- [ ] Uygulama bilgileri tamamlandı
- [ ] Ekran görüntüleri yüklendi (5-10 adet)
- [ ] Açıklama yazıldı
- [ ] Anahtar kelimeler eklendi
- [ ] Destek URL'si eklendi
- [ ] Gizlilik politikası URL'si eklendi
- [ ] İçerik derecelendirmesi tamamlandı
- [ ] Fiyatlandırma ve dağıtım ayarlandı

### Review
- [ ] Build App Store Connect'e yüklendi
- [ ] Sürüm notları yazıldı
- [ ] Gözden geçir tamamlandı
- [ ] İncelemeye gönderildi
- [ ] Apple onayı bekleniyor (1-3 gün)

### Post-Release
- [ ] App Store'da canlı
- [ ] Release notes yayınlandı
- [ ] Kullanıcılara duyuru yapıldı
- [ ] Analytics izleniyor

---

## Android Deployment

### Pre-Build
- [ ] Android Studio 2021.3+ yüklü
- [ ] Android SDK 21+ yüklü
- [ ] Keystore oluşturuldu
- [ ] key.properties dosyası oluşturuldu
- [ ] Google Play Developer account aktif

### Build
- [ ] `flutter build appbundle --release` başarılı
- [ ] `flutter build apk --release --split-per-abi` başarılı
- [ ] Signing sorunları yok
- [ ] Build size kontrol edildi

### Google Play Console
- [ ] Uygulama bilgileri tamamlandı
- [ ] Ekran görüntüleri yüklendi (5-10 adet)
- [ ] Açıklama yazıldı
- [ ] Anahtar kelimeler eklendi
- [ ] İçerik derecelendirmesi tamamlandı
- [ ] Gizlilik politikası URL'si eklendi
- [ ] Fiyatlandırma ve dağıtım ayarlandı

### Internal Testing
- [ ] Internal testing build yüklendi
- [ ] Test testers'a davet gönderildi
- [ ] Testler tamamlandı
- [ ] Feedback alındı ve düzeltmeler yapıldı

### Release
- [ ] Production build yüklendi
- [ ] Sürüm notları yazıldı
- [ ] Gözden geçir tamamlandı
- [ ] Üretim'e gönderildi
- [ ] Google onayı bekleniyor (2-4 saat)

### Post-Release
- [ ] Google Play'de canlı
- [ ] Release notes yayınlandı
- [ ] Kullanıcılara duyuru yapıldı
- [ ] Analytics izleniyor

---

## Post-Deployment Monitoring

### First 24 Hours
- [ ] Crash reports kontrol edildi
- [ ] Error logs izleniyor
- [ ] User feedback takip ediliyor
- [ ] Performance metrics kontrol edildi
- [ ] API errors kontrol edildi

### First Week
- [ ] Download sayısı izleniyor
- [ ] Rating ve reviews kontrol edildi
- [ ] Critical bugs fix edildi
- [ ] Hotfix release hazırlandı (gerekirse)

### Ongoing
- [ ] Weekly analytics review
- [ ] Monthly update planning
- [ ] User feedback implementation
- [ ] Security updates takip
- [ ] Dependencies güncelleştirme

---

## Version Management

### Versioning Scheme
```
version: major.minor.patch+buildNumber
Örnek: 1.0.0+1
```

### Release Types
- **Major (1.0.0)**: Büyük özellikler, breaking changes
- **Minor (0.1.0)**: Yeni özellikler, backward compatible
- **Patch (0.0.1)**: Bug fixes, improvements

### Release Cycle
1. Feature branch oluştur
2. Geliştirme ve testing
3. Pull request oluştur
4. Code review
5. Main branch'e merge
6. Version güncelle
7. Build oluştur
8. Release notes yaz
9. App Store/Play'e yükle
10. Tag oluştur: `v1.0.0`

---

## Rollback Plan

### Gerekirse Geri Dön
1. Previous version'ı tespit et
2. Git checkout: `git checkout v0.9.0`
3. Build oluştur
4. App Store/Play'e yükle
5. Release notes'de açıklama yap

---

## Security Checklist

- [ ] API keys .env dosyasında
- [ ] Keystore password güvenli
- [ ] Provisioning profile güvenli
- [ ] Firebase credentials güvenli
- [ ] Database credentials güvenli
- [ ] No hardcoded secrets
- [ ] SSL/TLS kullanılıyor
- [ ] Input validation yapılıyor
- [ ] Error messages güvenli
- [ ] Logs sensitive data içermiyor

---

## Performance Checklist

- [ ] App startup time < 3 saniye
- [ ] List scrolling smooth (60 FPS)
- [ ] Memory usage < 100 MB
- [ ] Battery usage optimize edildi
- [ ] Network requests optimize edildi
- [ ] Image caching yapılıyor
- [ ] Lazy loading implement edildi

---

## Accessibility Checklist

- [ ] Text size readable
- [ ] Color contrast sufficient
- [ ] Touch targets 48x48 dp minimum
- [ ] Screen reader compatible
- [ ] Keyboard navigation works
- [ ] Dark mode supported

---

## Final Sign-Off

- [ ] Product Owner onayı
- [ ] QA onayı
- [ ] Security review tamamlandı
- [ ] Performance review tamamlandı
- [ ] Documentation complete
- [ ] Ready for production

**Deployment Date:** _______________
**Released By:** _______________
**Approved By:** _______________
