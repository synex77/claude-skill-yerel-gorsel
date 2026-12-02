# Yerel görsel üretimi: Open Generative AI'ın sd.cpp motoru + Z-Image Turbo (RTX 3050 6 GB).
# Kullanım: ciz.ps1 -Prompt "..." [-Oran 1:1|16:9|9:16|4:3|3:4] [-Adim 8] [-Seed 42] [-Ad dosya-adi] [-Negatif "..."] [-Adet 1]
param(
    [Parameter(Mandatory = $true)][string]$Prompt,
    [ValidateSet('1:1', '16:9', '9:16', '4:3', '3:4')][string]$Oran = '1:1',
    [int]$Adim = 8,
    [long]$Seed = -1,
    [string]$Ad = '',
    [string]$Negatif = '',
    [int]$Adet = 1,
    [string]$Klasor = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

# Motor ve modeller burada (Open Generative AI da OPEN_GENERATIVE_AI_LOCAL_AI_DIR ile aynı klasörü kullanır).
# Motor bilerek sd.cpp master-672 (2026-06-03): sonraki sürümlerin bellek yöneticisi 6 GB VRAM + az boş RAM'de 1024 px'te çöküyor.
$LA = Join-Path $env:USERPROFILE 'OpenGenerativeAI\local-ai'
if (-not (Test-Path "$LA\bin\sd-cli.exe") -and $env:OPEN_GENERATIVE_AI_LOCAL_AI_DIR) { $LA = $env:OPEN_GENERATIVE_AI_LOCAL_AI_DIR }
$SD = "$LA\bin\sd-cli.exe"
$M = "$LA\models"
$need = @($SD, "$M\z_image_turbo-Q4_K.gguf", "$M\Qwen3-4B-Instruct-2507-UD-Q4_K_XL.gguf", "$M\ae.safetensors")
foreach ($f in $need) { if (-not (Test-Path $f)) { throw "Eksik dosya: $f (Open Generative AI > Settings > Local Models'tan Z-Image Turbo'yu indir)" } }

$boyut = @{ '1:1' = @(1024, 1024); '16:9' = @(1344, 768); '9:16' = @(768, 1344); '4:3' = @(1152, 896); '3:4' = @(896, 1152) }[$Oran]
if (-not $Klasor) { $Klasor = Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Yerel Görseller' }
New-Item -ItemType Directory -Force $Klasor | Out-Null
if (-not $Ad) { $Ad = 'gorsel-' + (Get-Date -Format 'yyyyMMdd-HHmmss') }
$Ad = ($Ad -replace '[\\/:*?"<>|]', '-')

for ($i = 1; $i -le $Adet; $i++) {
    $s = if ($Seed -ge 0) { $Seed + $i - 1 } else { Get-Random -Maximum 2147483647 }
    $suffix = if ($Adet -gt 1) { "-$i" } else { '' }
    $final = Join-Path $Klasor "$Ad$suffix.png"
    # sd-cli Türkçe karakterli yolları bozuyor: önce ASCII geçici yola yaz, sonra taşı.
    New-Item -ItemType Directory -Force "$LA\tmp" | Out-Null
    $out = "$LA\tmp\gen-$([guid]::NewGuid().ToString('N')).png"
    $a = @(
        '--diffusion-model', "$M\z_image_turbo-Q4_K.gguf",
        '--llm', "$M\Qwen3-4B-Instruct-2507-UD-Q4_K_XL.gguf",
        '--vae', "$M\ae.safetensors",
        '-p', $Prompt,
        '-o', $out,
        '--steps', "$Adim",
        '-W', "$($boyut[0])", '-H', "$($boyut[1])",
        '--cfg-scale', '1.0',
        '--sampling-method', 'euler', '--scheduler', 'simple',
        '--seed', "$s",
        '--vae-tiling', '--diffusion-fa'
    )
    if ($Negatif) { $a += @('-n', $Negatif) }
    $t = [Diagnostics.Stopwatch]::StartNew()
    $ErrorActionPreference = 'Continue'
    $log = & $SD @a 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($code -ne 0 -or -not (Test-Path $out)) {
        $log | Select-Object -Last 25 | ForEach-Object { "$_" }
        throw "sd-cli hata verdi (kod $code)"
    }
    Move-Item $out $final -Force
    "OK $final  seed=$s  $([math]::Round($t.Elapsed.TotalSeconds))s"
}
