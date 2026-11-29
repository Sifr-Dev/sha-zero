<div align="center">

<img src="assets/banner.svg" alt="sha-zero — SHA-256 من المواصفة" width="100%">

# sha-zero

**تطبيق SHA-256 من FIPS 180-4 بلغة C++17، بلا أي اعتمادية تشفيرية.**

</div>

<p align="center">
  <strong>العربية</strong> · <a href="README.md">English</a>
</p>

<div dir="rtl" align="right">

> `sha-zero` مكتبة SHA-256 وأداة سطر أوامر مدمجتان: صنف تدفقي
> `sifr::Sha256`، وحزمة CMake قابلة للتثبيت، وملف `sifr-crypt` يبصم
> الملفات أو stdin.

## نظرة عامة

يُنفّذ هذا المستودع SHA-256 كما تحدده FIPS 180-4: الحشو، وجدولة الرسالة، ودالة
الضغط، وهضم بـ `32` بايت، دون OpenSSL أو أي مكتبة تشفير أخرى. الجزء القابل
لإعادة الاستخدام هو `sifr::Sha256` في `include/sifr/sha256.h`؛ وأداة
`sifr-crypt` تغذّيه من ملف أو من stdin.

هدف المكتبة والملف التنفيذي وحزمة CMake: `sifr_sha256` و`sifr-crypt`
و`sifr::sha256`.

## المتطلبات

- مُصرِّف C++17 (تم التحقق على GCC 16.2.1 وClang).
- CMake 3.16 أو أحدث (تم التحقق على 4.5.1).
- Python 3 لاختبارَي المقارنة التفاضلية وواجهة الأوامر فقط.

## البناء والتثبيت

```sh
git clone https://github.com/Sifr-Dev/sha-zero.git
cd sha-zero
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

الناتج: `./build/sifr-crypt` ومكتبة `./build/libsifr_sha256.a` (مكتبة ثابتة
بافتراض إعداد CMake الافتراضي). وللتثبيت في نظام:

```sh
cmake --install build --prefix /usr/local
```

## البدء السريع

```sh
./build/sifr-crypt sha256 README.md
printf 'abc' | ./build/sifr-crypt sha256
```

مخرج واقعي من هذا الجهاز:

```console
$ printf 'abc' | ./build/sifr-crypt sha256
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
$ printf 'abc' | sha256sum
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad  -
```

## الاستخدام

### سطر الأوامر

```text
sifr-crypt sha256 [file|-]
sifr-crypt --version
```

- `file` ملف يُقرأ بالبايتات، و`-` أو حذف الوسيط يعني stdin.
- يُطبع الهضم السداسي العشري بالأحرف الصغيرة وسطر جديد عند النجاح فقط.
- لا توجد أعلام أخرى؛ `--help` غير مدعوم ويُعامَل كوسيط غير صالح.

| رمز الخروج | الحالة |
|---|---|
| `0` | نجاح |
| `1` | فشل فتح أو قراءة أو إغلاق ملف، أو فشل كتابة الخرج (بما فيه `/dev/full`) |
| `2` | استخدام خاطئ (وسيط ناقص أو زائد أو أمر غير `sha256`) |

### الاستخدام كمكتبة

```cpp
#include <sifr/sha256.h>

sifr::Sha256 hash;
hash.update(chunk1, size1);
hash.update(chunk2, size2);
std::string hex = hash.hexdigest();
std::string one = sifr::Sha256::hexdigest(data, size);
```

يقبل `update()` مخازن غير محاذاة. والدالتان `finish()` و`hexdigest()` ثابتتان
(const) وقابلتان للتكرار، ويمكن متابعة `update()` بعدهما. أما
`hexdigest(data, size)` فتحسب بصمة لمرة واحدة من مخزن واحد.

`digest_size` يساوي `32`، و`Digest` هو `std::array<std::uint8_t, 32>`.

### الاستخدام من مشروع CMake آخر

```cmake
find_package(sifr-crypt CONFIG REQUIRED)
target_link_libraries(my_app PRIVATE sifr::sha256)
```

## البنية

| المسار | المسؤولية |
|---|---|
| `include/sifr/sha256.h` | الواجهة العامة لـ `sifr::Sha256` |
| `src/sha256.cpp` | الحشو، جدولة الرسالة، الضغط، الترميز السداسي |
| `main.cpp` | أداة `sifr-crypt`: الوسائط، القراءة من ملف/stdin، الخرج |
| `tests/sha256_test.cpp` | متجهات FIPS، حدود التقسيم، عقد الواجهة |
| `tests/differential.py` | مقارنة حتمية مع `hashlib` عبر stdin والملفات |
| `tests/cli_test.py` | سلوك الأداة ومسارات فشل الإدخال/الإخراج |
| `tests/package-check.sh` | تثبيت الحزمة والتحقق منها من مشروع مستهلك |
| `cmake/sifr-cryptConfig.cmake.in` | قالب إعداد الحزمة المثبّتة |

## الإعدادات والحدود

| خيار CMake | الافتراضي | المعنى |
|---|---|---|
| `CMAKE_BUILD_TYPE` | — | استخدم `Release` للأداء و`Debug` مع المعقّمات |
| `SIFR_WARNINGS_AS_ERRORS` | `ON` | تحويل تحذيرات المصرِّف إلى أخطاء |
| `SIFR_ENABLE_SANITIZERS` | `OFF` | تشغيل ASan وUBSan معًا |
| `BUILD_TESTING` | `ON` (عبر CTest) | بناء الاختبارات |

بناء معقّم:

```sh
cmake -S . -B build-sanitized -DCMAKE_BUILD_TYPE=Debug -DSIFR_ENABLE_SANITIZERS=ON
cmake --build build-sanitized
ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 \
  ctest --test-dir build-sanitized --output-on-failure
```

## التحقق

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
./tests/package-check.sh
```

نتيجة التشغيل على هذا الجهاز (2026-11-29، GCC 16.2.1، CMake 4.5.1، Python 3.14.10):

```text
1/3 Test #1: unit ......... Passed
2/3 Test #2: differential . Passed   (372 cases)
3/3 Test #3: cli .......... Passed
100% tests passed out of 3
```

## استكشاف الأخطاء وإصلاحها

| العَرَض | السبب | المعالجة |
|---|---|---|
| `usage: sifr-crypt sha256 [file|-]` ورمز `2` | أمر غير `sha256` أو وسائط زائدة | استخدم `sha256` وملفًا واحدًا على الأكثر |
| `cannot open X: No such file or directory` | مسار خاطئ | تحقق من المسار أو استخدم `-` |
| `cannot read X: ...` | خطأ إدخال/إخراج أثناء القراءة | تحقق من الجهاز أو الصلاحيات |
| `cannot write digest` | stdout مغلق أو ممتلئ | وجّه الخرج إلى ملف صالح |
| فشل التهيئة على `find_package(sifr-crypt)` | بادئة التثبيت غير معروفة | مرِّر `-DCMAKE_PREFIX_PATH=/usr/local` |
| تحذير يُفشل البناء | `SIFR_WARNINGS_AS_ERRORS=ON` | أصلح التحذير، أو أوقف الخيار محليًا |
| البصمة تختلف عن `sha256sum` | الملف تغيّر أو الخرج مختلف المصدر | أعد الحساب؛ النتائج متطابقة للمدخل نفسه |

## قيود معروفة

- SHA-256 فقط: لا SHA-224 ولا SHA-512 ولا HMAC ولا KDF ولا تجزئة كلمات مرور.
  استخدم Argon2 لكلمات المرور.
- تطبيق قياسي (scalar): لا SHA-NI ولا امتدادات تشفير ARMv8 ولا توزيع SIMD؛
  أبطأ بنحو خمس مرات من تطبيق SHA-NI على هذا المعالج.
- المدخلات يجب أن تقل عن `2^64` بت وفق FIPS 180-4.
- لا ادّعاء تحصين زمني ثابت: هذه دالة تجزئة لا MAC ولا توقيع.

## التوثيق الإنجليزي

- [README.md](README.md) — النظرة العامة والقدرات والقياسات والقيود.
- [docs/verification.md](docs/verification.md) — سجل تشغيلات GCC وClang والمعقّمات.
- [LICENSE](LICENSE) — رخصة MIT.

## الترخيص

MIT. راجع [LICENSE](LICENSE).

---

<p align="center">
  <img src="assets/negative-mark.svg" alt="علامة Negative" width="40" height="40"><br>
  جزء من محفظة <strong>Negative</strong> · <a href="README.md">English</a>
</p>

</div>
