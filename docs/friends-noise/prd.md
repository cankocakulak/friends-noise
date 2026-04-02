# PRD: Friends Noise - Mizahi Soundboard Uygulaması

## Problem

Arkadaş grupları arasında anlık eğlence ve şaka yapmak isteyen kullanıcıların hızlı, sürtünmesiz bir ses deneyimine ihtiyacı var. Mevcut çözümler ya karmaşık, ya yavaş, ya da kişiselleştirilemez. Kullanıcılar kendi seslerini kaydedip anında buton halinde çalamıyor, hazır komik seslere kolay erişemiyor ve bu sesleri WhatsApp üzerinden hızlıca paylaşamıyor.

## Solution

Friends Noise, anlık ses kaydı → anında buton dönüşümü sunan mizahi bir soundboard uygulamasıdır. Kullanıcı kayıt yapar, kayıt biter bitmez ekranda çalabilir bir buton belirir. Uygulama açılışta 10-15 hazır komik ses efekti ile doludur. Her ses tek dokunuşla WhatsApp üzerinden paylaşılabilir. Favoriler ve son kullanılanlar akıllıca öne çıkarılır.

## Requirements

### Must Have (P0)

- [ ] `PR-001` **Anlık Ses Kaydı**: Kullanıcı tek dokunuşla ses kaydı başlatabilir ve durdurabilir. Maksimum kayıt süresi 30 saniye.
- [ ] `PR-002` **Anında Buton Dönüşümü**: Kayıt tamamlandığında, kaydedilen ses otomatik olarak ekranda çalabilir bir buton haline gelir. Buton oluşma süresi 500ms'den az olmalı.
- [ ] `PR-003` **Hazır Ses Kütüphanesi**: Uygulama ilk açılışta en az 10 adet komik ses efekti içermelidir (örn: fart, laugh, drum, fail buzzer, air horn, applause, crickets, rimshot, sad trombone, victory).
- [ ] `PR-004` **Ses Oynatma**: Her butona dokunulduğunda ilgili ses anında çalmaya başlar (< 200ms latency).
- [ ] `PR-005` **WhatsApp Paylaşımı**: Her sesin yanında paylaş ikonu bulunur, dokunulduğunda ses dosyası WhatsApp (veya diğer uygulamalar) üzerinden paylaşılabilir.
- [ ] `PR-006` **Ses Silme**: Kullanıcı kaydettiği sesleri silebilir. Silme işlemi onay gerektirir.
- [ ] `PR-007` **Favoriler**: Kullanıcı sesleri favori olarak işaretleyebilir, favoriler ayrı bir sekmede görünür.
- [ ] `PR-008` **Son Kullanılanlar**: En son çalınan 10 ses "Son Kullanılanlar" bölümünde görünür.

### Should Have (P1)

- [ ] `PR-101` **Ses İsimlendirme**: Kullanıcı kaydettiği seslere özel isim verebilir. Varsayılan isim "Kayıt [Tarih-Saat]" formatında olur.
- [ ] `PR-102` **Arama**: Kullanıcı sesler arasında isimlerine göre arama yapabilir.
- [ ] `PR-103` **Ses Sıralama**: Sesler kayıt tarihine, isme veya kullanım sıklığına göre sıralanabilir.
- [ ] `PR-104` **Basit Ses Efektleri**: Kaydedilen seslere pitch (hızlı/çip) ve hız (slow-mo) ayarı uygulanabilir.
- [ ] `PR-105` **Karanlık Mod**: Uygulama iOS sistem temasına uyumlu karanlık/aydınlık mod desteği sunar.

### Nice to Have (P2)

- [ ] `PR-201` **Ses Paketleri (Board'lar)**: Sesler temalara göre gruplandırılabilir (örn: "Kamp 2024", "Ofis Şakaları").
- [ ] `PR-202` **Widget Desteği**: Ana ekrana eklenen widget ile favori seslere tek dokunuşla erişim.
- [ ] `PR-203` **Ses Döngüsü**: Birden fazla ses sıraya konup ard arda çalınabilir.
- [ ] `PR-204` **iCloud Senkronizasyonu**: Kaydedilen sesler kullanıcının iCloud hesabında senkronize edilir.
- [ ] `PR-205` **Gelişmiş Ses Efektleri**: Chipmunk, robot, echo gibi ek ses filtreleri.

## Tech Stack

| Layer | Choice | Reasoning |
|-------|--------|-----------|
| Language | Swift | Native iOS performansı, Apple ekosistemine tam entegrasyon |
| UI Framework | SwiftUI | Hızlı geliştirme, modern iOS UI patterns, declarative syntax |
| Audio Recording | AVFoundation | iOS standart ses kayıt kütüphanesi, güvenilir, düşük latency |
| Audio Playback | AVFoundation | Sistem entegrasyonu, background audio desteği |
| Data Persistence | SwiftData | Modern replacement for Core Data, iOS 17+, migration kolay |
| File Storage | App Documents Directory | Ses dosyaları için standart iOS storage |
| Sharing | UIActivityViewController | Native iOS share sheet, WhatsApp ve diğer uygulamalarla uyumlu |
| Audio Effects | AVAudioEngine | Pitch ve hız ayarı için built-in destek |

### Audio Format Decision
- **Format**: M4A (AAC codec)
- **Reasoning**: Küçük dosya boyutu, yüksek kalite, iOS native destek, WhatsApp ile uyumlu

## Out of Scope

Aşağıdaki özellikler bu PRD kapsamında DEĞİLDİR:

- Android versiyonu
- Sosyal medya entegrasyonu (paylaşım dışında)
- Kullanıcı hesapları / authentication
- Bulut depolama (iCloud hariç)
- Ses düzenleme (trim, cut, merge)
- Canlı yayın / streaming
- Reklam entegrasyonu
- In-app purchase
- Ses tanıma / speech-to-text
- Çoklu cihaz senkronizasyonu (iCloud dışında)

## Success Criteria

- [ ] Kullanıcı ses kaydı yapabilir ve 500ms içinde buton olarak görebilir
- [ ] Uygulama açılışta en az 10 hazır ses gösterir
- [ ] Ses paylaşımı 3 dokunuştan az işlemle tamamlanır
- [ ] Ses çalma latency'si 200ms altındadır
- [ ] Uygulama launch süresi 2 saniyenin altındadır
- [ ] Kullanıcı bir sesi favoriye ekleyebilir ve favoriler sekmesinde görebilir
- [ ] Son kullanılanlar listesi en fazla 10 ses gösterir, en yenisi en üsttedir

## Open Questions

1. **Hazır ses lisanslaması**: Stock sesler mi kullanılacak, yoksa özel kayıtlar mı üretilecek?
2. **Maksimum kayıt sayısı**: Toplam kayıt sayısında bir limit olmalı mı? (Performans/depolama için)
3. **Ses kalitesi**: Kayıt kalitesi ayarlanabilir mi olmalı, yoksa sabit mi?
4. **Background audio**: Uygulama arka planda ses çalmaya devam etmeli mi?
5. **3D Touch / Haptic**: Haptic feedback desteği ne düzeyde olmalı?

## Summary (for downstream agents)

```yaml
feature: "Friends Noise - Mizahi Soundboard Uygulaması"
source_artifacts:
  analysis: ""
  brainstorm: "docs/friends-noise/brainstorm.md"
primary_user_problem: "Arkadaş grupları arasında anlık eğlence için hızlı, sürtünmesiz, kişiselleştirilebilir ses deneyimi eksikliği"
solution_shape: "Anlık ses kaydı → anında buton dönüşümü, hazır komik ses kütüphanesi, one-tap WhatsApp paylaşımı"
p0_requirements:
  - id: "PR-001"
    summary: "Anlık ses kaydı (max 30 sn)"
  - id: "PR-002"
    summary: "Kayıt sonrası anında buton oluşumu (<500ms)"
  - id: "PR-003"
    summary: "10+ hazır komik ses efekti"
  - id: "PR-004"
    summary: "Düşük latency ses oynatma (<200ms)"
  - id: "PR-005"
    summary: "WhatsApp/diğer uygulamalarla paylaşım"
  - id: "PR-006"
    summary: "Kaydedilen sesleri silme"
  - id: "PR-007"
    summary: "Favori sesler işaretleme ve görüntüleme"
  - id: "PR-008"
    summary: "Son kullanılanlar listesi (son 10)"
p1_requirements:
  - id: "PR-101"
    summary: "Seslere özel isim verme"
  - id: "PR-102"
    summary: "Sesler arası arama"
  - id: "PR-103"
    summary: "Ses sıralama seçenekleri"
  - id: "PR-104"
    summary: "Basit pitch/hız efektleri"
  - id: "PR-105"
    summary: "Karanlık/aydınlık mod desteği"
primary_flows_expected:
  - "Ses kaydetme akışı (kaydet → buton oluşumu → oynatma)"
  - "Hazır ses çalma akışı"
  - "Ses paylaşma akışı (WhatsApp)"
  - "Favori ekleme/çıkarma akışı"
  - "Ses silme akışı"
  - "Favoriler sekmesi görüntüleme"
  - "Son kullanılanlar görüntüleme"
key_risks:
  - "Ses dosyası depolama yönetimi (boyut, cleanup)"
  - "AVFoundation performansı düşük cihazlarda"
  - "WhatsApp paylaşım entegrasyonu iOS versiyon farklılıkları"
  - "Hazır seslerin lisansı"
constraints:
  - "Swift tabanlı native iOS uygulaması"
  - "İlk odak iPhone deneyimi"
  - "Eğlence amaçlı, hızlı ve basit kullanım"
  - "M4A formatı, AAC codec"
open_questions:
  - "Hazır ses lisanslaması: stock vs özel kayıtlar"
  - "Maksimum kayıt sayısı limiti"
  - "Ses kalitesi ayarlanabilir mi?"
  - "Background audio desteği"
  - "Haptic feedback düzeyi"
```

## Handoff Contract

**Next Agent:** `ux-designer`

**Required Artifacts:**
- `docs/friends-noise/prd.md` (bu doküman)

**Recommended Artifacts:**
- `docs/friends-noise/brainstorm.md`

**Critical Inputs:**
- Problem: Arkadaş grupları için anlık eğlence deneyimi
- Solution: Anlık kayıt → buton dönüşümü, hazır sesler, WhatsApp paylaşımı
- P0 requirements: PR-001 ile PR-008 arası (toplam 8 adet)
- Tech stack: SwiftUI + AVFoundation + SwiftData
- Platform: iOS (iPhone odaklı)

**Sections That Must Not Change:**
- Problem tanımı
- Solution şekli
- P0 requirements (PR-001 - PR-008)
- Out of Scope listesi

**Mapping Rules:**
- Her P0 requirement en az bir UX akışına veya user story'e map edilmeli
- `primary_flows_expected` listesindeki akışlar UX'te ele alınmalı
- Open questions görünür kalmalı, UX'te karar gerektiren noklarda belirtilmeli
