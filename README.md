# VIctory Bogdy V2.4 — Pachet Complet + Traducere GTA VI in Limba Romana

Pachet gata configurat (**plug & play**) pentru **Grand Theft Auto VI (PC)** bazat pe **VIctory Bogdy V2.4** (`AMD layer`), cu modul de traducere in limba romana (**`gta6-ro`**) pre-instalat, **fara** shadere precompilate, **fara** salvari personale si **fara** fisiere de sesiune — astfel incat fiecare utilizator are o instalare si configurare curata la prima pornire.

> **Live-uri GTA VI in Romana, update-uri si suport pe TikTok:**
> **[Urmareste @cipriansimi pe TikTok](https://www.tiktok.com/@cipriansimi)**

---

## Descarcare

> ### [DESCARCA ULTIMUL PACHET COMPLET (Releases)](https://github.com/cipriansimion2584-cmyk/gta6-victory-bogdy-ro/releases/latest)
>
> **ATENTIE:** Descarca arhiva **`VIctoryBogdy-V2.4-RO-*.zip`** din sectiunea **Assets** de jos!
> **NU descarca din butonul verde `<> Code -> Download ZIP`** (acela contine doar scripturile, fara executabil si DLL-uri).

---

## Referinte oficiale ale proiectelor incluse

1. **Portul de rulare — `victory-bogdy` pe PortWatch VI:**
   - Pagina proiectului pe PortWatch VI: **[portwatch-vi.xyz/#lab-victory-bogdy](https://portwatch-vi.xyz/#lab-victory-bogdy)**
   - Statistici & stabilitate comunitate (`92.5% Playable`, `96%` rata de rulare): **[portwatch-vi.xyz/lab/#stats/victory-bogdy](https://portwatch-vi.xyz/lab/#stats/victory-bogdy)**
   - Estimator FPS pentru configuratia ta: **[portwatch-vi.xyz/fps/#build=victory-bogdy](https://portwatch-vi.xyz/fps/#build=victory-bogdy)**
   - Versiune impachetata: **VIctory Bogdy V2.4** (`commit d188cf0a`, profil `amd` / `x86-64-v3`), incluzand `SDL3.dll`, DirectX Agility SDK `1.620.2` (`D3D12\`), AMD FSR SDK `2.4.0` (`fsr\`), Intel XeSS SDK `3.0.2` (`xess\`), `shader-replace*\` si `BogdyMenu` (`mods\`).

2. **Modul de traducere in Limba Romana — `gta6-ro`:**
   - Repository oficial: **[github.com/cipriansimion2584-cmyk/gta6-ro](https://github.com/cipriansimion2584-cmyk/gta6-ro)**
   - Inclus fizic in pachet (`winmm.dll` + `tr_yama\01..07_*.tsv`): **572.131 intrari** (meniuri, UI, harta, notificari, SMS, articole, misiuni, iteme/social, 100% povestea principala si dialoguri), **0 impact FPS**, **100% offline**.

---

## Cerinte de sistem (obligatorii inainte de pornire)

- **Windows 10 / 11 x64** si procesor cu **AVX2 / BMI2 / FMA** (AMD Ryzen / Intel generatii moderne).
- Copie locala autorizata a jocului (folderul care contine **`game_scarlett_master.exe`** — *NU este inclusa in pachet*).
- **[PowerShell 7 (`pwsh`)](https://aka.ms/powershell-release?tag=stable)** — sau din terminal:
  ```cmd
  winget install --id Microsoft.PowerShell
  ```
- **[Microsoft Visual C++ Redistributable x64](https://aka.ms/vs/17/release/vc_redist.x64.exe)** — sau din terminal:
  ```cmd
  winget install --id Microsoft.VCRedist.2015+.x64
  ```
- *(AMD Radeon este testat si recomandat; NVIDIA este experimental.)*

---

## Instalare si configurare la prima utilizare

1. **Dezarhiveaza** arhiva `VIctoryBogdy-V2.4-RO-*.zip` complet (cu toate folderele ei) intr-un folder curat, de exemplu `D:\Games\VIctoryBogdy`.
2. *(Optional, recomandat la prima instalare)* Da dublu click pe **`PREGATESTE.cmd`** pentru a pre-compila shaderele si pipeline-urile pentru placa ta video inainte sa pornesti jocul.
3. Da dublu click pe **`JOACA.cmd`** *(sau `PLAY.cmd` / `JUGAR.cmd`)*:
   - *(Daca apare fereastra albastra **Windows protected your PC / SmartScreen**, apasa **More info** / **Mai multe informatii** -> **Run anyway** / **Ruleaza oricum**.)*
   - **La prima pornire:**
     - Daca lipsesc **PowerShell 7** sau **VC++ x64**, scriptul te intreaba `[D/N]` si ti le instaleaza automat via `winget`.
     - **Cauta automat `game_scarlett_master.exe` pe discuri**, iar daca nu il gaseste singur, deschide o fereastra simpla Windows in care selectezi direct fisierul `game_scarlett_master.exe` *(nu mai trebuie sa scrii cai manual)*.
     - Calea se salveaza local in `game-folder.txt` (daca vrei sa alegi alt folder ulterior, sterge `game-folder.txt`).
4. Jocul porneste direct in **Limba Romana (`@cipriansimi`)**, iar shaderele si salvarile tale noi vor fi create curat in `%LOCALAPPDATA%\VIctoryBogdy\`.

---

## Ce NU este inclus intentionat in pachet (pentru instalare curata)

- **Fara shadere precompilate** (`%LOCALAPPDATA%\VIctoryBogdy\bogdy-cache` / `amd-preload-v1`) — se genereaza curat pentru GPU-ul si driverul tau.
- **Fara salvari** (`%LOCALAPPDATA%\VIctoryBogdy\data`) — pornesti campania curat de la zero (sau iti copiezi manual salvarile tale).
- **Fara `game-folder.txt`, log-uri (`*.log`) sau stari personale** — configurare interactiva la prima pornire.

---

## Actualizare traduceri (sau instalare selectiva pe categorii)

Cand apare o versiune noua pe **[cipriansimion2584-cmyk/gta6-ro](https://github.com/cipriansimion2584-cmyk/gta6-ro/releases/latest)**, poti actualiza instant descarcand **`GTA6-RO-Setup.exe`** si apasand **INSTALEAZA / ACTUALIZEAZA** pe folderul unde ai extras `victory-amd.exe` (fara sa iti pierzi salvarile sau shaderele). Din `GTA6-RO-Setup.exe` (`v1.27+`) poti si debifa orice categorie vrei sa ramana in engleza (ex: doar Subtitrari & Misiuni).

---

## Licente si credite

- **VIctory Bogdy V2.4** este distribuit sub licenta **GPL-3.0** (vezi [`LICENSE`](LICENSE), [`NOTICE.md`](NOTICE.md) si folderul [`licenses/`](licenses/)).
- Loader-ul de traducere `winmm.dll` este bazat pe [emretascii/gta6-tr-yama](https://github.com/emretascii/gta6-tr-yama) (licenta MIT).
- Traducere in limba romana: [cipriansimion2584-cmyk/gta6-ro](https://github.com/cipriansimion2584-cmyk/gta6-ro) (`@cipriansimi`).
- Acest repository **nu contine si nu distribuie fisiere originale ale jocului**, chei sau salvari.
