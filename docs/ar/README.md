<p dir="rtl" align="right">
  <a href="../../README.md">English README</a> | <a href="../../README.ar.md">العربية README</a> | <strong>مرجع عربي</strong>
</p>

# مرجع Tachyon التقني

هذا المستند مرجع عربي تفصيلي لطبقة الجمع وملف الإعداد في Tachyon. يكمّل [README.ar.md](../../README.ar.md) ولا يقدّم أي قدرة غير موجودة في الشيفرة. المصدر النهائي للسلوك هو `src/main.rs` و`src/config.rs`.

## مصادر الجمع لكل وحدة

| المعرّف | المصدر في النظام | ملاحظات |
|---|---|---|
| `os` | `/etc/os-release` | يقرأ `PRETTY_NAME` أو `NAME`؛ ويسقط إلى `Linux` |
| `host` | `/sys/class/dmi/id/product_name` | يسقط إلى اسم المضيف |
| `kernel` | `/proc/sys/kernel/osrelease` | — |
| `uptime` | `/proc/uptime` | يُنسَّق إلى أيام/ساعات/دقائق |
| `session` | `XDG_SESSION_TYPE` | يسقط إلى `tty` |
| `shell` | `SHELL` | يُعرض اسم الملف فقط |
| `terminal` | `KITTY_WINDOW_ID` ثم `TERM_PROGRAM` ثم `TERM` | يسقط إلى `tty` |
| `compositor` | `XDG_CURRENT_DESKTOP` ثم `WAYLAND_DISPLAY` | يسقط إلى `tty` |
| `load` | `/proc/loadavg` | متوسطات 1 و5 و15 دقيقة |
| `cpu` | `/proc/cpuinfo` | اسم المعالج وعدد الأنوية |
| `gpu` | `/proc/driver/nvidia/gpus/*/information` | اسم كرت NVIDIA إن وُجد |
| `gpu_util`, `gpu_vram`, `gpu_temp` | NVML عبر `dlopen` | غياب المكتبة يعني غياب القيمة |
| `memory`, `swap` | `/proc/meminfo` | وحدات ثنائية أو عشرية حسب `units` |
| `disk_root`, `disk_media`, `disk_code` | `statvfs` على `/` و`/media` و`/code` | يُتخطى المسار غير الموجود |
| `ip` | `/proc/net/fib_trie` | — |
| `link` | `/sys/class/net/*/operstate` و`speed` | يتجاهل `lo` والواجهات غير النشطة |
| `processes` | عدّ المجلدات الرقمية في `/proc` | — |
| `battery` | `/sys/class/power_supply/BAT*` | السعة والحالة |
| `battery_health` | `energy_full`/`charge_full` مقابل التصميم | — |
| `cpu_temp` | hwmon: `k10temp`, `zenpower`, `coretemp` | — |
| `gpu_temp` | NVML ثم hwmon `nvidia` | — |

كل قيمة مفقودة تُعرض كغياب أو تُسقط، ولا تُستبدل بقيمة مقدّرة.

## أولوية الإعداد

1. وسائط سطر الأوامر (`--layout`, `--theme`, `--glyph`, `--album`, `--variant`, `--logo`, `--seed`).
2. ملف `fetch.conf` المحدّد عبر `--config` أو `TACHYON_CONFIG` أو المسار الافتراضي.
3. حالة السمة المحفوظة في `--state` أو `TACHYON_STATE`.
4. القيم الافتراضية المدمجة.

## مرجع المفاتيح الكامل

### مفاتيح عامة

| المفتاح | النوع | القيم المقبولة |
|---|---|---|
| `enabled` | قائمة | `all`، `none`، أو معرّفات مفصولة بفواصل |
| `quote` | نص | اقتباس محدد، أو فارغ/`random` للعشوائي |
| `note_mode` | اختيار | `quote`, `text`, `emoticon`, `off` |
| `note_text` | نص | نص السطر السفلي |
| `emoticon` | نص | رمز تعبيري عند `note_mode = emoticon` |
| `glyph` | محرف | رمز الترويسة، أو `random`/`mixed`، أو تركه فارغًا لعشوائي من المخزون |
| `album` | نص | اسم مجلد داخل جذر الألبومات |
| `image` | مسار | صورة محددة |
| `layout` | اختيار | `hud`, `stack` |
| `motion` | اختيار | `reveal`, `off` |
| `theme` | نص | اسم لوحة ألوان |
| `variant` | اختيار | `dark`, `light` |
| `rule` | محرف | محرف الفاصل |
| `units` | اختيار | `binary`, `si` |
| `temp` | اختيار | `c`, `f` |
| `memory_warn` | عدد صحيح | نسبة التحذير للذاكرة |
| `swap_warn` | عدد صحيح | نسبة التحذير للمبادلة |
| `disk_warn` | عدد صحيح | نسبة التحذير للقرص |
| `battery_low` | عدد صحيح | حد البطارية المنخفضة |
| `temp_warn` | عدد صحيح | حد التحذير الحراري |
| `temp_crit` | عدد صحيح | الحد الحرج الحراري |
| `gpu_warn` | عدد صحيح | نسبة التحذير لكرت الرسومات |

### مفاتيح الشعار

| المفتاح | القيم | الافتراضي |
|---|---|---|
| `logo_mode` | `ascii`, `text`, `image` | `ascii` |
| `logo_text` | نص | اسم المضيف بأحرف كبيرة |
| `logo_font` | اسم عائلة خط | `monospace` |
| `logo_size` | بكسل | `96` |
| `logo_tint` | `duo`, `accent`, `accent2`, `fg` | `duo` |
| `logo_width` | نسبة مئوية | `34` |
| `logo_min`, `logo_max` | أعمدة | `26`, `46` |
| `logo_gap` | أعمدة | `3` |
| `logo_art` | معرّف فن أو `auto` | `auto` |
| `logo_color` | `derive`, `theme`, `native` | `derive` |
| `logo_side` | `left`, `right` | `left` |

### مفاتيح الألوان

`color.bg`, `color.fg`, `color.dim`, `color.accent`, `color.accent2`, `color.ok`, `color.warn`, `color.err`، وكلها تقبل `#RRGGBB` فقط. تتجاوز القيم المحلولة من لوحة الألوان.

### قسم `[glyphs]`

| المفتاح | الغرض |
|---|---|
| `header` | رمز الترويسة (مرادف لـ `glyph`) |
| `system` | رموز عناصر النظام |
| `core` | رموز عناصر الحوسبة |
| `power` | رموز عناصر الطاقة |
| `row` | وضع صف الرموز: `auto` أو `off` أو `random`/`mixed` أو محرف واحد |
| `pool` | مخزون الرموز، والافتراضي `▸▚◆▰⬢⬡■●` |
| معرّفات الوحدات | رمز مخصص لكل وحدة، مثل `cpu = ▣` |

### قسم `[rotate]`

| المفتاح | القيم | الافتراضي |
|---|---|---|
| `art` | `off`, `next`, `shuffle` | `shuffle` |
| `palette` | `off`, `next`, `shuffle` | `off` |
| `every` | `run`, `hour`, `day` | `run` |
| `themes` | قائمة أسماء مفصولة بفواصل | كل الأسماء الصالحة |

تُحفظ حالة التدوير في `TACHYON_ROTATION` أو `~/.local/state/tachyon/rotation`.

## صيغة جدول لوحات الألوان

```text
name	variant	bg	fg	dim	accent	accent2	ok	warn	error	layout	motion
```

- الاسم قد يتكرّر بنسختين، واحدة `dark` وأخرى `light`.
- الألوان بصيغة `#RRGGBB`.
- `layout` إما `hud` أو `stack`، و`motion` إما `reveal` أو `off`.
- تُقرأ اللوحات المدمجة أولًا ثم الجدول الخارجي، ما يسمح بالتجاوز.

## صيغة الشعارات النصية

```text
# colors: 5277C3,7EBAE4,FFFFFF
   $1/\
  $1/  $2/\
  $1/____\
```

السطر الأول اختياري ويعلن خانات الألوان. `$1` إلى `$9` تبدّل الخانة لما يليها. تُطبع الأسطر حرفيًا وتُقصّ الأسطر الفارغة الأخيرة. يختار `logo_side` الجهة، و`logo_color` مصدر الألوان.

## حالات الخروج

| الرمز | المعنى |
|---|---|
| `0` | نجاح، بما في ذلك `--help` و`--version` والقوائم |
| `1` | فشل تحويل الصورة |
| `2` | وسيط غير معروف، قيمة ناقصة، بذرة غير صالحة، أو تخطيط غير معروف |

## اختبارات ذات صلة

| الاختبار | ما يثبته |
|---|---|
| `tests/cli.rs::config_enabled_list_filters_modules` | قائمة `enabled` تُرشّح الوحدات فعلًا |
| `tests/cli.rs::config_env_override_is_honoured` | `TACHYON_CONFIG` يتجاوز المسار الافتراضي |
| `tests/cli.rs::demo_render_is_deterministic_with_seed` | البذرة تعطي مخرجات متطابقة |
| `tests/cli.rs::non_tty_render_contains_no_escape_codes` | لا رموز هروب عند الأنابيب |
| `tests/cli.rs::rotation_advances_across_runs` | التدوير يتقدّم ويحفظ حالته |
| `tests/cli.rs::list_themes_reads_palette_table` | جدول TSV الخارجي يُقرأ |
| `tests/cli.rs::convert_photo_resizes_and_writes_png` | التحويل الداخلي ينتج PNG |

---

<p align="right">
  <a href="../../README.ar.md">العربية README</a> | <a href="../../README.md">English README</a>
</p>
