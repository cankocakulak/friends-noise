# UX: Friends Noise - Mizahi Soundboard Uygulaması

## User Goal
Arkadaş grupları arasında anlık eğlence yapmak için hızlıca ses kaydetmek, kaydedilen sesleri buton olarak çalmak ve komik anları WhatsApp üzerinden paylaşmak.

## Visual Direction

### Tone & Feel
Uygulama **mizahi, enerjik, hafif kaotik ama kullanımı net** bir his sunmalı. Bu bir üretkenlik uygulaması değil — eğlence aracı. Renkler canlı, butonlar büyük ve dokunması tatmin edici, animasyonlar hızlı ve oynak. Kullanıcı kayıt yaparken heyecanlı, butonu görünce mutlu hissetmeli.

### Reference Apps
- **Vine (eski)** — Döngüsel, anlık içerik yaratımı hissi
- **Instagram Reels kamera** — Hızlı kayıt, anında sonuç
- **Soundboard Studio** — Ses butonu grid düzeni referansı
- **iOS Voice Memos** — Kayıt UI sadeliği (ama daha eğlenceli versiyonu)

### Color Direction
- **Primary**: Parlak turuncu (#FF6B35) — enerji, eğlence, dikkat çekici
- **Secondary**: Canlı mor (#7B61FF) — vurgular, favori durumları
- **Accent**: Parlak yeşil (#00D26A) — başarı, kayıt aktif durumu
- **Semantic**: 
  - Success: Yeşil (#00D26A)
  - Error: Kırmızı (#FF4444)
  - Warning: Sarı (#FFC107)
- **Neutral**: 
  - Background: Beyaz/Açık gri (#F5F5F7)
  - Card: Beyaz (#FFFFFF)
  - Text Primary: Koyu gri (#1C1C1E)
  - Text Secondary: Orta gri (#8E8E93)

### Typography & Spacing
- **Font**: SF Pro Display (iOS native), semibold başlıklar, regular body
- **Scale**: Büyük butonlar için 20pt+ etiketler, küçük metadata için 13pt
- **Spacing**: Butonlar arası 12pt, ekran kenar boşluğu 16pt
- **Density**: Orta-yoğun — butonlar dokunması kolay, ekran boş görünmemeli

---

## Primary Flows

### Flow 1: Ses Kaydetme ve Anında Buton Oluşumu
- **User Goal**: Hızlıca ses kaydetmek ve hemen çalabilmek
- **Trigger**: Kullanıcı büyük kırmızı "Kaydet" butonuna basılı tutar
- **Steps**:
  1. Kullanıcı ana ekranda "Kaydet" butonuna basılı tutar
  2. Kayıt aktif olduğunu gösteren animasyon başlar (dalgalanma efekti)
  3. Kullanıcı parmağını çektiğinde kayıt otomatik durur
  4. Ses dosyası işlenir (<500ms)
  5. Yeni buton grid'in en üstüne (sol üst) animasyonla belirir
  6. Buton hemen dokunulmaya hazırdır
- **Edge Cases**:
  - **Kayıt çok kısa** (<0.5 sn): "Çok kısa kayıt" toast mesajı, kayıt silinir
  - **Kayıt çok uzun** (>30 sn): Otomatik durur, 30 sn'lik kısım kaydedilir
  - **Depolama dolu**: "Yer kalmadı" uyarısı, kayıt başlamaz
  - **Mikrofon izni yok**: İzin isteme dialogu gösterilir
- **Success State**: Yeni ses butonu grid'de görünür, üzerinde varsayılan isim "Kayıt [Saat:Dakika]"
- **PRD Requirement References**:
  - `PR-001` (Anlık ses kaydı, max 30 sn)
  - `PR-002` (Anında buton dönüşümü, <500ms)

### Flow 2: Ses Oynatma
- **User Goal**: Kaydedilmiş veya hazır bir sesi çalmak
- **Trigger**: Kullanıcı herhangi bir ses butonuna dokunur
- **Steps**:
  1. Kullanıcı butona dokunur
  2. Buton basılı görünümüne geçer (tactile feedback)
  3. Ses anında çalmaya başlar (<200ms latency)
  4. Ses çalarken buton "aktif" durum animasyonu gösterir (pulse/border glow)
  5. Ses bittiğinde buton normal duruma döner
  6. Ses "Son Kullanılanlar" listesinin en üstüne eklenir
- **Edge Cases**:
  - **Ses dosyası bozuk**: "Ses çalınamadı" toast mesajı
  - **Başka ses çalıyor**: Önceki ses durdurulur, yeni ses başlar (interrupt)
  - **Telefon sessiz modda**: Ses yine de çalar (media session)
- **Success State**: Ses başarıyla çalınır, son kullanılanlar güncellenir
- **PRD Requirement References**:
  - `PR-004` (Düşük latency ses oynatma, <200ms)
  - `PR-008` (Son kullanılanlar listesi güncellemesi)

### Flow 3: WhatsApp Paylaşımı
- **User Goal**: Bir sesi arkadaşlarına hızlıca göndermek
- **Trigger**: Kullanıcı ses butonundaki paylaş ikonuna dokunur
- **Steps**:
  1. Kullanıcı ses butonunun köşesindeki paylaş ikonuna dokunur
  2. iOS Share Sheet açılır
  3. WhatsApp seçeneği öne çıkar (son kullanılanlarda varsa)
  4. Kullanıcı WhatsApp'ı seçer
  5. WhatsApp kişi/grup seçim ekranına yönlendirilir
  6. Ses dosyası gönderilir
- **Edge Cases**:
  - **WhatsApp yüklü değil**: Diğer paylaşım seçenekleri gösterilir
  - **Dosya çok büyük**: "Dosya boyutu büyük" uyarısı
  - **Paylaşım iptal**: Share Sheet kapanır, kullanıcı ana ekranda kalır
- **Success State**: Ses dosyası başarıyla paylaşılır
- **PRD Requirement References**:
  - `PR-005` (WhatsApp/diğer uygulamalarla paylaşım)

### Flow 4: Favori Ekleme/Çıkarma
- **User Goal**: Sık kullandığı seslere hızlı erişim sağlamak
- **Trigger**: Kullanıcı ses butonundaki kalp/yıldız ikonuna dokunur
- **Steps**:
  1. Kullanıcı ses butonundaki boş kalp ikonuna dokunur
  2. Kalp ikonu dolu hale gelir (müzikli küçük animasyon)
  3. Ses "Favoriler" sekmesinde görünür
  4. Tekrar dokunulursa kalp boşalır, favorilerden çıkar
- **Edge Cases**:
  - **Favori limiti** (varsa): "Favori limitine ulaşıldı" mesajı
- **Success State**: Ses favori durumu değişir, ilgili sekme güncellenir
- **PRD Requirement References**:
  - `PR-007` (Favori sesler işaretleme ve görüntüleme)

### Flow 5: Ses Silme
- **User Goal**: İstenmeyen sesleri kaldırmak
- **Trigger**: Kullanıcı ses butonuna uzun basar veya düzenleme moduna geçer
- **Steps**:
  1. Kullanıcı ses butonuna uzun basar (1 saniye)
  2. Context menu açılır (Sil, Yeniden Adlandır, Paylaş)
  3. Kullanıcı "Sil" seçeneğini seçer
  4. Onay dialogu gösterilir: "Bu sesi silmek istediğine emin misin?"
  5. Kullanıcı "Sil" derse ses silinir
  6. Grid animasyonla yeniden düzenlenir
- **Edge Cases**:
  - **Silme iptal**: Dialog kapatılır, ses kalır
  - **Hazır ses silme**: Hazır sesler silinemez (opsiyonel: gizlenebilir)
- **Success State**: Ses grid'den kaldırılır, depolama alanı güncellenir
- **PRD Requirement References**:
  - `PR-006` (Kaydedilen sesleri silme)

### Flow 6: Favoriler Sekmesi Görüntüleme
- **User Goal**: Favori seslerine göz atmak ve çalmak
- **Trigger**: Kullanıcı alt navigasyondan "Favoriler" sekmesine dokunur
- **Steps**:
  1. Kullanıcı alt tab bar'dan "Favoriler"e dokunur
  2. Favori sesler grid görünümünde listelenir
  3. Kullanıcı herhangi bir favori sesi çalabilir/paylaşabilir
  4. Favori kaldırma işlemi buradan da yapılabilir
- **Edge Cases**:
  - **Boş favoriler**: "Henüz favori yok" boş durum ekranı gösterilir
- **Success State**: Favori sesler başarıyla görüntülenir
- **PRD Requirement References**:
  - `PR-007` (Favoriler sekmesi)

### Flow 7: Son Kullanılanlar Görüntüleme
- **User Goal**: Yakın zamanda çalınan seslere tekrar erişmek
- **Trigger**: Kullanıcı alt navigasyondan "Son Kullanılanlar" sekmesine dokunur
- **Steps**:
  1. Kullanıcı "Son Kullanılanlar" sekmesine dokunur
  2. En son çalınan 10 ses kronolojik sırayla listelenir (en yeni üstte)
  3. Her ses çalınma zamanı bilgisiyle gösterilir (örn: "2 dk önce")
  4. Kullanıcı sesleri buradan da çalabilir/paylaşabilir
- **Edge Cases**:
  - **Hiç ses çalınmamış**: "Henüz ses çalınmadı" boş durum ekranı
- **Success State**: Son kullanılanlar listesi başarıyla görüntülenir
- **PRD Requirement References**:
  - `PR-008` (Son kullanılanlar listesi, son 10)

---

## Screen/Component Breakdown

### Screen: Ana Ekran (Tüm Sesler)
- **Purpose**: Tüm seslerin (kullanıcı kayıtları + hazır sesler) görüntülendiği ana grid
- **Layout**: 
  - Üstte uygulama başlığı "Friends Noise"
  - Grid: 3 sütunlu esnek grid (adaptive)
  - Her buton kare şeklinde, köşeler yuvarlatılmış (16pt radius)
  - Alt tab bar: "Tümü", "Favoriler", "Son Kullanılanlar"
- **Key elements**:
  - Ses butonları (kare, büyük dokunma alanı)
  - Her butonda: ses adı (alt ortada), favori ikonu (sağ üst köşe), paylaş ikonu (sol üst köşe)
  - Yüzen "Kaydet" FAB (Floating Action Button) — büyük, kırmızı/turuncu, merkez alt
- **Primary action**: Ses çalma (butona dokunma)
- **Edge cases**:
  - **Boş durum**: İlk açılışta hazır sesler olduğu için boş olmamalı
  - **Çok fazla ses**: Scroll ile erişim, lazy loading
- **Flow References**:
  - Flow 2 (Ses Oynatma)
  - Flow 3 (WhatsApp Paylaşımı)
  - Flow 4 (Favori Ekleme)
- **PRD Requirement References**:
  - `PR-003` (Hazır ses kütüphanesi)
  - `PR-004` (Ses oynatma)

### Screen: Kayıt Aktif Ekranı (Overlay)
- **Purpose**: Kayıt sırasında kullanıcıya geri bildirim sağlamak
- **Layout**: 
  - Tam ekran yarı-saydam overlay
  - Merkezde büyük dalgalanma animasyonu (ses dalgası görselleştirmesi)
  - Altta "Bırakarak Durdur" metni
  - Üstte geçen süre sayacı (00:00 formatında)
- **Key elements**:
  - Dalgalanma animasyonu (kaynak ses şiddetine göre)
  - Süre sayacı
  - Maksimum süre progress bar'ı (30 sn'ye kadar dolan çubuk)
- **Primary action**: Parmağı bırakarak kaydı durdurma
- **Edge cases**:
  - **30 sn doldu**: Otomatik durma, başarı mesajı
- **Flow References**:
  - Flow 1 (Ses Kaydetme)
- **PRD Requirement References**:
  - `PR-001` (Anlık ses kaydı)

### Screen: Favoriler Sekmesi
- **Purpose**: Favori seslerin görüntülendiği ekran
- **Layout**: Ana ekranla aynı grid yapısı
- **Key elements**:
  - Favori ses butonları (normal butonlarla aynı, sadece filtrelenmiş)
  - Boş durum: Büyük kalp ikonu + "Henüz favorin yok" metni
- **Primary action**: Favori ses çalma
- **Edge cases**:
  - **Boş favoriler**: Boş durum ekranı
- **Flow References**:
  - Flow 6 (Favoriler Sekmesi)
- **PRD Requirement References**:
  - `PR-007` (Favoriler)

### Screen: Son Kullanılanlar Sekmesi
- **Purpose**: Son çalınan seslerin kronolojik listesi
- **Layout**: 
  - Liste görünümü (tek sütun)
  - Her satırda: ses adı, çalınma zamanı, mini buton
- **Key elements**:
  - Ses satırları
  - Çalınma zamanı (göreceli: "2 dk önce", "1 saat önce")
  - Boş durum: Saat ikonu + "Henüz ses çalınmadı"
- **Primary action**: Ses çalma
- **Edge cases**:
  - **Boş liste**: Boş durum ekranı
- **Flow References**:
  - Flow 7 (Son Kullanılanlar)
- **PRD Requirement References**:
  - `PR-008` (Son kullanılanlar)

### Component: Ses Butonu
- **Purpose**: Bir sesi temsil eden, çalınabilen interaktif eleman
- **Layout**: Kare (1:1 aspect ratio), 16pt corner radius
- **Key elements**:
  - Arka plan: Gradient (turuncu → koyu turuncu) veya tek renk
  - İkon: Ses dalgası ikonu (orta)
  - Etiket: Ses adı (alt orta, 2 satır max, truncate)
  - Favori ikonu: Sağ üst köşe, kalp şeklinde
  - Paylaş ikonu: Sol üst köşe, paylaş oku
- **States**:
  - Normal: Standart görünüm
  - Basılı: %90 scale, koyu renk
  - Aktif (çalıyor): Pulse animasyonu, parlak border
  - Favori: Dolu kalp ikonu (mor)
- **Interaction**:
  - Tek dokunma: Ses çal
  - Uzun basma: Context menu (Sil, Yeniden Adlandır, Paylaş)
- **PRD Requirement References**:
  - `PR-002` (Buton oluşumu)
  - `PR-004` (Ses oynatma)

### Component: Kaydet FAB
- **Purpose**: Yeni ses kaydı başlatma
- **Layout**: Dairesel, büyük (80pt çap), ekranın alt ortasında yüzen
- **Key elements**:
  - İç ikon: Mikrofon
  - Renk: Parlak kırmızı/turuncu
  - Gölge: Yumuşak drop shadow
- **States**:
  - Normal: Standart görünüm
  - Basılı: %95 scale, daha koyu renk
  - Kayıt aktif: Tam ekran overlay'e geçiş
- **Interaction**:
  - Basılı tutma: Kayıt başlar
  - Bırakma: Kayıt durur
- **PRD Requirement References**:
  - `PR-001` (Anlık ses kaydı)

---

## Interaction Patterns

### Dokunma ve Geri Bildirim
- **Tactile Feedback**: Her buton dokunuşunda hafif haptic feedback (light impact)
- **Kayıt sırasında**: Sürekli haptic pulse (daha yoğun)
- **Visual Feedback**: Butonlar basıldığında %90 scale'e küçülür, bırakıldığında bounce back

### Animasyonlar
- **Buton oluşumu**: Scale 0 → 1 + fade in, 300ms, spring easing
- **Grid düzenlenmesi**: Silme/ekleme sonrası smooth reorder, 250ms
- **Kayıt dalgalanması**: Continuous sine wave animation, ses şiddetine göre amplitude değişimi
- **Sekme geçişleri**: Fade + horizontal slide, 200ms

### Navigasyon
- **Tab Bar**: 3 sekme (Tümü, Favoriler, Son Kullanılanlar)
- **Sekme değişimi**: Anında, state korunarak
- **Modal**: Paylaşım için Share Sheet (sistem)
- **Context Menu**: Uzun basma ile ses seçenekleri

### Loading ve Transitions
- **Kayıt işleme**: Inline spinner butonun üzerinde, <500ms
- **Ses çalma**: Anında başlar, loading indicator yok (<200ms hedefi)
- **Paylaşım**: Sistem Share Sheet, native loading

---

## Copy Direction

### Buton Etiketleri
- **Kaydet FAB**: (İkon only, tooltip: "Kaydet")
- **Favori ikonu**: A11y label: "Favorilere ekle"
- **Paylaş ikonu**: A11y label: "Paylaş"

### Boş Durum Mesajları
- **Favoriler boş**: "Henüz favorin yok 💔"
- **Son kullanılanlar boş**: "Henüz ses çalınmadı 🔇"
- **Alt metin**: "Bir ses çaldığında burada görünecek"

### Dialog ve Onaylar
- **Silme onayı**: "Bu sesi silmek istediğine emin misin?"
- **Butonlar**: "Sil" (kırmızı), "İptal"
- **Kısa kayıt hatası**: "Çok kısa bir kayıt yaptın, tekrar dene!"
- **Depolama dolu**: "Yeterli depolama alanı yok. Bazı sesleri silmeyi dene."

### Varsayılan Ses İsimleri
- Format: "Kayıt 14:32" (saat:dakika)
- Hazır sesler: "Fart 💨", "Laugh 😂", "Drum 🥁", "Fail ❌", "Air Horn 📢", "Applause 👏", "Crickets 🦗", "Rimshot 🥁", "Sad Trombone 🎺", "Victory 🏆"

---

## Accessibility

### VoiceOver / Screen Reader
- Tüm butonlar anlamlı label'lara sahip: "Kayıt on dört otuz iki, ses butonu"
- Favori durumu: "Favorilere eklendi" / "Favorilerden çıkarıldı"
- Kayıt sırasında: "Kayıt yapılıyor, süre: 5 saniye"

### Dinamik Tipografi
- Sistem yazı boyutu ayarlarına uyumlu
- Büyük boyutlarda buton etiketleri 2 satırı aşmamalı, truncate

### Renk Kontrastı
- Tüm metinler WCAG AA standardına uygun (4.5:1 kontrast)
- Butonlar renk körlüğüne karşı şekil/ikon farklılığı içermeli

### Dokunma Hedefleri
- Ses butonları: minimum 80x80pt (iOS HIG)
- FAB: 80pt çap
- İkonlar: 44x44pt minimum

### Hareket ve Animasyon
- Reduce Motion açıkken: Pulse animasyonları devre dışı, anlık geçişler
- Kayıt dalgalanması: Statik görsel veya basit fade

---

## Summary (for downstream agents)

```yaml
feature: "Friends Noise - Mizahi Soundboard Uygulaması"
source_artifacts:
  prd: "docs/friends-noise/prd.md"
  brainstorm: "docs/friends-noise/brainstorm.md"
  analysis: ""
primary_flows:
  - name: "Ses Kaydetme ve Anında Buton Oluşumu"
    prd_requirements: ["PR-001", "PR-002"]
  - name: "Ses Oynatma"
    prd_requirements: ["PR-004", "PR-008"]
  - name: "WhatsApp Paylaşımı"
    prd_requirements: ["PR-005"]
  - name: "Favori Ekleme/Çıkarma"
    prd_requirements: ["PR-007"]
  - name: "Ses Silme"
    prd_requirements: ["PR-006"]
  - name: "Favoriler Sekmesi Görüntüleme"
    prd_requirements: ["PR-007"]
  - name: "Son Kullanılanlar Görüntüleme"
    prd_requirements: ["PR-008"]
screens:
  - name: "Ana Ekran (Tüm Sesler)"
    flows: ["Ses Oynatma", "WhatsApp Paylaşımı", "Favori Ekleme"]
  - name: "Kayıt Aktif Ekranı (Overlay)"
    flows: ["Ses Kaydetme ve Anında Buton Oluşumu"]
  - name: "Favoriler Sekmesi"
    flows: ["Favoriler Sekmesi Görüntüleme"]
  - name: "Son Kullanılanlar Sekmesi"
    flows: ["Son Kullanılanlar Görüntüleme"]
components:
  - name: "Ses Butonu"
    flows: ["Ses Oynatma", "WhatsApp Paylaşımı", "Favori Ekleme", "Ses Silme"]
  - name: "Kaydet FAB"
    flows: ["Ses Kaydetme ve Anında Buton Oluşumu"]
p0_requirements_covered:
  - "PR-001"
  - "PR-002"
  - "PR-003"
  - "PR-004"
  - "PR-005"
  - "PR-006"
  - "PR-007"
  - "PR-008"
key_risks:
  - "500ms buton oluşum süresi: ses işleme + UI update optimize edilmeli"
  - "200ms oynatma latency: AVFoundation preload/cache stratejisi gerekli"
  - "Hazır seslerin lisansı: PRD'de açık soru olarak duruyor"
  - "Grid performansı: Çok fazla ses için lazy loading gerekli olabilir"
branding:
  tone: "mizahi, enerjik, hafif kaotik ama kullanımı net"
  colors:
    primary: "#FF6B35"
    secondary: "#7B61FF"
    accent: "#00D26A"
```

---

## Handoff Contract

**Next Agent:** `user-stories`

**Required Artifacts:**
- `docs/friends-noise/prd.md`
- `docs/friends-noise/ux.md` (bu doküman)

**Recommended Artifacts:**
- `docs/friends-noise/brainstorm.md`

**Critical Inputs:**
- 7 primary flow tanımı (kullanıcı hedefi, adımlar, edge case'ler)
- 4 ekran + 2 component detaylı spec'i
- Interaction pattern'ler (animasyon, navigasyon, feedback)
- Copy direction (gerçek metinler, boş durum mesajları)
- Accessibility gereksinimleri
- Visual direction (renkler, tipografi, referanslar)

**Sections That Must Not Change:**
- User Goal
- Primary Flows (7 adet)
- Screen/Component Breakdown
- Interaction Patterns
- P0 requirement coverage mapping

**Mapping Rules:**
- Her primary flow en az bir user story'ye map edilmeli
- Her screen/component en az bir story'de yer almalı
- PR-001 ile PR-008 arası tüm P0 requirement'lar coverage'da kalmalı
- "mizahi, enerjik, hafif kaotik ama kullanımı net" brand tonu korunmalı
