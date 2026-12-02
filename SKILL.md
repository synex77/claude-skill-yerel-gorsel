---
name: yerel-gorsel
description: "Bilgisayarda ücretsiz ve yerel olarak görsel üretir (Open Generative AI'ın sd.cpp motoru + Z-Image Turbo, RTX 3050). Kullanıcı 'görsel üret', 'resim çiz', 'şunun görselini yap', 'yerel görsel', 'Open Generative AI ile çiz', kapak/poster/arka plan/illüstrasyon/thumbnail görseli istediğinde ya da animasyon için kare/arka plan resmi gerektiğinde kullan. Kredi ya da API anahtarı istemez."
---

# Yerel görsel üretimi

Kullanıcı Türkçe konuşur. Kısa cevap ver.

Motor: stable-diffusion.cpp `sd-cli.exe` (CUDA 12) + **Z-Image Turbo** (Q4), Qwen3-4B metin çözücü ve FLUX VAE. Hepsi `%USERPROFILE%\OpenGenerativeAI\local-ai\` altında (`bin\`, `models\`, `tmp\`). Open Generative AI masaüstü uygulaması da aynı klasörü kullanır (kullanıcı ortam değişkeni `OPEN_GENERATIVE_AI_LOCAL_AI_DIR`). İnternet, hesap, kredi gerekmez.

## Kullanım

```powershell
& "$env:USERPROFILE\.claude\skills\yerel-gorsel\ciz.ps1" -Prompt "..." -Oran 16:9 -Ad "kapak"
```

- `-Prompt`: **İngilizce** yaz (model İngilizce'yi çok daha iyi anlar). Kullanıcı Türkçe anlattıysa sen çevir ve ayrıntılandır: konu, ortam, ışık, kamera/çekim açısı, stil (photo, 3D render, flat vector, watercolor, anime…). Görselde yazı olacaksa yazıyı tek tırnak içinde ver ve kısa tut; Türkçe harfler (Ç, Ş, Ğ, İ) doğru çıkıyor.
- `-Oran`: `1:1` (1024²), `16:9` (1344×768), `9:16` (768×1344, reels/story), `4:3` (1152×896), `3:4` (896×1152).
- `-Adim`: varsayılan 8 (Turbo için ideal).
- `-Seed`: aynı görseli tekrar üretmek ya da küçük değişiklik yapmak için. Çıktı satırı kullanılan seed'i yazar.
- `-Adet`: birden çok varyasyon (her biri ayrı seed, art arda üretilir).
- `-Ad`: dosya adı (uzantısız, Türkçe karakter olabilir). `-Klasor`: çıktı klasörü; varsayılan `Resimler\Yerel Görseller` (OneDrive).
- `-Negatif`: istenmeyenler (Turbo'da etkisi zayıf, cfg 1.0).

Bir görsel RTX 3050'de **50–110 sn** sürer. Komut 2 dakikayı aşabilir: tek görselde `timeout` 600000 ver; birden fazla görselde komutu arka planda çalıştır.

## Akış
1. İsteği İngilizce, ayrıntılı bir prompt'a çevir; oranı amaca göre seç.
2. `ciz.ps1`'i çalıştır; son satır `OK <yol> seed=<n> <süre>` olmalı.
3. Çıkan PNG'yi `Read` ile kendin incele; istekle uyuşmuyorsa prompt'u düzeltip bir kez daha dene.
4. Kullanıcıya dosyayı `SendUserFile` ile gönder; kısa açıklama + seed yaz.

## Önemli
- Motor **bilerek eski sürüm**: sd.cpp `master-672-1f9ee88` (2026-06-03). Sonraki sürümlerdeki yeni bellek yöneticisi bu bilgisayarda (6 GB VRAM, ~4 GB boş RAM) 1024 px'te "RAM graph capacity exceeded" hatasıyla çöküyor. Motoru güncelleme; Open Generative AI'da "motoru yeniden kur" deme.
- `ciz.ps1` UTF-8 **BOM'lu** kaydedilmeli (PowerShell 5.1 yoksa Türkçe harfleri bozar). sd-cli Türkçe karakterli çıktı yolunu bozduğu için betik önce `tmp\`'ye yazıp sonra taşır.

## Sorun giderme
- **Bellek hatası / çökme:** ekran kartı kullanan programları (oyun, Open Generative AI, çok sekmeli tarayıcı) kapat; daha küçük oran dene (`3:4`/`4:3`).
- **Çok yavaş (dakikalarca):** `bin\` içinde `ggml-cuda.dll` (ya da `stable-diffusion.dll`) ve `cudart64_12.dll`, `cublas64_12.dll`, `cublasLt64_12.dll` olmalı; yoksa motor CPU'da çalışıyordur.
- Bu motor video üretmez. Yazıdan video için `yerel-video` skill'i (ComfyUI + LTX, 2026-11-30); 3D sahne için `blender` skill'i. Video üretirken ikisi aynı anda çalışmasın (ekran kartı belleği yetmez).
