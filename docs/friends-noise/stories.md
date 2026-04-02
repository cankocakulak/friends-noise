# User Stories: Friends Noise - Mizahi Soundboard Uygulaması

## Epic Summary
Arkadaş grupları arasında anlık eğlence yapmak için hızlı ses kaydetme, anında buton olarak çalma ve WhatsApp üzerinden paylaşım imkanı sunan mizahi soundboard uygulaması.

## Analysis
Bu PRD 8 adet P0 requirement içeriyor ve 7 ana kullanıcı akışına dönüştürülebilir. Her akış bağımsız implement edilebilir ancak bazı temel altyapı (ses modeli, depolama) ortak kullanılacak. Toplam 10 user story oluşturuldu - 8 P0 (temel özellikler) ve 2 P1 (iyileştirmeler).

## Stories

### P0 NOISE-001: Ses Kaydetme
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** tek dokunuşla ses kaydı yapabilmek  
**So that** anlık komik anları yakalayıp soundboard'uma ekleyebileyim

**PRD Requirement References:** `PR-001`
**UX Flow References:** Flow 1: Ses Kaydetme ve Anında Buton Oluşumu
**Dependencies:** None
**Implementation Boundary:** 
- IN: Mikrofon izin yönetimi, AVAudioRecorder entegrasyonu, 30 saniye limit, kayıt overlay UI
- OUT: Ses işleme, buton oluşturma, dosya yönetimi

**Acceptance Criteria:**
- [ ] Given kullanıcı ana ekrandayken, when Kaydet FAB'ine basılı tutarsa, then kayıt başlar ve dalgalanma animasyonu görünür
- [ ] Given kayıt aktifken, when parmağını bırakırsa, then kayıt otomatik durur
- [ ] Given kayıt aktifken, when 30 saniye dolaraksa, then kayıt otomatik durur ve 30 sn'lik kısım kaydedilir
- [ ] Given mikrofon izni yokken, when kayıt başlatmaya çalışırsa, then izin isteme dialogu gösterilir
- [ ] Given depolama doluyken, when kayıt başlatmaya çalışırsa, then "Yer kalmadı" uyarısı gösterilir ve kayıt başlamaz

**Notes:** Kayıt formatı M4A (AAC codec) olmalı. Dosya boyutu optimize edilmeli.

---

### P0 NOISE-002: Anında Buton Oluşumu
**As a** kendi ses efektlerini biriktiren kullanıcı  
**I want** kayıt tamamlandığında sesin hemen buton olarak görünmesini  
**So that** kaydettiğim sesi anında çalabilirim

**PRD Requirement References:** `PR-002`
**UX Flow References:** Flow 1: Ses Kaydetme ve Anında Buton Oluşumu
**Dependencies:** NOISE-001
**Implementation Boundary:**
- IN: Ses dosyası işleme, SwiftData'ya kayıt, grid'e anında ekleme, 500ms hedef süre
- OUT: Ses oynatma mantığı, buton tasarımı detayları

**Acceptance Criteria:**
- [ ] Given kayıt tamamlandığında, when ses dosyası işlenirken, then inline spinner gösterilir
- [ ] Given işleme tamamlandığında, when buton grid'e eklenirse, then scale 0→1 + fade in animasyonu çalışır (300ms)
- [ ] Given yeni buton oluştuğunda, when kullanıcı hemen dokunursa, then ses çalmaya başlar
- [ ] Given kayıt çok kısa ise (<0.5 sn), when işleme tamamlandığında, then "Çok kısa kayıt" toast mesajı gösterilir ve kayıt silinir
- [ ] Given buton oluştuğunda, then oluşma süresi 500ms'den az olmalıdır

**Notes:** Ses dosyası işleme + SwiftData write + UI update optimize edilmeli.

---

### P0 NOISE-003: Hazır Ses Kütüphanesi
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** uygulama açıldığında hazır komik sesler görmek  
**So that** hemen eğlenceye başlayabilirim, kayıt yapmak zorunda kalmam

**PRD Requirement References:** `PR-003`
**UX Flow References:** Flow 2: Ses Oynatma
**Dependencies:** None
**Implementation Boundary:**
- IN: 10 hazır ses dosyası (bundle), uygulama ilk açılışta import, ses modeli
- OUT: Ses oynatma, favori/paylaşım özellikleri

**Acceptance Criteria:**
- [ ] Given uygulama ilk kez açıldığında, when ana ekran yüklenirse, then en az 10 hazır ses butonu görünür
- [ ] Given hazır sesler listelendiğinde, then şunlar içermelidir: Fart, Laugh, Drum, Fail Buzzer, Air Horn, Applause, Crickets, Rimshot, Sad Trombone, Victory
- [ ] Given hazır sesler, when görüntülendiğinde, then emoji içeren varsayılan isimler gösterilir (örn: "Fart 💨")
- [ ] Given hazır sesler, when uygulama her açıldığında, then tekrar yüklenmezler (sadece ilk kurulumda)

**Notes:** Hazır seslerin lisansı PRD'de açık soru. Geçici olarak ücretsiz/özgür sesler kullanılabilir.

---

### P0 NOISE-004: Ses Oynatma
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** herhangi bir ses butonuna dokunduğumda anında çalmasını  
**So that** komik anları zamanında yakalayabilirim

**PRD Requirement References:** `PR-004`
**UX Flow References:** Flow 2: Ses Oynatma
**Dependencies:** NOISE-002 veya NOISE-003
**Implementation Boundary:**
- IN: AVAudioPlayer entegrasyonu, buton dokunma handling, aktif durum animasyonu, <200ms latency
- OUT: Ses paylaşımı, favori işaretleme, ses silme

**Acceptance Criteria:**
- [ ] Given bir ses butonuna dokunulduğunda, when ses çalmaya başlarsa, then latency 200ms altında olmalıdır
- [ ] Given ses çalarken, when buton aktif durumdaysa, then pulse/border glow animasyonu gösterilir
- [ ] Given başka bir ses çalıyorken, when yeni bir butona dokunulursa, then önceki ses durdurulur ve yeni ses başlar
- [ ] Given telefon sessiz moddayken, when ses çalınırsa, then ses yine de çalar (media session)
- [ ] Given ses dosyası bozuksa, when çalmaya çalışılırsa, then "Ses çalınamadı" toast mesajı gösterilir
- [ ] Given ses başarıyla çalındığında, then "Son Kullanılanlar" listesi güncellenir

**Notes:** AVAudioPlayer preload/cache stratejisi ile latency optimize edilmeli. Haptic feedback light impact.

---

### P0 NOISE-005: WhatsApp Paylaşımı
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** sesleri WhatsApp üzerinden hızlıca paylaşabilmek  
**So that** komik anları arkadaşlarımla anında paylaşabilirim

**PRD Requirement References:** `PR-005`
**UX Flow References:** Flow 3: WhatsApp Paylaşımı
**Dependencies:** NOISE-004
**Implementation Boundary:**
- IN: UIActivityViewController entegrasyonu, ses dosyası URL paylaşımı, paylaş ikonu
- OUT: WhatsApp'a özel entegrasyon (sistem share sheet kullanılacak)

**Acceptance Criteria:**
- [ ] Given her ses butonunda, when görüntülendiğinde, then sol üst köşede paylaş ikonu bulunur
- [ ] Given kullanıcı paylaş ikonuna dokunduğunda, when UIActivityViewController açılırsa, then ses dosyası paylaşılabilir durumda olur
- [ ] Given share sheet açıkken, when WhatsApp seçilirse, then kişi/grup seçim ekranına yönlendirilir
- [ ] Given WhatsApp yüklü değilse, when share sheet açılırsa, then diğer paylaşım seçenekleri gösterilir
- [ ] Given paylaşım tamamlandığında, then kullanıcı ana ekranda kalır

**Notes:** Paylaşım 3 dokunuştan az işlemle tamamlanmalı: paylaş ikonu → WhatsApp seç → kişi seç.

---

### P0 NOISE-006: Ses Silme
**As a** kendi ses efektlerini biriktiren kullanıcı  **I want** istemediğim sesleri silebilmek  
**So that** soundboard'ımı düzenli ve kullanışlı tutabilirim

**PRD Requirement References:** `PR-006`
**UX Flow References:** Flow 5: Ses Silme
**Dependencies:** NOISE-002
**Implementation Boundary:**
- IN: Uzun basma context menu, silme onay dialogu, SwiftData'dan silme, dosya sisteminden silme
- OUT: Hazır seslerin silinmesi (hazır sesler silinemez)

**Acceptance Criteria:**
- [ ] Given kullanıcı bir ses butonuna uzun bastığında (1 sn), when context menu açılırsa, then "Sil", "Paylaş" seçenekleri görünür
- [ ] Given "Sil" seçeneği seçildiğinde, when onay dialogu gösterilirse, then "Bu sesi silmek istediğine emin misin?" mesajı görünür
- [ ] Given onay dialogunda "Sil" seçildiğinde, when silme tamamlanırsa, then ses grid'den kaldırılır ve smooth reorder animasyonu çalışır
- [ ] Given onay dialogunda "İptal" seçildiğinde, when dialog kapatılırsa, then ses kalır ve hiçbir değişiklik olmaz
- [ ] Given hazır bir sese dokunulduğunda, when uzun basılırsa, then "Sil" seçeneği gösterilmez (veya disabled olur)

**Notes:** Silme işlemi geri alınamaz. Kullanıcı kayıtları silinebilir, hazır sesler silinemez.

---

### P0 NOISE-007: Favoriler
**As a** kendi ses efektlerini biriktiren kullanıcı  
**I want** sık kullandığım sesleri favori olarak işaretleyebilmek  
**So that** en sevdiğim seslere hızlıca erişebileyim

**PRD Requirement References:** `PR-007`
**UX Flow References:** Flow 4: Favori Ekleme/Çıkarma, Flow 6: Favoriler Sekmesi
**Dependencies:** NOISE-004
**Implementation Boundary:**
- IN: Favori ikonu (kalp), favori durumu persistence, Favoriler sekmesi, boş durum ekranı
- OUT: Favori limiti (P2 kapsamında değil)

**Acceptance Criteria:**
- [ ] Given her ses butonunda, when görüntülendiğinde, then sağ üst köşede boş kalp ikonu bulunur
- [ ] Given kullanıcı boş kalp ikonuna dokunduğunda, when favori eklendiğinde, then kalp dolu hale gelir ve küçük animasyon çalışır
- [ ] Given kullanıcı dolu kalp ikonuna dokunduğunda, when favori çıkarıldığında, then kalp boş hale gelir
- [ ] Given kullanıcı "Favoriler" sekmesine geçtiğinde, when favori sesler varsa, then grid görünümünde listelenirler
- [ ] Given "Favoriler" sekmesi boşsa, when görüntülendiğinde, then "Henüz favorin yok 💔" boş durum ekranı gösterilir
- [ ] Given bir ses favorilere eklendiğinde, then VoiceOver "Favorilere eklendi" duyurusu yapar

**Notes:** Favori durumu SwiftData'da saklanmalı. Favoriler sekmesinden de favori çıkarılabilir.

---

### P0 NOISE-008: Son Kullanılanlar
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** son çalınan sesleri görebilmek  
**So that** az önce çaldığım sesi tekrar bulabilirim

**PRD Requirement References:** `PR-008`
**UX Flow References:** Flow 7: Son Kullanılanlar Görüntüleme
**Dependencies:** NOISE-004
**Implementation Boundary:**
- IN: Son kullanılanlar tracking, Son Kullanılanlar sekmesi, kronolojik sıralama (en yeni üstte), max 10 ses
- OUT: Zaman bilgisi gösterimi ("2 dk önce" gibi relative time)

**Acceptance Criteria:**
- [ ] Given bir ses çalındığında, when çalma tamamlandığında, then ses "Son Kullanılanlar" listesinin en üstüne eklenir
- [ ] Given "Son Kullanılanlar" sekmesine geçildiğinde, when sesler varsa, then en son çalınan 10 ses kronolojik sırayla listelenir (en yeni üstte)
- [ ] Given aynı ses tekrar çalındığında, when listeye eklenirse, then eski girişi kaldırılır ve en üste eklenir (duplicate olmaz)
- [ ] Given listede 10 ses varken yeni ses eklendiğinde, when ekleme yapılırsa, then en eski ses listeden çıkarılır
- [ ] Given "Son Kullanılanlar" sekmesi boşsa, when görüntülendiğinde, then "Henüz ses çalınmadı 🔇" boş durum ekranı gösterilir

**Notes:** Son kullanılanlar sadece son 10 sesi tutar. SwiftData veya UserDefaults kullanılabilir.

---

### P1 NOISE-101: Sekmeli Navigasyon
**As a** kendi ses efektlerini biriktiren kullanıcı  
**I want** Tüm Sesler, Favoriler ve Son Kullanılanlar arasında kolayca geçiş yapabilmek  
**So that** istediğim kategorideki seslere hızlıca ulaşabilirim

**PRD Requirement References:** `PR-007`, `PR-008`
**UX Flow References:** Flow 6, Flow 7
**Dependencies:** NOISE-007, NOISE-008
**Implementation Boundary:**
- IN: Tab bar navigasyonu (3 sekme), sekme geçiş animasyonları, state koruma
- OUT: Sekme içeriği (diğer story'lerde tanımlı)

**Acceptance Criteria:**
- [ ] Given ana ekranda, when tab bar görüntülendiğinde, then 3 sekme bulunur: "Tümü", "Favoriler", "Son Kullanılanlar"
- [ ] Given kullanıcı bir sekmeye dokunduğunda, when geçiş yapılırsa, then fade + horizontal slide animasyonu çalışır (200ms)
- [ ] Given sekme değiştiğinde, when yeni sekme yüklenirse, then ilgili sekmenin state'i korunur
- [ ] Given aktif sekme, when görüntülendiğinde, then tab bar'da aktif sekme vurgulanır

**Notes:** Sekme geçişleri anında olmalı, loading indicator gösterilmemeli.

---

### P1 NOISE-102: Kayıt Overlay UI
**As a** arkadaş ortamında eğlenmek isteyen kullanıcı  
**I want** kayıt sırasında görsel geri bildirim görmek  
**So that** kaydın aktif olduğunu ve ne kadar süre geçtiğini bilebilirim

**PRD Requirement References:** `PR-001`
**UX Flow References:** Flow 1: Ses Kaydetme ve Anında Buton Oluşumu
**Dependencies:** NOISE-001
**Implementation Boundary:**
- IN: Tam ekran yarı-saydam overlay, dalgalanma animasyonu, süre sayacı, progress bar, "Bırakarak Durdur" metni
- OUT: Ses kayıt mantığı (NOISE-001'de)

**Acceptance Criteria:**
- [ ] Given kayıt başladığında, when overlay açılırsa, then tam ekran yarı-saydam overlay görünür
- [ ] Given overlay açıkken, when ses kaydediliyorsa, then merkezde dalgalanma animasyonu çalışır
- [ ] Given overlay açıkken, when süre geçiyorsa, then üstte 00:00 formatında süre sayacı güncellenir
- [ ] Given overlay açıkken, when maksimum süre yaklaşıyorsa, then 30 sn'ye kadar dolan progress bar gösterilir
- [ ] Given overlay açıkken, then altta "Bırakarak Durdur" metni görünür
- [ ] Given Reduce Motion açıkken, when overlay açılırsa, then pulse animasyonları devre dışı kalır, basit fade kullanılır

**Notes:** Dalgalanma animasyonu ses şiddetine göre amplitude değişimi gösterebilir (optional).

---

## Coverage Map

### PRD Requirement Coverage
| Requirement | Story ID(s) |
|-------------|-------------|
| PR-001 (Anlık ses kaydı, max 30 sn) | NOISE-001, NOISE-102 |
| PR-002 (Anında buton dönüşümü, <500ms) | NOISE-002 |
| PR-003 (10+ hazır komik ses efekti) | NOISE-003 |
| PR-004 (Düşük latency ses oynatma, <200ms) | NOISE-004 |
| PR-005 (WhatsApp/diğer uygulamalarla paylaşım) | NOISE-005 |
| PR-006 (Kaydedilen sesleri silme) | NOISE-006 |
| PR-007 (Favori sesler işaretleme ve görüntüleme) | NOISE-007, NOISE-101 |
| PR-008 (Son kullanılanlar listesi, son 10) | NOISE-008, NOISE-101 |

### UX Flow Coverage
| Flow | Story ID(s) |
|------|-------------|
| Flow 1: Ses Kaydetme ve Anında Buton Oluşumu | NOISE-001, NOISE-002, NOISE-102 |
| Flow 2: Ses Oynatma | NOISE-003, NOISE-004 |
| Flow 3: WhatsApp Paylaşımı | NOISE-005 |
| Flow 4: Favori Ekleme/Çıkarma | NOISE-007 |
| Flow 5: Ses Silme | NOISE-006 |
| Flow 6: Favoriler Sekmesi | NOISE-007, NOISE-101 |
| Flow 7: Son Kullanılanlar | NOISE-008, NOISE-101 |

### Screen/Component Coverage
| Screen/Component | Story ID(s) |
|------------------|-------------|
| Ana Ekran (Tüm Sesler) | NOISE-003, NOISE-004, NOISE-005, NOISE-007 |
| Kayıt Aktif Ekranı (Overlay) | NOISE-001, NOISE-102 |
| Favoriler Sekmesi | NOISE-007, NOISE-101 |
| Son Kullanılanlar Sekmesi | NOISE-008, NOISE-101 |
| Ses Butonu | NOISE-002, NOISE-004, NOISE-005, NOISE-006, NOISE-007 |
| Kaydet FAB | NOISE-001, NOISE-102 |

## Summary (for downstream agents)

```yaml
feature: "Friends Noise - Mizahi Soundboard Uygulaması"
source_artifacts:
  prd: "docs/friends-noise/prd.md"
  ux: "docs/friends-noise/ux.md"
story_ids:
  p0: ["NOISE-001", "NOISE-002", "NOISE-003", "NOISE-004", "NOISE-005", "NOISE-006", "NOISE-007", "NOISE-008"]
  p1: ["NOISE-101", "NOISE-102"]
coverage:
  prd_requirements:
    PR-001: ["NOISE-001", "NOISE-102"]
    PR-002: ["NOISE-002"]
    PR-003: ["NOISE-003"]
    PR-004: ["NOISE-004"]
    PR-005: ["NOISE-005"]
    PR-006: ["NOISE-006"]
    PR-007: ["NOISE-007", "NOISE-101"]
    PR-008: ["NOISE-008", "NOISE-101"]
  ux_flows:
    "Flow 1: Ses Kaydetme ve Anında Buton Oluşumu": ["NOISE-001", "NOISE-002", "NOISE-102"]
    "Flow 2: Ses Oynatma": ["NOISE-003", "NOISE-004"]
    "Flow 3: WhatsApp Paylaşımı": ["NOISE-005"]
    "Flow 4: Favori Ekleme/Çıkarma": ["NOISE-007"]
    "Flow 5: Ses Silme": ["NOISE-006"]
    "Flow 6: Favoriler Sekmesi": ["NOISE-007", "NOISE-101"]
    "Flow 7: Son Kullanılanlar": ["NOISE-008", "NOISE-101"]
dependencies:
  NOISE-001: []
  NOISE-002: ["NOISE-001"]
  NOISE-003: []
  NOISE-004: ["NOISE-002", "NOISE-003"]
  NOISE-005: ["NOISE-004"]
  NOISE-006: ["NOISE-002"]
  NOISE-007: ["NOISE-004"]
  NOISE-008: ["NOISE-004"]
  NOISE-101: ["NOISE-007", "NOISE-008"]
  NOISE-102: ["NOISE-001"]
implementation_risks:
  - "NOISE-002: 500ms buton oluşum süresi - ses işleme + SwiftData write + UI update optimize edilmeli"
  - "NOISE-004: 200ms oynatma latency - AVAudioPlayer preload/cache stratejisi gerekli"
  - "NOISE-003: Hazır seslerin lisansı PRD'de açık soru"
  - "NOISE-001/NOISE-102: Mikrofon izin yönetimi ve kullanıcı deneyimi"
recommended_story_order:
  - "NOISE-003 (Hazır sesler - bağımsız, test için kullanılabilir)"
  - "NOISE-001 (Ses kayıt altyapısı)"
  - "NOISE-102 (Kayıt overlay UI)"
  - "NOISE-002 (Buton oluşumu - kayıt sonrası)"
  - "NOISE-004 (Ses oynatma - temel özellik)"
  - "NOISE-005 (Paylaşım)"
  - "NOISE-006 (Silme)"
  - "NOISE-007 (Favoriler)"
  - "NOISE-008 (Son kullanılanlar)"
  - "NOISE-101 (Navigasyon - sona bırakılabilir)"
personas:
  - "arkadaş ortamında eğlenmek isteyen kullanıcı"
  - "kendi ses efektlerini biriktiren kullanıcı"
```

## Handoff Contract

**Next Agent:** `task-planner`

**Required Artifacts:**
- `docs/friends-noise/stories.md` (bu doküman)
- `docs/friends-noise/prd.md`
- `docs/friends-noise/ux.md`

**Recommended Artifacts:**
- `docs/friends-noise/brainstorm.md`

**Critical Inputs:**
- 10 user story (8 P0, 2 P1)
- Story bağımlılıkları (dependency graph)
- PRD ve UX coverage map
- Acceptance criteria (Given/When/Then formatında)
- Implementation boundary'ler (in/out scope)
- Implementation risks
- Recommended story order

**Sections That Must Not Change:**
- Story IDs (NOISE-001 - NOISE-102)
- Acceptance criteria intent
- Dependencies
- Implementation Boundary
- Coverage map

**Mapping Rules:**
- Her P0 requirement (PR-001 - PR-008) en az bir story'ye map edilmiştir
- Her primary UX flow (7 adet) en az bir story'ye map edilmiştir
- Story'ler bağımsız implement edilebilecek şekilde tasarlanmıştır
- Dependency graph takip edilerek implementasyon sırası belirlenmelidir
