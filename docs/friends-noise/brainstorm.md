# Brainstorm: Friends Noise - Mizahi Soundboard Uygulaması

## Analysis

Asıl soru "nasıl soundboard yaparız" değil — "arkadaşlar arasında anlık eğlence için en hızlı ve en komik ses deneyimi nasıl oluşturulur." Kullanıcılar ses kaydetmeli, anında buton haline getirmeli ve WhatsApp üzerinden paylaşabilmeli.

---

## Ideas

### Idea 1: Anlık Kayıt → Anında Buton
**What**: Kullanıcı ses kaydeder, kayıt biter bitmez ekranda bir buton belirir, dokununca çalar
**Why it works**: Sıfır sürtünme, anlık geri bildirim, kullanıcı hemen sonucu görür
**Risk**: Çok fazla buton olursa ekran karışabilir
**Effort**: Low

### Idea 2: Hazır Komik Ses Kütüphanesi
**What**: Uygulama açıldığında kullanılabilen 10-15 adet komik ses efekti (fart, laugh, drum, fail buzzer vb.)
**Why it works**: Kullanıcı kayıt yapmadan hemen eğlenebilir, uygulama ilk açılışta boş görünmez
**Risk**: Sesler çok kullanılırsa eskitebilir, taze içerik gerekir
**Effort**: Low (stock sesler)

### Idea 3: Ses Paketleri (Board'lar)
**What**: Kaydedilen sesler temalara göre paketlenebilir — "Kamp 2024", "Ofis Şakaları", "Aile Toplantısı"
**Why it works**: Organizasyon, arama kolaylığı, hikaye anlatımı
**Risk**: UI karmaşıklığı, kullanıcı paket yönetimiyle uğraşmak istemeyebilir
**Effort**: Medium

### Idea 4: One-Tap WhatsApp Paylaşımı
**What**: Her sesin yanında WhatsApp ikonu, dokununca direkt ses dosyası paylaşılır
**Why it works**: Arkadaşlar arası kullanımın ana motivasyonu, sürtünmesiz paylaşım kritik
**Risk**: iOS share sheet entegrasyonu gerekebilir
**Effort**: Low

### Idea 5: Ses Efektleri ve Filtreler
**What**: Kaydedilen seslere chipmunk, slow-mo, robot, echo gibi efektler uygulanabilir
**Why it works**: Mizah katmanı artar, aynı ses farklı versiyonlarla çoğalır
**Risk**: Ses işleme kütüphanesi gerekebilir, performans sorunu olabilir
**Effort**: Medium

### Idea 6: Widget Desteği
**What**: Ana ekrana eklenen widget ile en çok kullanılan seslere tek dokunuşla erişim
**Why it works**: Uygulama açmadan hızlı erişim, anlık şaka için ideal
**Risk**: Widget sınırlamaları (süre, boyut)
**Effort**: Medium

### Idea 7: Ses Döngüsü ve Ardışık Çalma
**What**: Birden fazla sesi sıraya koyup ard arda çalma, "kombo" efekti
**Why it works**: Hikaye anlatımı, uzun şaka senaryoları
**Risk**: UI karmaşıklığı, kullanım oranı düşük olabilir
**Effort**: Medium

### Idea 8: Favoriler ve Son Kullanılanlar
**What**: En çok kullanılan sesler otomatik öne çıkar, favori işaretleme
**Why it works**: Kullanıcı alışkanlıklarını öğrenir, tekrar erişimi hızlandırır
**Risk**: Basit bir özellik, büyük risk yok
**Effort**: Low

---

## Tech Direction

**Recommended Stack:**
- **SwiftUI** — Native iOS deneyimi, hızlı geliştirme, Apple ekosistemine tam entegrasyon
- **AVFoundation** — Ses kayıt ve oynatma için standart, güvenilir
- **SwiftData** (veya Core Data) — Ses metadata ve paket yapısı için
- **ShareSheet** — Sistem entegrasyonu ile WhatsApp paylaşımı

**Key Technical Bets:**
1. **AVFoundation yeterli** — Ses efektleri için başlangıçta basit pitch/speed değişimi yeterli, ileride DSP kütüphanesi eklenebilir
2. **SwiftData yeterli** — Basit relational data, migration kolay
3. **ShareSheet yeterli** — Özel WhatsApp SDK entegrasyonuna gerek yok, iOS native sharing yeterli

---

## Recommendation

**Go with Idea 1 + Idea 2 + Idea 4 + Idea 8.**

Anlık kayıt→buton dönüşümü (Idea 1) uygulamanın kalbidir. Hazır ses kütüphanesi (Idea 2) ilk açılış deneyimini kurtarır. WhatsApp paylaşımı (Idea 4) viral kullanımı tetikler. Favoriler (Idea 8) tekrar kullanımı kolaylaştırır.

Idea 5 (ses efektleri) v2'de eklenebilir. Idea 6 (widget) ve Idea 7 (döngü) nice-to-have, MVP dışı.

---

## Combinations

**MVP Core:** Idea 1 + 2 + 4 + 8  
**V2 Enhancement:** Idea 5 (filtreler)  
**V3 Expansion:** Idea 6 (widget) + Idea 3 (paketler) + Idea 7 (döngü)

---

## Summary (for downstream agents)

```yaml
feature: Mizahi Soundboard Uygulaması
selected_direction: |
  Anlık kayıt → anında buton dönüşümü.
  Hazır komik ses kütüphanesi ile ilk açılış deneyimi.
  One-tap WhatsApp paylaşımı.
  Favoriler ve son kullanılanlar ile hızlı erişim.
rejected_directions:
  - Ses paketleri/kategoriler (v3'te düşünülebilir)
  - Ses döngüsü/ardışık çalma (kullanım oranı düşük)
  - Widget desteği (v3'te düşünülebilir)
constraints:
  - Swift tabanlı native iOS uygulaması
  - İlk odak iPhone deneyimi
  - Eğlence amaçlı, hızlı ve basit kullanım
  - Hızlı kayıt, hızlı oynatma, kolay paylaşım
technical_bets:
  - AVFoundation ses kayıt/oynatma için yeterli
  - SwiftData metadata yönetimi için yeterli
  - iOS ShareSheet WhatsApp paylaşımı için yeterli
  - Basit pitch/speed değişimi MVP'de yeterli
open_questions:
  - Hazır ses kütüphanesi için lisanslı sesler mi, özel kayıtlar mı?
  - Ses dosyası formatı: m4a, wav, veya mp3?
  - Maksimum kayıt süresi sınırı olmalı mı?
  - iCloud senkronizasyonu gerekli mi?
```

---

## Handoff Contract

**Next Agent:** `prd`  
**Required Artifacts:** `docs/friends-noise/brainstorm.md`  
**Recommended Artifacts:** N/A (bu ilk aşama)  

**Critical Inputs that must remain stable:**
- Swift tabanlı native iOS uygulaması
- Anlık kayıt → buton dönüşümü core deneyimi
- WhatsApp paylaşım entegrasyonu
- Hazır komik ses kütüphanesi

**Sections That Must Not Change before PRD:**
- Summary YAML bloğu (downstream agent'lar tarafından parse edilebilir)
- Selected direction açıklaması
- Technical bets listesi
