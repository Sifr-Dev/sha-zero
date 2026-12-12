<div align="center">

# sha-zero

<p align="center"><img src="assets/brand/product.svg" alt="sha-zero" width="64" height="64"></p>

```text
 ████ █   █  ███        █████ █████ ████   ███
█     █   █ █   █          █  █     █   █ █   █
 ███  █████ █████  ███    █   ████  ████  █   █
    █ █   █ █   █        █    █     █  █  █   █
████  █   █ █   █       █████ █████ █   █  ███
```

**تطبيق SHA-256 من FIPS 180-4 بلغة C++17، بلا أي اعتمادية تشفيرية.**

</div>

<p align="center">
  <strong>العربية</strong> · <a href="README.md">English</a>
</p>

<div dir="rtl" align="right">

sha-zero تطبيق لخوارزمية SHA-256 بلغة C++17، مكتوب من مواصفة FIPS 180-4، بلا
OpenSSL وبلا نداءات إلى مكتبات التشفير في النظام. يأتي مكتبةً صغيرة وأمرًا يحسب
بصمة ملف أو الإدخال القياسي. استخدمه حين تحتاج SHA-256 داخل برنامج C++ من دون
اعتمادية كبيرة، أو حين تريد قراءة التطبيق كله في جلسة واحدة.

## البناء من المصدر

التثبيت المدعوم من المصدر. يكفي مترجم يدعم C++17 وCMake بإصدار 3.16 أو أحدث.
ثلاثة أوامر:

```sh
git clone https://github.com/Sifr-Dev/sha-zero.git
cd sha-zero && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

الأمر هو `./build/sifr-crypt`، وهدف المكتبة `sifr::sha256`. وأرشيف 0.2.0
لمعمارية Linux x86_64 وملف `SHA256SUMS` مرفقان بصفحة
[الإصدارات](https://github.com/Sifr-Dev/sha-zero/releases). والتغييرات بين
الإصدارات في [سجل التغييرات](CHANGELOG.md).

ولتثبيت الأمر والمكتبة الساكنة والترويسة وحزمة CMake:

```sh
cmake --install build --prefix /tmp/sifr-crypt-prefix
```

استبدل المسار بالمكان الذي تريده. بعدها يجد CMake الحزمة بـ
`find_package(sifr-crypt CONFIG REQUIRED)` ويربط `sifr::sha256`.

## شغّله

```console
$ printf 'abc' | ./build/sifr-crypt sha256
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad

$ printf 'abc' | sha256sum
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad  -

$ ./build/sifr-crypt sha256 LICENSE
573e169e90bc2855c1f4974a744bd7cbc9eb72841541a30c6224a7cbdde28ca4

$ ./build/sifr-crypt
usage: sifr-crypt sha256 [file|-]
```

تطبع الأداة 64 حرفًا سداسيًا عشريًا بحروف صغيرة ثم سطرًا جديدًا، ولا شيء غير
ذلك. والرمز `-` أو غياب الوسيط يعني القراءة من الإدخال القياسي. وأي خطأ في فتح
الملف أو قراءته أو إغلاقه أو كتابة البصمة يطبع رسالة على الخطأ القياسي ويعيد 1،
فيظهر امتلاء القرص خطأً لا نجاحًا:

```console
$ ./build/sifr-crypt sha256 missing.txt
sifr-crypt: cannot open missing.txt: No such file or directory
$ echo $?
1
```

## استخدمها كمكتبة

```cpp
#include <sifr/sha256.h>

sifr::Sha256 hash;
hash.update(data, size);             // استدعِها كم مرة تشاء
std::string hex = hash.hexdigest();  // ثابتة وقابلة للتكرار،
                                     // ويمكنك المتابعة بعدها
```

تأخذ `update()` أي مخزن متصل في الذاكرة. ويعيد `finish()` 32 بايتًا خامًا،
ويعيد `hexdigest()` الصيغة السداسية عشرية. كلاهما `const` وكلاهما قابل للتكرار،
ولا يستهلك أي منهما الحالة. ونسخ الكائن ينسخ حالته ويحسب مستقلاً. ويتوفر مساعد
ثابت للحساب دفعة واحدة هو `sifr::Sha256::hexdigest(data, size)`.

ولا يحتاج المشروع المستهلك أكثر من اسم الحزمة والهدف:

```cmake
find_package(sifr-crypt CONFIG REQUIRED)
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE sifr::sha256)
```

ثم اضبطه بـ `-DCMAKE_PREFIX_PATH=/tmp/sifr-crypt-prefix`. وسكربت
`tests/package-check.sh` ينفذ دورة التثبيت والاستهلاك هذه نفسها، ويشغله CI في كل
دفع.

## الأداء والمقارنة مع coreutils

SHA-256 على ملف حجمه 512 ميبيبايت، أفضل ثلاث محاولات، على معالج AMD Ryzen 7
7435HS وبـ GCC 16.2.1:

| | sha-zero | GNU `sha256sum` 9.12 |
|---|---|---|
| الزمن | 1.53 ثانية | 0.28 ثانية |
| الإنتاجية الفعلية | نحو 335 ميبيبايت/ثانية | نحو 1830 ميبيبايت/ثانية |
| الذروة في الذاكرة | 3.7 ميبيبايت | 4.4 ميبيبايت |
| البصمة | متطابقة | متطابقة |

الفارق سببه تسريع عتادي. يستخدم `sha256sum` من GNU تعليمات SHA-NI في المعالج،
بينما هذا التطبيق شيفرة عادية محمولة بلا امتدادات SHA ولا امتدادات ARMv8 ولا
SIMD. البصمة واحدة لأن الاثنين يحسبان SHA-256، ونسبة 5.5 إلى 1 هي ثمن البقاء
محمولاً. الطريقة والعتاد في [docs/benchmarks.md](docs/benchmarks.md).

وتختلف الأداة عن `sha256sum` في الشكل أيضًا: يقبل `sha256sum` عدة ملفات، ويطبع
`<digest>  <name>`، ويتحقق من قائمة بـ `-c`. أما `sifr-crypt` فيحسب مدخلاً
واحدًا ويطبع البصمة وحدها.

## الحدود

- SHA-256 فقط. لا SHA-224 ولا SHA-512 ولا SHA-3 ولا HMAC ولا اشتقاق مفاتيح.
  لكلمات المرور استخدم Argon2 وليس هذه الأداة.
- لا تسريع عتادي، فهي أبطأ نحو خمس مرات من `sha256sum` على معالج يدعم SHA-NI.
- لم تُراجَع من ناحية زمن التنفيذ الثابت. هي دالة تجزئة وليست MAC ولا مخطط توقيع،
  وليست وحدة معتمدة وفق FIPS.
- يجب أن يكون المدخل أقصر من 2^64 بت، وهو حد FIPS 180-4. وترفض المكتبة ما يتجاوزه
  بـ `std::length_error` قبل أن يفيض العداد.
- مدخل واحد في كل استدعاء لسطر الأوامر، ولا وضع تحقق، ولا خرج متوافق مع تحقق
  `sha256sum`.
- رغم اسم المستودع، لا توجد أي شيفرة للمعرفة الصفرية هنا.

القائمة الكاملة في [docs/limits.md](docs/limits.md).

## ما لا يفعله

- لا SHA-224 ولا SHA-512.
- لا HMAC-SHA-256 ولا HKDF ولا PBKDF2 ولا أي بناء فوق دالة الضغط.
- لا مسار مسرَّع بـ SHA-NI ولا ARMv8 ولا SIMD.
- لا وضع تدفقي في سطر الأوامر ولا عدة ملفات إدخال ولا تحقق من بصمات.
- لا التزام ولا إثبات ولا أي بدائية للمعرفة الصفرية.

## الاختبار

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

```console
$ ctest --test-dir build --output-on-failure
Test project <checkout>/build
    Start 1: unit
1/3 Test #1: unit .............................   Passed    0.04 sec
    Start 2: differential
2/3 Test #2: differential .....................   Passed    1.34 sec
    Start 3: cli
3/3 Test #3: cli ..............................   Passed    0.12 sec

100% tests passed out of 3

Total Test time (real) =   1.51 sec
```

ثلاث مجموعات. `unit` تفحص متجهات NIST بما فيها مليون حرف `a`، وكل تقسيم لكل
متجه، والتجزئة بايتًا بايت للأحجام من 0 إلى 257، وكل تقسيم لرسالة تمتد على عدة
كتل، والبيانات الثنائية، وعقد الواجهة. و`differential` تقارن 372 حالة مع
`hashlib` في Python عبر الإدخال القياسي وملف حقيقي. و`cli` تغطي اختيار المدخل
والإدخال الكبير ومسارات الفشل. ومجموعة `unit` مسجلة دائمًا، أما `differential`
و`cli` فتحتاجان Python 3 ويُسجَّلان عند العثور على مفسّر. ويشغّل CI نسخة GCC
release، ونسخة GCC debug تحت AddressSanitizer وUndefinedBehaviorSanitizer، ونسخة
Clang release، كلها بتحذيرات كأخطاء. والتغطية الدقيقة والسجل في
[docs/verification.md](docs/verification.md).

## التوثيق

- [المعمارية](docs/architecture.md): دالة الضغط وجدول الرسالة والحشو وواجهة
  التدفق.
- [التحقق](docs/verification.md): المتجهات واختبارات المقارنة والنتائج المرجعية.
- [القياس](docs/benchmarks.md): الطريقة والمقارنة.
- [الحدود](docs/limits.md): ما يستبعده التطبيق عمدًا.
- [النسخ العربية](docs/ar/): الوثائق العميقة نفسها بالعربية.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/sha-zero/">sha-zero</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## الترخيص

MIT، حقوق النشر 2026 محمد صلاحي. انظر [LICENSE](LICENSE).

</div>
