# Audit Skills Hermes ke Opencode

Tanggal: 2026-12-13.
Sumber: `HERMES-SKILLS-REGISTRY.md` (252 skill, 3 lokasi: agents 119, hermes 147, bot profile 71) plus pengecekan langsung folder skill di disk.
Lingkup proyek: Scary Neighbor, game Roblox social deduction horror. Bukan proyek video, bukan coursework.

## Fakta yang diverifikasi di disk

- `.agents\skills` berisi 119 skill dan otomatis terbaca opencode. Tidak perlu instal ulang.
- Folder hermes berisi 147 skill dan TIDAK terbaca opencode secara default.
- Overlap nama hermes dengan agents hanya 12. Sisa 135 hanya ada di hermes.
- Enam skill lapisan L0-L5 (`superpowers`, `pinrule`, `agent-reach`, `ruflo`, `llmtrim`, `ponytail`) tidak punya SKILL.md di disk. Tidak bisa diinstal, hanya metodenya yang diadopsi.

## Keputusan kurasi

1. Tidak mendaftarkan seluruh folder hermes ke `skills.paths`. 135 deskripsi asing per sesi adalah noise dan banyak yang bertabrakan dengan `.agents`.
2. Skill yang relevan ke proyek ini diadopsi sebagai isi skill `sn-*` milik proyek, bukan disalin folder mentahnya.
3. Skill yang sudah tersedia di `.agents` dipakai langsung lewat routing di `AGENTS.md`.
4. Kandidat redundan bawaan registry (`design-taste-frontend-v1`, `bang-motion`, `image-to-3d`, `canva-presentation-editing`) tidak diadopsi.

## Legenda verdict

- TERSEDIA: sudah ada di sesi opencode via `.agents`, dipakai lewat routing.
- ADOPT: diadopsi ke skill proyek (lihat tujuan).
- MERGE: digabung ke skill proyek yang sudah ada.
- NANTI: relevan untuk fase nanti (audio, aset 3D, promo), belum diadopsi.
- SKIP: tidak relevan untuk proyek game Roblox ini.
- DUP: redundan, tidak dipakai.
- TIDAK ADA: disebut registry tetapi tidak ada di disk.

## Adopsi yang sudah dieksekusi

| Skill sumber | Verdict | Tujuan |
| --- | --- | --- |
| roblox-studio-dev | ADOPT | `.opencode/skills/sn-roblox-studio/SKILL.md` |
| test-driven-development + tdd | MERGE | `sn-luau-roblox` bagian TDD cycle |
| systematic-debugging + diagnosing-bugs | MERGE | `sn-audit-qa` bagian loop diagnosis |
| requesting-code-review + code-review | MERGE | `sn-audit-qa` bagian gate pre-commit |
| humanizer | MERGE | `sn-ui-ux` bagian copy |
| creative-ideation | MERGE | `sn-game-design` bagian metode ideation |
| L0-L5 (superpowers, pinrule, agent-reach, ruflo, llmtrim, ponytail) | MERGE | `sn-loop-protocol` bagian precedence metode |

## 3D dan Blender (11)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| blender-product-polish | hermes | NANTI | Fase aset MeshPart hero |
| blender-threejs-export | hermes | SKIP | Web viewer, bukan Roblox |
| blender-toolkit | hermes | NANTI | Fase modeling original MeshPart |
| image-to-3d | hermes | DUP | Subset multi-image-to-3d |
| multi-image-to-3d | hermes | NANTI | Fase aset 3D dari foto |
| polyhaven-hdri-showcase | hermes | NANTI | Fase material dan lighting aset |
| polyhaven-material-swap | hermes | NANTI | Fase material |
| polyhaven-scene-builder | hermes | NANTI | Fase scene produk |
| polyhaven-studio-setup | hermes | NANTI | Fase studio render |
| polyhaven-texture-apply | hermes | NANTI | Fase tekstur PBR |
| video-production-pipeline | hermes | SKIP | Video, bukan game |

## AI Agents dan Orchestration (6)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| agent-attestation | hermes | SKIP | Reputasi agent, tidak dipakai |
| antigravity-cli | hermes | SKIP | CLI IDE lain, bukan alur proyek ini |
| claude-handoff | agents | TERSEDIA | Handoff ke agent lain, dipakai kondisional |
| handoff | agents | TERSEDIA | Kompres konteks ke dokumen |
| hermes-agent-skill-authoring | hermes | SKIP | Ditutup `writing-for-agents` (agents) dan skill `customize-opencode` |
| openhands | hermes | SKIP | CLI agent lain |

## DevOps, Research dan Utilities (22)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| 9router | agents+hermes | TERSEDIA | Gateway model dipakai |
| 9router-web-search | agents | TERSEDIA | Pencarian web |
| arxiv | hermes | SKIP | Riset paper, bukan kebutuhan game |
| blocked-page-recovery | hermes | SKIP | Ditutup `webfetch` biasa |
| box | hermes | SKIP | Cloud file pihak lain |
| competitor-news-monitor | hermes | SKIP | Monitoring berita, bukan proyek ini |
| dogfood | hermes | SKIP | QA web app, kita QA game |
| email-inbox-triage | hermes | SKIP | Email |
| extract-designer-leads | hermes | SKIP | Scraping leads |
| gemini-interactions-api | agents | TERSEDIA | API Gemini, dipakai kondisional |
| google-workspace | hermes | SKIP | Gmail/Docs/Drive |
| grounded-citations | hermes | SKIP | Ditutup aturan sitasi `sn-research` |
| hermes-agent | hermes | SKIP | Konfigurasi Hermes, bukan opencode |
| himalaya | hermes | SKIP | Email CLI |
| licensed-software-setup | hermes | SKIP | Setup lisensi |
| llm-wiki | hermes | SKIP | Knowledge base terpisah, kita pakai `loop/` |
| maps | hermes | SKIP | Geocoding |
| product-price-monitor | hermes | SKIP | Harga produk |
| research | agents | TERSEDIA | Metode riset, dipakai `sn-research` |
| scrapling | hermes | SKIP | Scraping stealth |
| skill-builder-pro | hermes | SKIP | Ditutup `writing-for-agents` dan `customize-opencode` |
| xurl | hermes | SKIP | X/Twitter |

## Docs, Coursework dan Productivity (11)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| anume-report-builder | hermes | SKIP | Coursework pribadi |
| asd-laporan-generator | hermes | SKIP | Coursework |
| document-to-action-items | hermes | SKIP | Ekstraksi dokumen kerja |
| docx | hermes | SKIP | Word |
| excel-author | hermes | SKIP | Excel |
| meeting-action-items | hermes | SKIP | Meeting |
| microsoft-office | hermes | SKIP | Office |
| obsidian | hermes | SKIP | Catatan pribadi |
| personal-finance | hermes | SKIP | Keuangan |
| powerpoint | hermes | SKIP | Slide |
| weekly-review-planning | hermes | SKIP | Planning pribadi |

## Software Eng dan Code Review (55)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| ClawGit Pro | hermes | SKIP | GitHub lewat gh CLI langsung sudah tersedia di shell |
| agent-git-oracle | hermes | SKIP | Analisis repo bercampur klaim berbayar |
| agentic-codex-dev | hermes | SKIP | Review untuk Codex/ClawHub |
| apple-reminders | hermes | SKIP | macOS |
| ask-matt | agents | TERSEDIA | Router skill |
| audiocraft-audio-generation | hermes | NANTI | Fase audio |
| backup-2-github | hermes | SKIP | Git langsung dipakai |
| browse-projects | hermes | SKIP | Scraping proyek |
| caveman | hermes | TERSEDIA | Gaya ringkas aktif di sesi ini |
| code-review | agents | TERSEDIA | Diadopsi metodenya ke `sn-audit-qa` |
| codebase-design | agents | TERSEDIA | Kosakata deep module |
| codebase-inspection | hermes | SKIP | Hitung LOC, nilainya kecil |
| codex | hermes | SKIP | CLI agent lain |
| computer-use | hermes | SKIP | Desktop automation |
| create-custom-theme | hermes | SKIP | Scraping tema |
| diagnosing-bugs | agents | TERSEDIA | Diadopsi metodenya ke `sn-audit-qa` |
| docker-desktop-windows | hermes | SKIP | Docker tidak dipakai |
| domain-modeling | agents | TERSEDIA | Dipakai untuk CONTEXT.md dan ADR |
| full-output-enforcement | agents | TERSEDIA | Output lengkap saat perlu |
| get-pr-review | hermes | SKIP | Review PR eksternal |
| git-guardrails-claude-code | agents | TERSEDIA | Hook git untuk Claude Code, kondisional |
| github | hermes | SKIP | gh CLI langsung |
| grill-me | agents+hermes | TERSEDIA | Grilling keputusan |
| grill-with-docs | agents | TERSEDIA | Grilling plus ADR |
| implement | agents | TERSEDIA | Dipakai saat eksekusi tiket |
| implement-spec | agents | TERSEDIA | Eksekusi spec |
| improve-codebase-architecture | agents | TERSEDIA | Audit arsitektur |
| inspecting-hermes-desktop-dom | hermes | SKIP | DOM aplikasi Hermes |
| loop-me | agents | TERSEDIA | Spec workflow loop |
| node-inspect-debugger | hermes | SKIP | Debug Node, bukan Luau |
| opencode | hermes | SKIP | Delegasi ke opencode, kita sedang di opencode |
| portfolio-site-maintenance | hermes | SKIP | Proyek lain |
| prd-studio | hermes | SKIP | Web app lain |
| python-debugpy | hermes | SKIP | Debug Python |
| requesting-code-review | hermes | SKIP | Versi hermes, metodenya sudah diadopsi dari `.agents` |
| resolving-merge-conflicts | agents | TERSEDIA | Kondisional |
| scaffold-exercises | agents | SKIP | Kursus, bukan game |
| sdlc-review | hermes | SKIP | Kanban handoff |
| setup-matt-pocock-skills | agents | TERSEDIA | Sekali pakai bila perlu tracker |
| setup-pre-commit | agents | TERSEDIA | Kondisional |
| setup-ts-deep-modules | agents | SKIP | TypeScript, bukan Luau |
| setup-wizard-generator | hermes | SKIP | Wizard setup manusia |
| simplify-code | hermes | SKIP | Ditutup `sn-qa` dan `antislop-code` |
| songsee | hermes | NANTI | Fase audio |
| spike | hermes | SKIP | Ditutup stage kritik dan test simulasi loop |
| systematic-debugging | hermes | SKIP | Versi hermes, metode sudah diadopsi |
| tdd | agents | TERSEDIA | Diadopsi ke `sn-luau-roblox` |
| test-driven-development | hermes | SKIP | Versi hermes, metode sudah diadopsi |
| to-spec | agents | TERSEDIA | Spec dari percakapan |
| to-tickets | agents | TERSEDIA | Pecah ke tiket |
| trending-repos-search | hermes | SKIP | Tren repo |
| triage | agents | TERSEDIA | Triage issue |
| wayfinder | agents | TERSEDIA | Peta kerja besar |
| wizard | agents | TERSEDIA | Wizard manual steps |
| writing-fragments | agents | TERSEDIA | Menulis fragmen |

## UI, Design dan Anti-Slop (81)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| "ChannelBridge Cross-Platform Message Routing" | hermes | SKIP | Library routing pesan |
| AI Researcher | hermes | SKIP | Ditutup `research` |
| App Factory (Glassmorphism & 3D) | agents | TERSEDIA | Arsitektur multi-agent referensi |
| agent-content-pipeline | hermes | SKIP | Pipeline konten sosmed |
| airtable | hermes | SKIP | Airtable |
| antislop | agents | TERSEDIA | Inti kritik anti-slop, dipakai routing |
| antislop-code | agents | TERSEDIA | Higiene komentar kode |
| antislop-copywriting | agents | TERSEDIA | Copy anti AI |
| antislop-human | agents | TERSEDIA | A11y dan kontras |
| antislop-layoutmobile | agents | TERSEDIA | Layout mobile |
| antislop-ui | agents | TERSEDIA | UI visual |
| apple-notes | hermes | SKIP | macOS |
| archify | agents | TERSEDIA | Diagram arsitektur |
| architecture-diagram | hermes | SKIP | Ditutup `archify` |
| ask-sonner | agents | TERSEDIA | Toast React, tidak relevan Roblox |
| baoyu-infographic | hermes | SKIP | Infografis |
| brandkit | agents | TERSEDIA | Brand system, dipakai untuk identitas Scary Neighbor |
| break-ui | agents | TERSEDIA | Stress test UI worst case |
| canva-presentation-editing | hermes | DUP | Redundan dengan connect-to-canva |
| claude-code | hermes | SKIP | CLI agent lain |
| claude-design | hermes | SKIP | HTML one-off, bukan Roblox |
| client-comms-drafter | hermes | SKIP | Email klien |
| connect-to-canva | hermes | SKIP | Canva |
| creative-ideation | hermes | SKIP | Versi hermes, metodenya diadopsi ke `sn-game-design` |
| database-coursework | hermes | SKIP | Coursework |
| design-md | hermes | SKIP | Ditutup `design-md-architect` |
| design-md-architect | agents | TERSEDIA | DESIGN.md untuk agent |
| design-taste-frontend | agents | TERSEDIA | Taste anti-slop, referensi untuk `sn-ui-ux` |
| design-taste-frontend-v1 | agents | DUP | Hanya kompatibilitas lama |
| desktop-organization | hermes | SKIP | Desktop Windows |
| discover-events | hermes | SKIP | Scraping event |
| dream-loop | hermes | SKIP | 3D scene via concept art, bukan Roblox |
| emil-design-eng | agents | TERSEDIA | Filosofi design engineering |
| find-skills | agents | TERSEDIA | Cari skill |
| findmy | hermes | SKIP | macOS |
| gpt-taste | agents | TERSEDIA | Taste GSAP web |
| grilling | agents | TERSEDIA | Stress test rencana |
| high-end-visual-design | agents | TERSEDIA | Referensi visual high-end |
| humanizer | hermes | SKIP | Versi hermes, aturannya diadopsi ke `sn-ui-ux` |
| hypit | hermes | SKIP | Video platform |
| image-to-code | agents | TERSEDIA | Referensi image-first |
| imagegen-frontend-mobile | agents | TERSEDIA | Konsep UI mobile |
| imagegen-frontend-web | agents | TERSEDIA | Konsep UI web |
| imessage | hermes | SKIP | macOS |
| industrial-brutalist-ui | agents | TERSEDIA | Gaya UI referensi |
| interactive-algorithm-visualization | hermes | SKIP | Coursework |
| java-coursework | hermes | SKIP | Coursework |
| learn-taste | agents | TERSEDIA | Ubah koreksi desain menjadi aturan |
| minimalist-ui | agents | TERSEDIA | Gaya UI referensi |
| mysql-cli | hermes | SKIP | MySQL |
| naskah-lyrics | agents | TERSEDIA | Naskah video lirik |
| notion | hermes | SKIP | Notion |
| openfilm | hermes | SKIP | Video render |
| pdf | agents+hermes | TERSEDIA | Baca/tulis PDF |
| pick-ui-library | agents | TERSEDIA | Pilih library UI |
| popular-web-designs | hermes | SKIP | Referensi web |
| prototype | agents | TERSEDIA | Prototipe UI cepat |
| redesign-existing-projects | agents | TERSEDIA | Upgrade desain proyek ada |
| requirement-comprehension-engine | hermes | SKIP | Ditutup `to-spec` |
| retro | agents | TERSEDIA | Retro sesi |
| roblox-studio-dev | hermes | ADOPT | Sudah diadopsi ke `sn-roblox-studio` |
| scrollcraft | hermes | SKIP | Landing page scroll |
| search-music | hermes | SKIP | Musik |
| stitch-design-taste | agents | TERSEDIA | DESIGN.md premium |
| study-companion | hermes | SKIP | Belajar CS |
| teach | agents | TERSEDIA | Mengajar konsep |
| teams-meeting-pipeline | hermes | SKIP | Teams |
| text-to-image-free | hermes | NANTI | Concept art |
| voicestudio | hermes | NANTI | Voice/TTS untuk promo |
| wait-what | agents | TERSEDIA | Minta ulang pitch |
| write-swift | agents | SKIP | Swift |
| writing-beats | agents | TERSEDIA | Menulis beats |
| writing-for-agents | agents | TERSEDIA | Menulis dokumen untuk agent |
| writing-shape | agents | TERSEDIA | Menulis artikel |
| xiaohongshu | hermes | SKIP | Sosmed China |
| xlsx | hermes | SKIP | Excel |

## Uncategorized (4)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| canvas | hermes | SKIP | LMS |
| debate-coach | hermes | SKIP | Debat umum |
| decision-helper | hermes | SKIP | Framework keputusan, ditutup `grilling` |
| to-questionnaire | agents | TERSEDIA | Kuesioner keputusan |

## Video dan Motion (62)

| Skill | Sumber | Verdict | Alasan |
| --- | --- | --- | --- |
| ai-presenter-video | hermes | NANTI | Promo trailer |
| animasi-12-gaya | agents | TERSEDIA | Shortform |
| animate | agents | TERSEDIA | Referensi motion UI |
| animate-expo | agents | SKIP | React Native |
| animation-performance | agents | TERSEDIA | Prinsip performa animasi |
| animation-vocabulary | agents | TERSEDIA | Kamus efek |
| apple-design | agents | TERSEDIA | Prinsip motion Apple untuk UI |
| ascii-video | hermes | SKIP | Efek video |
| ask-emil | agents | TERSEDIA | Router skill motion |
| bang-motion | agents | DUP | Subset motionmaxxing |
| choreograph | agents | TERSEDIA | Koordinasi banyak elemen animasi, relevan untuk HUD |
| comfyui | hermes | NANTI | Generasi gambar |
| crane-shot | hermes | NANTI | Kamera produk Blender |
| dolly-rotate | hermes | NANTI | Kamera Blender |
| dynamic-full-loop | hermes | NANTI | Kamera Blender |
| earshot | agents | TERSEDIA | Kritik audio, fase audio |
| embedded-captions | agents | TERSEDIA | Caption video |
| faceless-explainer | agents | TERSEDIA | Video explainer |
| figma | agents+hermes | TERSEDIA | Figma ke produksi |
| find-animation-opportunities | agents | TERSEDIA | Cari tempat yang layak dianimasikan |
| fix-layout-shift | agents | TERSEDIA | Prinsip layout shift untuk UI |
| general-video | agents | TERSEDIA | Video umum |
| gestures | agents | TERSEDIA | Gestur UI |
| hyperframes | agents+hermes | TERSEDIA | Video HTML |
| hyperframes-animation | agents | TERSEDIA | Animasi HyperFrames |
| hyperframes-audio | agents | TERSEDIA | Mix audio |
| hyperframes-cli | agents+hermes | TERSEDIA | CLI |
| hyperframes-core | agents | TERSEDIA | Kontrak komposisi |
| hyperframes-creative | agents | TERSEDIA | Arah kreatif |
| hyperframes-keyframes | agents | TERSEDIA | Keyframe |
| hyperframes-registry | agents+hermes | TERSEDIA | Blok siap pakai |
| hyperframes-studio | agents | TERSEDIA | Studio workflow |
| improve-animations | agents | TERSEDIA | Audit animasi |
| interrupt-ui | agents | TERSEDIA | Interruptibilitas animasi |
| kinetic-mograph-master | agents+hermes | TERSEDIA | Motion graphic |
| manim-video | hermes | SKIP | Video matematika |
| media-use | agents+hermes | TERSEDIA | Media untuk video |
| memento-flashcards | hermes | SKIP | Flashcards |
| mobile-native | agents | TERSEDIA | Prinsip mobile native untuk UI |
| motion-graphics | agents | TERSEDIA | Motion graphic |
| motionmaxxing | hermes | NANTI | Promo trailer |
| music-to-video | agents | TERSEDIA | Video musik |
| openverse | agents | TERSEDIA | Audio CC, fase audio |
| p5js | hermes | SKIP | Sketch kreatif |
| perfect-loop | hermes | NANTI | Kamera Blender |
| pr-to-video | agents | TERSEDIA | Video dari PR |
| product-launch-video | agents | NANTI | Promo launch |
| real-sound | agents | TERSEDIA | Soundtrack real, fase audio |
| reels-cepat | agents | TERSEDIA | Paket konten shortform |
| remotion-to-hyperframes | agents+hermes | TERSEDIA | Port video |
| remove-animations | agents | TERSEDIA | Buang animasi tak perlu |
| reverse-any-video | agents+hermes | TERSEDIA | Rekonstruksi video referensi |
| review-animations | agents | TERSEDIA | Review motion |
| shortform-edit | agents | TERSEDIA | Edit shortform |
| slideshow | agents+hermes | TERSEDIA | Deck HyperFrames |
| slow-zoom | hermes | NANTI | Kamera Blender |
| songwriting-and-ai-music | hermes | SKIP | Lagu |
| style-sampling | agents+hermes | TERSEDIA | Episode gaya baru |
| talking-head-recut | agents | TERSEDIA | Overlay grafis |
| turntable | hermes | NANTI | Kamera Blender |
| youtube-content | hermes | NANTI | Bedah referensi YouTube, relevan saat riset video |
| zzfx | agents | TERSEDIA | SFX mikro, fase audio |

## Ringkasan

- Total registry: 252.
- TERSEDIA di sesi ini: mayoritas dari 119 skill `.agents`, sisanya dipakai kondisional lewat routing.
- ADOPT atau MERGE ke proyek: 7 grup (lihat tabel adopsi di atas).
- NANTI (fase audio, aset 3D, promo): 23 skill.
- SKIP untuk proyek ini: sisanya, karena domain lain (Apple, email, coursework, video, web design, agent CLI).
- DUP: 4 (`design-taste-frontend-v1`, `bang-motion`, `image-to-3d`, `canva-presentation-editing`).
- TIDAK ADA di disk: 6 skill lapisan L0-L5, hanya metodenya diadopsi.
