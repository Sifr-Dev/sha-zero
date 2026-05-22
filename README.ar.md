<div align="center">

<img src="assets/banner.svg" alt="sha-zero: SHA-256 من المواصفة" width="100%">

# sha-zero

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

خوارزمية SHA-256 بلغة C++17 مكتوبة من مواصفة FIPS 180-4، بلا أي مكتبة تشفير.
استخدمها مكتبةً صغيرة أو أمرًا يحسب بصمة الملفات والإدخال القياسي.

## التثبيت

لا توجد حزمة جاهزة بعد. ابنِها من المصدر باستخدام CMake ومترجم يدعم C++17:

```sh
git clone https://github.com/Sifr-Dev/sha-zero.git
cd sha-zero
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

الأمر هو `./build/sifr-crypt`، وهدف المكتبة `sifr::sha256`. ولتثبيتها لمشاريع
أخرى:

```sh
cmake --install build --prefix /usr/local
```

بعدها يجدها CMake بـ `find_package(sifr-crypt CONFIG REQUIRED)` ويربط
`sifr::sha256`. وسكربت `tests/package-check.sh` يبني مستهلكًا صغيرًا بهذه الطريقة،
فالحزمة تُفحص في كل تشغيل.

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

تطبع البصمة بالنظام السداسي عشري وبحروف صغيرة فقط. والرمز `-` أو غياب الوسيط يعني
القراءة من الإدخال القياسي. وأخطاء الفتح والقراءة والكتابة تطبع رسالة وتنتهي
بالرمز 1، فيظهر امتلاء القرص خطأً لا نجاحًا:

```console
$ ./build/sifr-crypt sha256 missing.txt
sifr-crypt: cannot open missing.txt: No such file or directory
$ echo $?
1
```

كمكتبة:

```cpp
#include <sifr/sha256.h>

sifr::Sha256 hash;
hash.update(data, size);             // استدعِها كم مرة تشاء
std::string hex = hash.hexdigest();  // ثابتة وقابلة للتكرار،
                                     // ويمكنك المتابعة بعدها
```

## الأداء

شيفرة عادية بلا امتدادات SHA العتادية: نحو 328 ميبيبايت/ثانية على ملف حجمه
512 ميبيبايت، مقابل نحو 1,707 لـ `sha256sum` من GNU مع SHA-NI على عتاد القياس.
والبصمات متطابقة. العتاد والطريقة في
[docs/benchmarks.md](docs/benchmarks.md).

## الحدود

- SHA-256 فقط. لا SHA-224 ولا SHA-512 ولا HMAC ولا اشتقاق مفاتيح. لكلمات المرور
  استخدم Argon2 وليس هذه الأداة.
- لا تستخدم SHA-NI ولا امتدادات ARMv8 ولا SIMD، فهي أبطأ خمس مرات تقريبًا من نسخة
  مسرَّعة على معالج يدعم SHA-NI.
- لم تُراجَع من ناحية زمن التنفيذ الثابت. هي دالة تجزئة وليست MAC ولا مخطط توقيع.
- يجب أن يكون المدخل أقصر من 2^64 بت، وهو حد FIPS 180-4.
- رغم اسم المستودع، لا توجد أي شيفرة للمعرفة الصفرية هنا.

## ما لا يفعله

- لا SHA-224 ولا SHA-512.
- لا HMAC-SHA-256 ولا HKDF فوق نواة الضغط.
- لا مسار مسرَّع بالعتاد.
- لا وضع تدفقي في سطر الأوامر ولا عدة ملفات إدخال.
- لا التزام ولا إثبات ولا أي بدائية للمعرفة الصفرية.

## الاختبار

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

```console
$ ctest --test-dir build --output-on-failure
2/3 Test #2: differential .....................   Passed    1.22 sec
3/3 Test #3: cli ..............................   Passed    0.10 sec

100% tests passed out of 3
```

ثلاث مجموعات: متجهات FIPS بما فيها مليون حرف `a` وكل حدود الحشو، و372 حالة
تُقارَن مع `hashlib` في Python عبر الإدخال القياسي وملف حقيقي، ومسارات فشل سطر
الأوامر. ويشغّلها CI بـ GCC release، وGCC debug تحت ASan وUBSan، وClang release.
السجل في [docs/verification.md](docs/verification.md).

## الترخيص

MIT، انظر [LICENSE](LICENSE).

---

<p align="center">
  <img src="assets/negative-mark.svg" alt="علامة Negative" width="40" height="40"><br>
  <a href="README.md">English</a>
</p>

</div>
