<p dir="rtl" align="right">
  <a href="README.md">English</a> | <strong>العربية</strong>
</p>

<p align="center"><img src="assets/brand/product.svg" alt="Tachyon" width="64" height="64"></p>

# Tachyon

```text
█████  ███   ████ █   █ █   █  ███  █   █
  █   █   █ █     █   █ █   █ █   █ ██  █
  █   █████ █     █████  ███  █   █ █ █ █
  █   █   █ █     █   █   █   █   █ █  ██
  █   █   █  ████ █   █   █    ███  █   █
```

<p dir="rtl" align="right"><strong>أداة لعرض حالة النظام بمستوى لوحة القيادة: عملية واحدة، وتمريرة واحدة، ودون استدعاء أي أوامر خارجية.</strong></p>

[![Rust](https://img.shields.io/badge/RUST-2021-ffb86b?style=for-the-badge&logo=rust&logoColor=0b0d10&labelColor=1b1f27)](https://www.rust-lang.org/)
[![CI](https://github.com/Sifr-Dev/Tachyon/actions/workflows/ci.yml/badge.svg)](https://github.com/Sifr-Dev/Tachyon/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=1b1f27)](LICENSE)
[![Platform](https://img.shields.io/badge/LINUX-x86__64-58a6ff?style=for-the-badge&logo=linux&logoColor=0b0d10&labelColor=1b1f27)](#ما-لا-يفعله)

## ما هو Tachyon

يقرأ Tachyon حالة الجهاز مباشرةً من `/proc` و`/sys` وجداول DMI وhwmon، ولا يفتح NVML إلا عندما يكون موجودًا. يركّب إطارًا واحدًا ثم يخرج. لا يستدعي `uname` أو `df` أو `ip` أو `systemctl` أو `nvidia-smi`، ولا توجد ملفات مساعدة أو خوادم خلفية أو ذاكرات وسيطة أو اتصالات شبكية.

الأداة لمن يريد حالة الجهاز على شاشة واحدة داخل الطرفية، دون بيئة تشغيل يثبّتها ودون خدمة يبقيها تعمل.

## الإطار

المخرجات التالية لقطة حقيقية، نُفِّذت في طرفية بعرض 74 عمودًا:

```console
$ tachyon --demo --static --no-logo --plain --layout stack
TACHYON // FLIGHT DECK · SIM                              SOLITUDE · DARK
pilot@tuf-a15
─────────────────────────────────────────────────────────────────────────
▸ SYSTEM ────────────────────────────────────────────────────────────────
◈ OS          NixOS 26.11 (x86_64)
▲ Host        ASUS TUF Gaming A15
◆ Kernel      6.16.0
◷ Uptime      2h 41m
◇ Session     wayland
❯ Shell       fish 4.0.1
▤ Terminal    kitty
▦ Compositor  Umbriel (Wayland)
∿ Load        0.42 0.51 0.47
◆ CORE ──────────────────────────────────────────────────────────────────
▣ CPU        AMD Ryzen 7 (16)
▧ GPU        NVIDIA GeForce RTX 4060 Laptop GPU
◭ GPU util   37%
▥ VRAM       3.2 / 8.0 GiB (40%)
● Memory     4.6 / 15.0 GiB (31%)
⇄ Swap       0.0 / 8.0 GiB (0%)
▩ Disk (/)   214 GiB / 1.0 TiB (21%)
◰ Media      612 GiB / 1.4 TiB (43%)
◱ Code       18 GiB / 256 GiB (7%)
⊙ IP         10.0.0.42
⇉ Link       wlan0 · 866 Mb/s
≡ Processes  412
◆ POWER ─────────────────────────────────────────────────────────────────
▮ Battery         87% [Charging]
♡ Battery health  96%
△ CPU temp        58 °C
▽ GPU temp        52 °C

“Nature has introduced great variety into the landscape, but man has dis…
  -Rachel Carson
```

## التثبيت

من crates.io:

```sh
cargo install tachyon-fetch
```

اسم الحزمة `tachyon-fetch`، والملف التنفيذي المثبّت هو `tachyon`. يحتاج Tachyon إلى Linux وإلى Rust 1.88 أو أحدث.

من المصدر:

```sh
git clone https://github.com/Sifr-Dev/Tachyon.git
cd Tachyon
cargo build --release
install -Dm755 target/release/tachyon ~/.local/bin/tachyon
```

أو اترك Cargo يبنيه مباشرةً من المستودع:

```sh
cargo install --git https://github.com/Sifr-Dev/Tachyon --locked
```

على Nix:

```sh
nix-build
./result/bin/tachyon
```

يبني `default.nix` من نسخة الشجرة باستخدام `Cargo.lock`، ويغلّف الملف التنفيذي بـ fontconfig.

توجد وصفات بناء في `packaging/` لـ AUR وDebian وFedora وGentoo وNix وopenSUSE، لكنها لم تُرسل أو تُقبل من أي توزيعة بعد؛ راجع [packaging/README.md](packaging/README.md) لحالة كل قناة والقيود المعروفة.

## ما لا يفعله

- ليس مراقبًا مستمرًا. كل تشغيل يرسم لقطة واحدة لجهاز واحد.
- لا يقرأ حالة الشبكة أبعد من جدول الوصلات المحلي، ولا يجري أي اتصال شبكي. لا توجد مقاييس بعيدة أو عنقودية أو لخدمات خارجية.
- لا يستدعي أدوات النظام. تأتي استعمالات GPU وVRAM والحرارة من NVML عند وجود المشغّل؛ وبدونه تكون هذه الحقول غائبة لا مقدّرة.
- لا يعمل على macOS أو Windows. طبقة الجمع تعتمد على `/proc` و`/sys` وDMI وhwmon.
- لا يصدر صيغة مستقرة قابلة للقراءة آليًا. سطح الخيارات موثّق أدناه، والإطار نصّ للبشر.
- لا يبقي خادمًا خلفيًا ولا ذاكرة وسيطة. لا يكتب ملفًا إلا عندما يحفظ المُهيّئ إعدادًا أو يتقدّم التدوير.
- لا يرسم صور kitty في طرفية لا تنفّذ بروتوكول kitty الرسومي. الشعارات النصية تستخدم برايل وتعمل دون بروتوكول صور.
- لوحة العدادات ما زالت قيد الصقل؛ طبقة الجمع هي الجزء المستقر.

## الإمكانات الحالية

- **25 وحدة قابلة للتفعيل أو التعطيل بشكل مستقل** تغطي النظام والحوسبة والتخزين والشبكة والعمليات والطاقة. الدليل: `src/main.rs` و`src/config.rs` والاختبار `tests/cli.rs::config_enabled_list_filters_modules`.
- **جمع مباشر من `/proc` و`/sys` وDMI وhwmon، مع NVML اختياري عبر `dlopen`.** غياب كرت رسومات أو بطارية أو مستشعرات يؤدي إلى تقليص العرض لا إلى فشل الإطار. الدليل: مسارات الجمع في `src/main.rs`؛ شغّل `tachyon --demo --static --no-logo` للمسار الاصطناعي.
- **تخطيط HUD بعمودين وتخطيط مكدّس للطرفيات الضيقة**، يُركّبان في الذاكرة ويُكتبان مرة واحدة. الدليل: `tachyon --layout hud` و`--layout stack` والاختبار `tests/cli.rs::non_tty_render_contains_no_escape_codes`.
- **مُهيّئ مدمج (`--tui`)** للوحدات والتخطيط والرموز ولوحات الألوان والحدود والأعمال الفنية، مع معاينة ملء الشاشة عبر المفتاح `P`. الدليل: `src/tui/` والاختبار `tests/cli.rs::help_lists_usage`.
- **ست لوحات ألوان مدمجة إضافةً إلى لوحات TSV خارجية**، بنسختين داكنة وفاتحة ومجموعة تدوير. الدليل: `src/config.rs` و`tachyon --list-themes` والاختبار `tests/cli.rs::list_themes_reads_palette_table`.
- **شعارات توزيعات ASCII وفنون مخصّصة**، إضافةً إلى شعارات نصية تُرسم داخل العملية من خطوط النظام وشعارات صور ببروتوكول kitty. الدليل: `src/ascii.rs` و`src/font.rs` و`tachyon --list-logos` والاختباران `tests/cli.rs::list_logos_covers_the_named_defaults` و`tests/cli.rs::font_listing_succeeds_without_fontconfig`.
- **رموز لكل عنصر** بأوضاع مثبّت أو عشوائي أو معطّل أو تلقائي، مع مخزون رموز. الدليل: `src/config.rs` و`src/tui/`.
- **عرض حتمي ببذرة (seed) وتدوير للأعمال الفنية ولوحات الألوان.** الدليل: `tests/cli.rs::demo_render_is_deterministic_with_seed` و`tests/cli.rs::rotation_advances_across_runs`.
- **استيراد الصور داخل الملف التنفيذي** (JPEG/PNG إلى PNG) دون ImageMagick. الدليل: `tests/cli.rs::convert_photo_resizes_and_writes_png` و`tachyon --convert in.jpg out.png`.
- **لا يُكتب أي إعداد إلا عند حفظه من المُهيّئ.** الدليل: `src/config.rs`؛ مسارات العرض لا تستدعي مسار الحفظ.

## البدء السريع

```sh
tachyon
tachyon --demo --static --no-logo   # synthetic values, no host reads
tachyon --tui                       # configurator
```

يعرض `tachyon --help` سطح الخيارات كاملًا.

## الاستخدام

```text
tachyon [options]

--demo            عرض قيم اصطناعية (دون قراءة من الجهاز)
--tui             فتح مُهيّئ الوحدات والتخطيط والألبوم
--plain           بلا ألوان وبلا صورة
--static          تعطيل حركة الكشف
--no-logo         عدم رسم أي شعار
--layout <name>   hud أو stack
--glyph <char>    رمز الترويسة (قيمة عشوائية أو محرف)
--album <name>    اختيار العمل الفني من ألبوم
--theme <name>    تجاوز لوحة الألوان النشطة
--variant <mode>  dark أو light
--seed <n>        اختيار حتمي للتخطيط والاقتباس
--logo <path>     صورة PNG لبروتوكول kitty الرسومي
--palettes <path> جدول لوحات الألوان (الافتراضي ~/.local/share/tachyon/palettes.tsv)
--quotes <path>   مجموعة الاقتباسات (الافتراضي ~/.config/tachyon/quotes.txt)
--config <path>   إعداد الوحدات والألبوم (الافتراضي ~/.config/tachyon/fetch.conf)
--state <path>    حالة السمة (الافتراضي ~/.local/state/tachyon/theme)
--list-themes     طباعة اللوحات المدمجة والمثبّتة
--fonts           سرد عائلات خطوط النظام (fontconfig)
--convert <src> <dst>  تحويل صورة إلى PNG (يُستخدم لاستيراد الألبوم)
-h, --help        عرض هذه المساعدة
-V, --version     عرض الإصدار
```

تعيد الأداة الرمز `2` عند وسيط غير معروف أو قيمة ناقصة أو بذرة غير صالحة، والرمز `1` عند فشل التحويل، وتطبع رسالة على `stderr`.

## التحقق

نُفّذت الأوامر التالية في 2026-08-27 على Linux x86-64 مع Rust 1.100.0:

```sh
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test --locked
cargo build --release --locked
```

النتيجة: نجاح التنسيق وClippy مع رفض التحذيرات، و**نجاح 76 اختبارًا دون أي فشل** (62 اختبار وحدة في `src/main.rs` و14 اختبار تكامل للواجهة في `tests/cli.rs`). كما نُفّذ العرض الاصطناعي وأنتج إطارًا كاملًا.

## البنية والتنفيذ

```text
src/main.rs      سجل الوحدات، الجمع، التخطيط وتركيب الإطار
src/config.rs    تحليل fetch.conf، القيم الافتراضية، حلّ لوحات الألوان والرموز
src/ascii.rs     فنون التوزيعات المدمجة وتحليل الشعارات الجاهزة
src/font.rs      بحث fontconfig، شعارات نصية بنظام برايل، تصفح الرموز
src/rotate.rs    مؤشرات تدوير الأعمال الفنية ولوحات الألوان
src/tui/         المُهيّئ: الإدخال والعرض والرسم
tests/cli.rs     اختبارات على مستوى العملية للواجهة النصية والعرض الحتمي
logos/           فنون ASCII وتوثيق صيغتها
packaging/       وصفات التوزيعات: AUR وDebian وFedora وGentoo وNix وopenSUSE
```

يمرّ التنفيذ بمراحل متتابعة: تحليل الوسائط، تحميل `fetch.conf`، حلّ السمة والتدوير، جمع البيانات من مصادرها، ثم تركيب الإطار في الذاكرة وكتابته إلى المخرج القياسي. لا تُكتب ملفات الحالة إلا عندما يقتضي التدوير ذلك.

## القياسات

لا يُنشر أي قياس أداء أو حجم ملف تنفيذي. الخاصية الوحيدة المقيسة في CI هي أن الإطار الكامل يُرسم في تمريرة عملية واحدة دون مساعدين خارجيين.

## الإعداد ومرجع الخيارات

المسار الافتراضي هو `~/.config/tachyon/fetch.conf`، ويمكن تجاوزه عبر `--config` أو متغيّرات البيئة:

| المتغيّر | الغرض |
|---|---|
| `TACHYON_CONFIG` | مسار ملف الإعداد |
| `TACHYON_PALETTES` | مسار جدول لوحات الألوان |
| `TACHYON_QUOTES` | مسار مجموعة الاقتباسات |
| `TACHYON_STATE` | مسار حالة السمة |
| `TACHYON_ROTATION` | مسار حالة التدوير |
| `TACHYON_LOGO` | مسار الشعار الافتراضي لبروتوكول kitty |
| `TACHYON_ALBUMS` | جذر مجلدات الألبومات |

### مثال على `fetch.conf`

```ini
enabled = os,host,kernel,uptime,session,cpu,memory,swap,disk_root,gpu_util,gpu_vram
glyph  = ◆
layout = hud
motion = reveal
theme  = Rose Pine
logo_mode = ascii
logo_art  = auto
logo_color = derive

[rotate]
art     = next
palette = next
every   = run
```

كل مفتاح قابل للتحرير داخل `--tui`، ويبقى الملف هو المرجع. تحتفظ التعليقات والمفاتيح غير المعروفة بنفسها بعد الحفظ من المُهيّئ.

### المفاتيح المدعومة

| المفتاح | القيم | الافتراضي |
|---|---|---|
| `enabled` | `all` أو `none` أو قائمة معرّفات مفصولة بفواصل | `all` |
| `layout` | `hud` أو `stack` | من السمة |
| `motion` | `reveal` أو `off` | من السمة |
| `theme` | اسم لوحة ألوان مدمجة أو خارجية | `Solitude` |
| `variant` | `dark` أو `light` | `dark` |
| `units` | `binary` أو `si` | `binary` |
| `temp` | `c` أو `f` | `c` |
| `rule` | محرف واحد | `─` |
| `glyph` | محرف أو `random`/`mixed` | عشوائي من مخزون الرموز |
| `logo_mode` | `ascii` أو `text` أو `image` | `ascii` |
| `logo_art` | معرّف فن أو `auto` | `auto` |
| `logo_color` | `derive` أو `theme` أو `native` | `derive` |
| `logo_side` | `left` أو `right` | `left` |
| `logo_tint` | `duo` أو `accent` أو `accent2` أو `fg` | `duo` |
| `logo_size` | حجم الخط بالبكسل | `96` |
| `logo_width` | نسبة عرض الشعار من الطرفية | `34` |
| `logo_min` / `logo_max` | حدّا العرض بالأعمدة | `26` / `46` |
| `logo_gap` | الفراغ بين الشعار والبيانات | `3` |
| `memory_warn`, `swap_warn`, `disk_warn`, `battery_low`, `gpu_warn` | نسبة تحذير | حسب العنصر |
| `temp_warn`, `temp_crit` | درجة الحرارة | حسب العنصر |
| `color.bg`, `color.fg`, `color.dim`, `color.accent`, `color.accent2`, `color.ok`, `color.warn`, `color.err` | `#RRGGBB` | من لوحة الألوان |

توجد أيضًا مفاتيح `quote` و`note_mode` و`note_text` و`emoticon` و`album` و`image`، والقسم `[glyphs]` بمفاتيح `header` و`system` و`core` و`power` و`row` و`pool` ومعرّفات الوحدات، والقسم `[rotate]` بمفاتيح `art` و`palette` و`every` و`themes`.

### معرّفات الوحدات

`os`, `host`, `kernel`, `uptime`, `session`, `shell`, `terminal`, `compositor`, `load`, `cpu`, `gpu`, `gpu_util`, `gpu_vram`, `memory`, `swap`, `disk_root`, `disk_media`, `disk_code`, `ip`, `link`, `processes`, `battery`, `battery_health`, `cpu_temp`, `gpu_temp`.

### لوحات الألوان الخارجية

جدول TSV من اثني عشر عمودًا:

```text
name	variant	bg	fg	dim	accent	accent2	ok	warn	error	layout	motion
```

لذلك يمكن لوحدة سمة خارجية أن توسّع المجموعة المدمجة أو تتجاوزها. تُقرأ اللوحة عبر `--palettes` أو `TACHYON_PALETTES` أو المسار الافتراضي `~/.local/share/tachyon/palettes.tsv`.

### الشعارات الجاهزة

اكتب `$XDG_DATA_HOME/tachyon/logos/<id>.txt` (الافتراضي `~/.local/share/tachyon/logos/<id>.txt`)، ثم اضبط `logo_art = <id>` أو اختره من المُهيّئ. يدعم `--logos <dir>` مجلدًا آخر، ويطبع `--list-logos` كل المعرّفات المتاحة. الصيغة موثّقة في [logos/README.md](logos/README.md).

## استكشاف الأخطاء

- **حقول GPU غائبة**: NVML غير متاح أو `libnvidia-ml` غير محمّل. يبقى الإطار صالحًا، لكن استعمال المعالج والذاكرة وحرارة كرت الرسومات لا تُقدَّر ولا تُختلق.
- **لا يظهر شعار الصورة**: يتطلب `logo_mode = image` وطرفية تنفّذ بروتوكول kitty و`stdout` متصلًا بطرفية. أما الشعارات النصية فتعمل دون بروتوكول صور، وتُتخطى في تخطيط `stack`.
- **الشعار لا يظهر في طرفية ضيقة**: يُختار الفن المضغوط تلقائيًا عند توفّره؛ وإلا استخدم `--no-logo` أو وسّع الطرفية.
- **مخرجات بلا ألوان أو رموز هروب**: هذا سلوك مقصود عند إعادة التوجيه أو الأنابيب؛ استخدم `--plain` صراحةً عند الحاجة.
- **إعداد لا يُطبَّق**: تحقق من المسار الفعلي عبر `--config` أو `TACHYON_CONFIG`، ومن أن القيم ضمن المجموعة المسموحة؛ المفاتيح غير المعروفة تُتجاهل بصمت.
- **خطوط مفقودة في الشعارات النصية**: مجموعات TTC تُتخطى في مُحوِّل النص، بينما يظل متصفح الرموز يقرأ خرائط محارفها.
- **رمز خروج 2**: وسيط غير معروف أو قيمة ناقصة أو بذرة غير صالحة. راجع `tachyon --help`.
- **لا توجد مقاييس شبكة بعيدة**: الأداة لا تتصل بالشبكة بالتصميم، فلا توجد بيانات عن العناقيد أو الخدمات الخارجية.

## خارطة الطريق (غير مُنفَّذة)

- خلفيات إضافية لمنصات أخرى.
- أخذ عينات تاريخية أو عرض اتجاهات.
- صيغة مخرجات مستقرة قابلة للقراءة آليًا.
- التقاط انحدارات بصرية آليًا عبر محاكيات طرفية متعددة.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/tachyon/">Tachyon</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## الترخيص

MIT؛ راجع [LICENSE](LICENSE). فنون ASCII المضمّنة تحمل إشعارها الخاص في `logos/LICENSE-fastfetch`.

## روابط

- [English README](README.md)
- [المرجع العربي التفصيلي](docs/ar/README.md)
- [صيغة الشعارات](logos/README.md)
- [حزم التوزيعات](packaging/README.md)
- [الترخيص](LICENSE)

---

<p dir="rtl" align="right">
  <a href="README.md">English</a> | <strong>العربية</strong>
</p>
