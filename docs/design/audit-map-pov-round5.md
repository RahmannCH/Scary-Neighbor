# Audit POV Map Runtime dari Koordinat - Round 5 (R5-02)

Tanggal: 2026-12-13. Jenis: audit statis dari koordinat kode, bukan bukti Studio.
Status: Menunggu Studio playtest. Semua kesimpulan rasa kamera berlabel dugaan.

## Metode dan batas

- Sumber angka: `src/server/Main.server.luau` baris 10 sampai 100 (Lighting, helper
  `part`/`mpart`, semua part map, `LobbySpawn`, `LobbyLantern`, `BasementGlow`).
- Cara hitung: `Position` adalah pusat Part. Tepi = posisi +/- ukuran/2. Tinggi
  lantai = `y + ukuranY/2`.
- Pembanding: `docs/design/visual-prd.md` seksi 4 (kamera), 5 (HUD lobby), 6
  (matriks ruangan), 7 (hierarki glow); `docs/design/flow-state-machine.md`
  seksi 3.1 R1 dan seksi 5 (kamera Lobby orbit teras, hipotesis).
- Pencarian `src` untuk `FieldOfView`, `CameraMaxZoomDistance`, `Material=`,
  `ProximityPrompt`, `SurfaceAppearance`, `MaterialVariant`, `Decal`, `Neon`,
  `CastShadow`, `Atmosphere`, `Bloom`, `ColorCorrection`, `MeshPart`, `WedgePart`,
  `Cylinder`, `Sphere`, `Seat`, `ClickDetector`, `Teleport`, `CFrame.new`:
  nol hasil. Artinya kamera khusus, material eksplisit, prompt, dan props
  bentuk selain Part kotak memang belum ada di kode, bukan belum terbaca.
- Batas: belum ada screenshot Studio. Dugaan POV wajib dibaca sebagai dugaan
  sampai Owner screenshot spawn, teras, dalam rumah, dan orbit lobby.

## 1. Tabel geometri

Semua ukuran dan posisi dari `Main.server.luau`. Kolom masalah adalah bacaan
POV dari koordinat, bukan bukti tampilan.

| Objek (baris) | Ukuran (stud) | Posisi pusat | Tepi penting | Masalah POV |
| --- | --- | --- | --- | --- |
| Baseplate (46) | 160x1x160 | (0,-0.5,0) | atas y0, x -80..80, z -80..80 | Tanah polos besar. Di atasnya hanya rumah, teras, spawn, hedge. Tidak ada jalan, gang, pohon, pagar, atau genangan. |
| LobbySpawn (62-66) | 24x1x24 | (0,0.6,42) | atas y1.1, x -12..12, z 30..54 | Satu pad spawn datar untuk semua pemain. Bukan enam podium (PRD seksi 5 dan 6). Tepi belakang z54 tumpang tindih hedge 1 stud (hitung di seksi 2). |
| LobbyLantern (76-82) | 1x1x1 | (0,4,42) | y 3.5..4.5, x/z pusat spawn | Kubus melayang tanpa tiang, rantai, atau rumah lampu, tepat di sumbu tengah spawn di tinggi badan. Risiko besar menghalangi pandangan awal. Non-collide, jadi pemain menembusnya. |
| HedgeFront (60) | 56x5.2x2 | (0,3.1,54) | x -28..28, y 0.5..5.7, z 53..55 | Balok hijau raksasa di belakang spawn. Nama "Front" menyesatkan: posisi z54 ada di selatan spawn, belakang pemain yang menghadap rumah di utara (z makin kecil). Kamera mundur dari pemain masuk ke balok ini. |
| LobbyPorch (47) | 40x1x10 | (0,0.55,24) | atas y1.05, x -20..20, z 19..29 | Slab datar tanpa atap teras, tiang, atau pagar. Lebih sempit dari fasad rumah (x -28.5..28.5). |
| HouseFoundation (48) | 57x1x45 | (0,0.55,-4) | atas y1.05, x -28.5..28.5, z -26.5..18.5 | Lantai dasar satu slab menutup seluruh rumah termasuk area pit basement. Inilah penutup yang membuat basement tidak terjangkau (seksi 3). |
| FoyerFloor (49) | 18x1x22 | (-13,1.05,6) | atas y1.55, x -22..-4, z -5..17 | Slab kayu (warna saja) tanpa tangga besar, jam, atau cermin PRD seksi 6. Tidak menjangkau dinding: celah barat x -28..-22 selebar 6 stud masih fondasi polos. |
| LivingFloor (50) | 20x1x22 | (14,1.05,6) | atas y1.55, x 4..24, z -5..17 | Sama: tanpa sofa, perapian, atau piano PRD. Celah timur x 24..28 selebar 4 stud fondasi polos. Antara foyer dan living ada kanal tengah x -4..4 selebar 8 stud yang hanya fondasi. |
| FrontWallLeft (53) | 24x10x1 | (-16.5,6,18.5) | x -28.5..-4.5, y 1..11 | Fasad polos tanpa jendela, kusen, atau trim. |
| FrontWallRight (54) | 24x10x1 | (16.5,6,18.5) | x 4.5..28.5, y 1..11 | Sama. |
| FrontWallTop (55) | 9x3x1 | (0,9.5,18.5) | x -4.5..4.5, y 8..11 | Lintel pintu setebal 3 stud. Batas bawah lintel y8 menentukan tinggi bersih pintu. |
| BackWall (56) | 57x10x1 | (0,6,-26.5) | x -28.5..28.5, y 1..11, z -27..-26 | Dinding belakang polos, tanpa bukaan. |
| LeftWall (57) | 1x10x45 | (-28.5,6,-4) | x -29..-28, z -26.5..18.5, y 1..11 | Dinding samping polos, tanpa jendela. Sudutnya overlap dengan dinding depan dan belakang, jadi tidak ada celah sudut. |
| RightWall (58) | 1x10x45 | (28.5,6,-4) | x 28..29, z -26.5..18.5, y 1..11 | Sama. |
| Roof (59) | 60x1x48 | (0,11.5,-4) | x -30..30, z -28..20, y 11..12 | Slab rata setebal 1, overhang 1 sampai 1.5 stud. Tanpa kemiringan, ridge, fascia, talang, cerobong, atau dormer. Melanggar metode visual (skill `sn-visual-hd`: atap miring) dan membuat loteng PRD seksi 6 tidak punya bentuk. Dari orbit luar, rumah terlihat seperti kotak berpenutup rata. |
| BasementDoor (51) | 6x7x1 | (0,4.6,-12) | x -3..3, y 1.1..8.1, z -12.5..-11.5 | Slab polos tanpa enam lock, gagang, atau engsel (PRD seksi 6: pintu enam lock). Bukan partisi sungguhan: di atasnya terbuka ke roof (y 8.1..11) dan di sisinya kanal selebar itu tetap terbuka, pemain bisa mengelilingi. |
| BasementPit (52) | 17x1x15 | (0,-9.5,-20) | atas y-9, x -8.5..8.5, z -27.5..-12.5 | Pit hanya lantai di dasar volume tertutup. Di atasnya berurutan: fondasi (y 0.05..1.05), baseplate (y -1..0), lalu ruang kosong y -9..-1. Tidak ada lubang, tangga, atau jalan turun di kode mana pun. |
| BasementGlow (89-95) | 1x1x1 | (0,-3,-20) | y -3.5..-2.5, non-collide | Kubus cahaya berada di bawah baseplate, di dalam volume tertutup. Dari POV normal kubus ini tidak terlihat. Cahayanya mungkin bocor menerangi lantai bawah fondasi, itu dugaan yang wajib dibuktikan screenshot, bukan fakta. |

Catatan struktur umum: dinding bawah y1 tertanam 0.05 ke fondasi (atas y1.05),
atas dinding y11 menyentuh bawah roof y11 persis. Jadi volumenya tertutup rapat:
2 dinding depan plus lintel, belakang, samping, roof, fondasi. Tidak ada
jendela sama sekali di kode. Tidak ada partisi dalam selain dua lantai foyer
dan living yang dipisahkan kanal. Ruang dapur, kamar mandi, kamar biru, kamar
merah, ruang baca, dan loteng dari PRD seksi 6 belum ada geometrinya.

## 2. Hitungan celah pintu depan dan jalur pemain

### Celah pintu (eksplisit dari baris 53-55)

- FrontWallLeft: pusat x -16.5, lebar 24, tepi dalam = -16.5 + 24/2 = -4.5.
- FrontWallRight: pusat x 16.5, lebar 24, tepi dalam = 16.5 - 24/2 = 4.5.
- Lebar bersih celah = 4.5 - (-4.5) = 9.0 stud.
- FrontWallTop: pusat y 9.5, tinggi 3, batas bawah = 9.5 - 3/2 = 8.0.
- Dinding mulai di y 6 - 10/2 = 1.0. Tinggi bersih dari dasar dinding = 7.0 stud.
- Dari permukaan jalan porch/fondasi (atas y1.05) ke lintel y8 = 6.95 stud.
- Kedalaman kusen = tebal dinding 1 stud (z 18..19). Tidak ada daun pintu,
  kusen, ambang, atau handle. Celah ini persis sejajar kanal tengah x -4..4
  (lebar 8) di antara FoyerFloor dan LivingFloor, plus 0.5 stud di tiap sisi.

Lebar 9 stud adalah pintu ganda yang sangat lega untuk avatar Roblox
(lebar badan sekitar 2 stud). Secara koordinat jalur ini lolos dengan sisa
banyak. Soal rasa sempit atau lega di layar tetap dugaan sampai screenshot.

### Jalur spawn ke foyer (sumbu x=0, bergerak ke z makin kecil)

1. Spawn (0,0.6,42), atas y1.1, z 30..54. Pemain muncul di pad ini.
2. Turun 1.1 stud ke baseplate (atas y0) di celah z 29..30 selebar 1 stud.
   Bibir turun 1.1 stud ini dugaan bisa menahan jalan tanpa lompat.
   Wajib playtest, jangan ditebak dari angka saja.
3. Naik ke LobbyPorch (atas y1.05) untuk z 19..29. Lolos lurus.
4. Celah z 18.5..19 selebar 0.5 stud turun ke baseplate y0, lalu naik lagi
   1.05 stud ke HouseFoundation. Dua bibir kecil berurutan di depan pintu.
   Dugaan: terasa sebagai tangga mini yang ganjil dalam playtest.
5. Celah pintu x -4.5..4.5 di z 18.5. Lurus dari spawn, tanpa halangan
   di sumbu x=0. Tidak ada properti lain di koridor spawn-plantai ini.
6. Masuk ke kanal tengah x -4..4 di atas fondasi (atas y1.05). FoyerFloor
   (atas y1.55) di kiri mulai x-4, LivingFloor di kanan mulai x4, masing-masing
   naik 0.5 stud dari kanal. Ke depan lurus, BasementDoor terlihat di z-12,
   jarak 30.5 stud dari dinding depan.

Kesimpulan jalur: spawn, porch, fondasi, pintu, foyer/living terhubung
secara koordinat dalam satu garis lurus sumbu x=0. Tidak ada penyumbatan
geometri di jalur utama. Masalahnya bukan ketertutup, tapi bibir naik turun
1.1, 1.05, dan 0.5 stud yang belum terbukti kelancaran jalan kaki tanpa lompat.

### Apakah interior terlihat dari spawn luar?

- Pemain di spawn (0,42) menghadap utara. Dinding depan z18.5 berjarak
  23.5 stud. Satu-satunya jalan pandang adalah celah pintu 9x6.95 stud.
- Dari titik pandang di sumbu tengah, kerucut pandang yang lolos pintu
  melebar ke dalam. Pada z6 (tengah foyer/living), lebar pandang perkiraan
  menembus pintu: 9 x (36/23.5) = sekitar 13.8 stud, yaitu x -6.9..6.9.
  Itu hanya kanal tengah dan tepi dalam kedua lantai.
- Pusat FoyerFloor (x-13) dan pusat LivingFloor (x14) tertutup
  FrontWallLeft dan FrontWallRight dari spawn. Landmark PRD (tangga foyer,
  sofa living) kalaupun ada nanti tidak terlihat dari spawn.
- Yang terlihat lurus dari spawn lewat pintu: kanal fondasi dan
  BasementDoor di ujung (x -3..3, z-12), sejajar sumbu pandang.
- Roof slab y11..12 menutup pandangan orbit dari atas. Kamera orbit lobby
  hipotesis (flow R1: FOV 66, max zoom 26, orbit diorama teras) belum ada
  kodenya di `src`: pencarian `FieldOfView` dan `CameraMaxZoomDistance`
  nol hasil. Dugaan: dengan kamera bawaan, zoom keluar ke selatan akan
  menabrak HedgeFront (z53..55, tinggi sampai y5.7), dan orbit tinggi akan
  mentok roof. Radius orbit 26 hipotesis berarti kamera bisa sampai
  z 42+26 = 68, jauh di belakang hedge. Ini dugaan kuat dari koordinat,
  tetap butuh screenshot orbit untuk membuktikan tabrakannya.

### Basement tidak terjangkau secara geometri

- BasementPit di (0,-9.5,-20), atas y-9. Di atas pit bertumpuk tanpa lubang:
  HouseFoundation y 0.05..1.05 (z -26.5..18.5 menutup pit z -27.5..-12.5),
  Baseplate y -1..0 (z -80..80 menutup semua), FoyerFloor dan LivingFloor
  di depannya. Pemain berdiri di atas fondasi y1.05 tidak bisa jatuh ke pit
  karena tidak ada pukulan lubang di Part mana pun (Part prosedural runtime
  tidak bisa boolean tanpa Union, dan tidak ada Union di kode).
- BasementDoor (0,4.6,-12) adalah slab solid collide di atas fondasi.
  Di belakangnya (z -12.5 ke belakang) tetap fondasi rapat sampai BackWall.
  Tidak ada tangga turun dari y1.1 ke pit atas y-9. Selisih turun yang
  dibutuhkan 10 stud, geometrinya nol.
- BasementGlow (0,-3,-20) menggantung di ruang kosong bawah baseplate.
  Kubus dan cahayanya tersegel. Pemain normal tidak bisa melihat atau
  mencapai sumber cahaya ini.
- Akibat POV: basement, kurungan, dan generator dari PRD seksi 6 belum
  punya ruang yang bisa dimainkan. Pintu di z-12 hari ini hanya slab hias
  di kanal, dan pit di bawahnya tidak punya jalan masuk.

## 3. Cahaya dan material dibanding visual PRD

### Lighting global (baris 10-16)

- `ClockTime = 0.2` (malam), `GeographicLatitude = 45`.
- `Ambient = 13,15,31`, `OutdoorAmbient = 20,23,36` (indigo sangat gelap).
- `FogColor = 18,23,41`, `FogStart = 40`, `FogEnd = 220`.
- Tidak ada `Atmosphere`, `Sky`, `Bloom`, `ColorCorrection`, atau light
  arah tambahan di kode (pencarian nol hasil).

Bacaan POV:

- Fog mulai di 40 stud. Dari spawn pusat ke dinding depan 23.5 stud,
  jadi fasad dan teras belum kena fog. Ke BackWall 68.5 stud mulai
  terasa, tapi tertutup dinding. Di skala map ini fog hampir tidak
  bekerja untuk playtest awal. Dugaan: aman, bukan penghalang pandang.
- Interior tertutup roof dan dinding, tanpa jendela. Tanpa sumber cahaya
  praktis, interior hanya mengandalkan `Ambient` datar 13,15,31 yang
  menembus semua permukaan secara rata. Dugaan kuat dari kode: foyer dan
  living nyaris hitam datar, tanpa bayangan dan tanpa fokus. Tapi angka
  terang akhir di layar tetap wajib screenshot dari dalam foyer, karena
  tone mapping client ikut bermain.
- PRD seksi 1 menargetkan "gelap bukan hitam" dan interior hangat.
  Runtime hari ini belum memenuhi target itu di interior.

### Cahaya praktis

Hanya 2 PointLight di seluruh map (baris 83-87 dan 96-100):

| Sumber | Brightness | Range | Jarak kunci dari koordinat | Bacaan |
| --- | --- | --- | --- | --- |
| LobbyLantern (0,4,42) | 2 | 32 | Ke pintu depan: 42-18.5 = 23.5 (dalam range). Ke pusat FoyerFloor (-13,6): sqrt(13^2+36^2) = 38.3, di luar range. Ke pusat LivingFloor (14,6): 38.6, di luar range. | Teras dan fasad depan terlayani. Interior foyer dan living tidak terjangkau sumber ini. Kubus lentera sendiri bukan material Neon, jadi cahayanya hanya menerangi sekitar, bukan memancarkan permukaan. |
| BasementGlow (0,-3,-20) | 1.2 | 26 | Ke BasementDoor (0,4.6,-12): sekitar 11 (dalam range), tapi tersegel fondasi dan baseplate. Ke atas FoyerFloor: sekitar 29.4, di luar range. | Secara niat cocok "hijau pucat basement" PRD, secara geometri terkunci di bawah tanah. Kebocoran cahaya ke lantai atas adalah dugaan, wajib screenshot. |

Perbandingan budget skill `sn-visual-hd`: fondasi menargetkan 13 PointLight
map, maks 20 simultan, plus 6 SpotLight senter. Runtime baru memakai 2.
Yang kurang bukan jumlah mentahnya, melainkan cakupan per ruangan PRD
seksi 6: foyer lampu gantung hangat, living lampu hangat, dapur putih
kehijauan, kamar lampu meja, basement hijau pucat. Baru teras (amber) dan
basement (hijau, tersegel) yang punya sumber. Foyer dan living yang hari
ini sudah punya lantai justru gelap tanpa sumber.

### Material dan detail permukaan

- Helper `part` (baris 18-30) hanya mengisi Size, Position, Color, Anchored,
  CanCollide, TopSurface dan BottomSurface Smooth. Tidak ada penetapan
  `Material` di file ini sama sekali (pencarian nol hasil).
- Akibatnya semua Part dan SpawnLocation memakai Material bawaan
  SmoothPlastic. FoyerFloor cokelat kayu, fondasi abu beton, dinding cokelat
  bata, semuanya plastik polos yang dibedakan hanya oleh RGB.
- PRD menuntut WoodPlanks, beton, dan bata yang berbeda karakter. Enum
  Material bawaan Roblox untuk itu tersedia tanpa upload dan tanpa asset ID.
  Yang butuh upload dan moderasi (SurfaceAppearance PBR, MeshPart hero,
  decal) memang belum boleh dikarang ID-nya, tapi tahap Material bawaan
  ini belum disentuh sama sekali.
- Tidak ada `MaterialVariant`, `Decal`, `Texture`, `Reflectance`,
  `Transparency`, atau variasi roughness. Semua permukaan sama halus.
- Layered geometry dari skill (wainscot, kusen, muntin, panel inset, trim,
  bevel visual) nol di kode. Tidak ada WedgePart, Cylinder, Sphere, atau
  CornerWedge. Semua sudut 90 derajat tajam, semua bentuk kotak utuh.
- Affordance: tidak ada `ProximityPrompt`, `ClickDetector`, atau `Seat`.
  Tidak ada kursi, meja, lemari, pohon, atau pagar selain HedgeFront.
  Enam podium lobby PRD seksi 5 dan 6 belum ada: hanya satu SpawnLocation
  24x24. String light dan papan judul teras juga belum ada.
- Hierarki glow PRD seksi 7 (tier 0 sampai 4): belum diterapkan sebagai
  sistem. Tidak ada part Neon. Dua PointLight di atas adalah satu-satunya
  cahaya praktis, dan tier landmark, interactable, objective, danger
  belum punya representasi visual di map runtime.

## 4. Fix yang butuh screenshot Owner sebelum disentuh

Jangan poles buta. Semua butir di bawah butuh screenshot Studio dulu,
sesuai urut baca: spawn view, teras menghadap pintu, dalam foyer/living,
orbit lobby, dan eksterior rumah dari gang.

1. Screenshot spawn menghadap rumah: buktikan dugaan lentera (0,4,42)
   menghalangi badan dan pandangan awal, dan hedge (z53..55) masuk ke
   kamera mundur. Baru setelah itu tentukan posisi baru lentera dan hedge
   (misalnya lentera ke tiang teras, hedge digeser atau dipendekkan).
   Tumpang tindih spawn-hedge 1 stud (z53..54) terbukti dari koordinat,
   tapi posisi pengganti butuh bukti pandang.
2. Screenshot jalan spawn, lewat porch, pintu, sampai kanal foyer:
   buktikan bibir turun 1.1 dan naik 1.05 serta 0.5 stud mengganggu jalan
   kaki. Baru tentukan apakah bibir diratakan atau dibuat tangga kecil
   berhierarki yang terbaca.
3. Screenshot dalam foyer dan living dari pintu: bukti terang akhir
   Ambient indigo tanpa cahaya praktis. Baru tentukan jumlah dan posisi
   PointLight interior (budget skill: 13 map, 20 simultan) dan apakah
   kebocoran BasementGlow terlihat dari atas fondasi.
4. Screenshot eksterior dari gang dan orbit lobby hipotesis
   (FOV 66, zoom 26): buktikan roof slab rata terbaca sebagai penutup
   kotak, dan tabrakan orbit dengan roof serta hedge. Baru rancang atap
   miring, fascia, dan talang. Jangan bangun atap sebelum siluet dasar
   terbukti dari screenshot.
5. Screenshot material di lampu malam: buktikan SmoothPlastic polos
   membuat lantai kayu dan dinding bata tidak terbaca. Baru tetapkan
   Enum Material bawaan per permukaan (WoodPlanks, Concrete, Brick)
   sebagai tahap tanpa upload. SurfaceAppearance PBR dan decal tetap
   tahap upload kemudian, tanpa mengarang asset ID.
6. Screenshot enam slot lobby: hari ini hanya satu SpawnLocation 24x24.
   Owner tentukan dulu apakah enam podium di teras (PRD seksi 6) atau
   slot di spawn, baru geometri dan jarak antar slot digambar.
7. Basement: screenshot kanal dan BasementDoor dari pintu depan untuk
   bukti visual bahwa pintu hari ini slab polos tanpa lock. Perancangan
   lubang tangga, yang hari ini tertutup fondasi dan baseplate, adalah
   perubahan struktur map dan wajib keputusan Owner terpisah. Jangan
   potong fondasi sebelum screenshot dan Plan Lock baru.
8. Affordance dan tier glow: screenshot koridor spawn sampai foyer untuk
   bukti tidak ada prompt, kursi, meja, atau penanda tier. Penempatan
   furniture, ProximityPrompt, dan material Neon per tier mengikuti
   bukti screenshot itu, bukan tebakan tata letak.

Tidak ada angka dalam audit ini yang lolos sebagai bukti visual.
Semua angka stud, FOV, dan jarak adalah hipotesis koordinat yang
menunggu validasi screenshot dan playtest Owner.
