---
name: sn-visual-hd
description: Metode visual HD anti-blocky Scary Neighbor di Roblox (layered geometry, material, lighting berlapis, fog, hujan, affordance, LOD, batas jujur Roblox). Gunakan saat membangun map, ruangan, props, lighting, atau menilai kualitas visual.
---

# Visual HD Anti-Blocky

Tab target: rumah hujan sinematik HD semi-realistis di Roblox. Bukan blocky lego jadul, bukan panel hitam statis.

## Prinsip

1 Satu fokus per layar. 2 Informasi masuk ke dunia dulu. 3 Warna adalah bahasa. 4 Detail berlapis, clutter terkontrol. 5 Gelap bukan hitam. 6 Animasi menjelaskan state. 7 Original.

## Teknik anti-blocky

- Layered geometry: wainscot, skirting, crown molding, trim pintu, panel wallpaper, kusen, muntin, panel inset, engsel, handle, ambang.
- Furnitur dari badan, kaki, laci, handle, permukaan atas, bayangan kontak.
- Atap miring, ridge, fascia, talang, cerobong, dormer.
- Bevel atau chamfer visual: strip trim tipis, corner post. Hindari sudut 90 tajam dekat kamera.
- Cylinder, Sphere, Wedge, CornerWedge untuk pipa, tiang, pegangan, atap.
- Siding dan trim berhenti di bukaan pintu dan jendela. Strip melintasi bukaan adalah cacat POV.

## Material

- SurfaceAppearance hanya untuk MeshPart hero setelah upload dan moderasi: ColorMap, NormalMap, RoughnessMap, MetalnessMap original.
- MaterialVariant untuk kayu lembap, wallpaper, plester retak, bata basement, beton basah, kain, logam berkarat.
- Tekstur tileable, skala dunia konsisten, tidak meregang. Roughness bervariasi.
- Decal original untuk noda air, retak, label, poster lore.
- Reflectance prosedural membedakan Glass, Metal, Marble, beton, WoodPlanks, SmoothPlastic.
- Pandu implementasi: L Luau prosedural, M MeshPart, U upload dan moderasi. U tidak selesai hanya karena brief ada.

## Lighting dan atmosphere

- Ambient indigo rendah, moonlight lemah, practical light interior dominan.
- Practical per ruangan: teras amber, foyer hangat, dapur putih kehijauan, kamar lampu meja, loteng celah atap, basement hijau pucat.
- Budget fondasi: 13 PointLight map, 20 PointLight simultan, 6 SpotLight senter, total 26.
- CastShadow selektif. Fog luar tipis, Atmosphere density rendah, kabut basement lokal.
- Hujan partikel tipis, tetesan talang, genangan reflektif, petir flash singkat yang dihormati reduced effects.
- Effect stack canonical: satu Atmosphere, satu Bloom, satu ColorCorrection. Vignette bahaya, hiding, fear, spectator grayscale.

## Hierarki glow

Tier 0 decor tanpa Neon gameplay dan prompt. Tier 1 landmark route. Tier 2 interactable lokal. Tier 3 objective (kunci, lock, rescue lever, escape). Tier 4 danger publik (Monster, held, captured, trap, grab windup, transform).

## Batas jujur Roblox

Photorealistic penuh tidak dijanjikan. Avatar tetap bahasa bentuk Roblox. Mesh Blender, tekstur PBR, audio butuh upload, moderasi, asset ID nyata. Jangan mengarang asset ID. Semua angka stud, FOV, clearance adalah hipotesis yang divalidasi playtest.
