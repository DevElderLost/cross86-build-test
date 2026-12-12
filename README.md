# cross86-build-test

Repo build untuk [DevElderLost/cross86-test](https://github.com/DevElderLost/cross86-test) (fork/salinan asLody/cross86) (translator x86/x86-64 → ARM64, Rust)
supaya bisa dipakai di Winlator-Ludashi sebagai alternatif FEX/Box.

Source cross86 **tidak disalin ke repo ini**: workflow mengunduh tarball dari
`codeload.github.com` pada saat build; repo dan ref bisa dipilih lewat input `cross86_repo` / `cross86_ref`.
Setelah diunduh, semua `patches/*.patch` diterapkan berurutan.

## Cara pakai
1. Actions → **Build cross86 (Winlator package)** → Run workflow (isi `cross86_ref` bila perlu).
2. Unduh artifact `cross86-winlator`:
   - `cross86-<sha8>.wcp` → pasang lewat Winlator (Components/Contents → Install, tipe **Cross86**)
   - `cross86-<sha8>.tzst` → arsip mentah `cross86-arm64ec.dll`, `cross86-wow64.dll`, `cross86-cache-service.exe`
3. Terapkan `cross86-winlator.patch` ke Winlator-Ludashi-test (branch `4.1-experimental-fix`):
   `git apply cross86-winlator.patch`
4. Di container ARM64EC pilih Emulator → **Cross86**.

## Catatan
- Butuh Wine ARM64EC yang membaca `HKLM\Software\Microsoft\Wow64\{amd64,x86}` (proton arm64ec kamu sudah begitu).
- Toolchain: Rust stable + LLVM-MinGW (ARM64X), sama seperti CI upstream.
