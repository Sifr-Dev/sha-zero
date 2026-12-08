<div dir="rtl" align="right">

[English](../verification.md) | **العربية**

# التحقق

يُفحص التطبيق مقابل متجهات SHA-256 المنشورة، ومقابل تطبيق مستقل على إدخال عشوائي
ومنظم، وعبر سطر الأوامر كما يستدعيه المستخدم. ويشغّل `ctest` المجموعتين الأوليين
كمدخلَي اختبار `unit` و`differential`، والثالثة كـ `cli`. ومدخل `unit` مسجّل
دائمًا. أما `differential` و`cli` فيحتاجان مفسّر Python 3 ويُسجَّلان عند عثور
CMake على واحد.

## المتجهات المنشورة

يثبّت `tests/sha256_test.cpp` رسائل NIST المثال من FIPS 180-4 ويقارن البصمة
كاملة بـ 256 بت:

| الرسالة | البايتات | البصمة المتوقعة |
|---|---|---|
| فارغة | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `abc` | 3 | `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad` |
| `abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq` | 56 | `248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1` |
| `abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu` | 112 | `cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1` |
| مليون بايت من `a` | 1000000 | `cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0` |

تعبر الرسالتان ذات 56 و112 بايتًا حدّي 448 و896 بت، فتجرّبان حشوًا يحتاج كتلة
أخيرة واحدة وحشوًا يحتاج كتلتين.

تُجزَّأ كل متجهة مرتين. فمسار المرة الواحدة يستدعي الدالة المساعدة الساكنة. ومسار
التدفق يقسّم البايتات نفسها عند كل إزاحة ممكنة، من صفر إلى الطول الكامل، ويجزّئ
القطعتين بنداءي `update()` منفصلين. والتطبيق التدفقي الذي يسيء معالجة مخزن مؤقت
جزئي يفشل عند بعض التقسيمات. وتُجرَّب متجهة المليون بايت أيضًا في أجزاء من 1
و55 و56 و63 و64 و65 و4096 و65536 بايتًا، وهو ما يغطي أحجام مخزن مؤقت أقل من حجم
الكتلة وعنده وفوقه.

ثم يجزّئ الاختبار الأحجام من 0 إلى 257 من رسالة ثنائية حتمية بايتًا بايتًا ويقارن
كل نتيجة ببصمة المرة الواحدة للبايتات نفسها. ويعيد كل تقسيم إلى قطعتين لرسالة من
1025 بايتًا، فتُفحص رسالة تمتد على سبع عشرة كتلة عند كل حد داخلي. ومدخل ثابت
يحوي البايتات `0x00` و`0x80` و`0xff` يثبّت السلوك على بيانات ليست نصًا.

## فحوص عقد الواجهة

يؤكد ملف الاختبار نفسه أجزاء الواجهة التي يسهل كسرها:

- `hexdigest(nullptr, 0)` يرجع البصمة الفارغة.
- `hash(nullptr, 1)` يرفع `std::invalid_argument`.
- `finish()` و`hexdigest()` قابلان للتكرار ولا يستهلكان الحالة.
- تحديث بعد `finish()` يواصل من الحالة السابقة.
- نسخة من تجزئة تنتج البصمة نفسها التي ينتجها الأصل.

## الاختبار التفاضلي

يقارن `tests/differential.py` الملف التنفيذي المبني بـ `hashlib.sha256` في Python
على 372 حالة حتمية. والبذرة ثابتة، فالفشل يتكرر بالضبط. والأطوال هي كل قيمة من
0 إلى 257، وحدود الكتلة والإدخال والإخراج 511 و512 و513 و1023 و1024 و1025 و4095
و4096 و4097 و65535 و65536 و65537 و1000000، ومئة طول عشوائي تحت 200000، ومدخل
واحد بحجم 8 MiB زائد 137 بايتًا لا يكون حجمه من مضاعفات مخزن قراءة سطر الأوامر.

تمر كل حالة عبر الملف التنفيذي مرتين: مرة بالبيانات على الإدخال القياسي ومرة عبر
ملف حقيقي. ويتطلب الاختبار حالة خروج 0، وخطأ قياسي فارغًا، وبصمة `hashlib` نفسها
بالضبط يتبعها سطر جديد على الخرج القياسي. فالإدخال الثنائي وبيتات NUL المدمجة
والأحجام غير المتوافقة مع مخزن القراءة البالغ 64 KiB يغطيها تطبيق لا يشارك هذا
التطبيق أي كود.

## سلوك سطر الأوامر

يشغّل `tests/cli_test.py` الملف التنفيذي كصندوق أسود:

- الإدخال القياسي الضمني، و`-` الصريح، وملف يحوي بيانات فارغة ونصية وثنائية
  ومتعددة الأسطر
- اسم ملف فيه مسافة
- إدخال أكبر من مخزن قراءة واحد، عبر الإدخال القياسي وعبر ملف
- أمر غائب، وأمر مجهول، ووسائط أكثر من اللازم، و`--version` بوسيط إضافي
- ملف غائب، ومجلد، وإدخال قياسي للكتابة فقط
- `/dev/full` كخرج قياسي، ويجب أن يبلّغ عن فشل كتابة ويعيد قيمة غير صفرية
- `--version`، ويجب أن يطبع `sifr-crypt 0.2.0` بالضبط

وحالتا المجلد و`/dev/full` خاصتان بـ Linux وتُتخطّيان على منصات أخرى.

## التشغيل المرجعي

شُغّل على x86-64 Linux، النواة 7.3.6، AMD Ryzen 7 7435HS، GCC 16.2.1، CMake
4.5.1، Python 3.14.10:

```console
$ cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
$ cmake --build build --parallel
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

ويعالج البناء التحذيرات كأخطاء، مع `-Wall -Wextra -Wpedantic -Wconversion
-Wsign-conversion -Wshadow`.

## أدوات التعقيم

يمكن تشغيل نسخ التصحيح تحت AddressSanitizer وUndefinedBehaviorSanitizer:

```sh
cmake -S . -B build-sanitized -DCMAKE_BUILD_TYPE=Debug -DSIFR_ENABLE_SANITIZERS=ON
cmake --build build-sanitized --parallel
ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 \
  ctest --test-dir build-sanitized --output-on-failure
```

أبلغ تشغيل مرجعي بـ GCC 16.2.1 عن:

```console
1/3 Test #1: unit .............................   Passed    0.67 sec
2/3 Test #2: differential .....................   Passed    9.75 sec
3/3 Test #3: cli ..............................   Passed    0.43 sec

100% tests passed out of 3

Total Test time (real) =  10.87 sec
```

ولم يُكتب أي تشخيص من أدوات التعقيم أثناء التشغيل.

## الحزمة المثبتة

يكتب `cmake --install build --prefix /tmp/sifr-crypt-prefix` الأمر والمكتبة
الساكنة والترويسة العامة والترخيص وملفات حزمة CMake:

```text
/tmp/sifr-crypt-prefix/bin/sifr-crypt
/tmp/sifr-crypt-prefix/include/sifr/sha256.h
/tmp/sifr-crypt-prefix/lib/libsifr_sha256.a
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-cryptConfig.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-cryptConfigVersion.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-crypt-targets.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-crypt-targets-release.cmake
/tmp/sifr-crypt-prefix/share/licenses/sifr-crypt/LICENSE
```

ومشروع مستهلك منفصل بـ `CMakeLists.txt` و`main.cpp` خاصين به:

```cmake
cmake_minimum_required(VERSION 3.16)
project(consumer LANGUAGES CXX)
find_package(sifr-crypt CONFIG REQUIRED)
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE sifr::sha256)
```

```cpp
#include <sifr/sha256.h>
#include <iostream>

int main()
{
    std::cout << sifr::Sha256::hexdigest("abc", 3) << '\n';
}
```

يُبنى مقابل الحزمة المثبتة وينتج البصمة المتوقعة:

```console
$ cmake -S /tmp/sifr-crypt-consumer -B /tmp/sifr-crypt-consumer/build -DCMAKE_PREFIX_PATH=/tmp/sifr-crypt-prefix
$ cmake --build /tmp/sifr-crypt-consumer/build
$ /tmp/sifr-crypt-consumer/build/consumer
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
```

ويبلّغ الأمر المثبت عن إصداره ويجزّئ الإدخال نفسه:

```console
$ /tmp/sifr-crypt-prefix/bin/sifr-crypt --version
sifr-crypt 0.2.0
```

ويكرر `tests/package-check.sh` هذه الدورة في بادئة مؤقتة ويفشل إذا لم يعمل
المستهلك أو الأمر المثبت.

## التكامل المستمر

يبني `.github/workflows/ci.yml` ويفحص ثلاث تهيئات عند كل دفع وطلب سحب:

| المهمة | المترجم | البناء | أدوات التعقيم |
|---|---|---|---|
| `gcc-release` | GCC | Release | معطّلة |
| `gcc-debug-sanitized` | GCC | Debug | ASan + UBSan، كشف التسريبات، التوقف عند الخطأ |
| `clang-release` | Clang | Release | معطّلة |

وتبني مهمة رابعة شجرة الإصدار، وتفحص سلسلة الإصدار، وتثبّت في بادئة مرحلية، وتنتج
أرشيف الإصدار، وتشغّل `tests/package-check.sh`، الذي يبني مشروع مستهلك منفصلًا
مقابل حزمة CMake المثبتة.

</div>
