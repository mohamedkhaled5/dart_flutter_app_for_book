<div dir="rtl">

# التطبيق المتكامل — دفتر الملاحظات

تطبيق Flutter متكامل، مبني من أكواد كتاب **«Dart & Flutter: من الأساسيات إلى بناء تطبيقات احترافية»** (الفصول 22 و24 و25): تخزين محلي على القرص، حقن تبعيات بـ`get_it`، واختبارات تغطي الطبقات كلها من الملف إلى الشاشة.

## ما يفعله التطبيق

- ملاحظات بعنوان ونص ووسوم، تُحفظ في ملف JSON على القرص فتبقى بعد إغلاق التطبيق.
- بحث فوري في العنوان والنص والوسوم.
- إضافة وتعديل وحذف، مع تحقق من العنوان (مطلوب، ثلاثة أحرف على الأقل).
- الطبقات مفصولة: `NoteStorage` واجهة، و`JsonFileNoteStorage` تنفيذ على ملف، و`InMemoryNoteStorage` للاختبارات، و`NoteStore` حالة، و`get_it` يربط بينها في مكان واحد.

## المتطلبات

- **Flutter 3.47.0 أو أحدث**، وDart 3.14.3 أو أحدث (المشروع يستورد `package:material_ui/material_ui.dart`، وحزمة `material_ui` تطلب `flutter >= 3.47.0`).
- بُني واختُبر فعليًا على **Flutter 3.50.3 (stable) وDart 3.14.3**.
- **لا يبني للويب**: التخزين يستخدم `dart:io`، ولذلك أُزيل مجلد `web` من المشروع. الأندرويد وiOS وسطح المكتب مدعومة.

> **على Flutter أقدم من 3.47:** استبدل كل سطر `import 'package:material_ui/material_ui.dart';` بسطر `import 'package:flutter/material.dart';` واحذف `material_ui` من `pubspec.yaml`. لا شيء آخر يتغير.

## كيف تشغّله

```bash
flutter pub get
flutter run
```

```bash
flutter analyze      # No issues found
flutter test         # 22 اختبارًا
```

ملف البيانات يُكتب باسم `notes.json` في مجلد التشغيل الحالي. على جهاز حقيقي استبدل مساره بمجلد التطبيق عبر `path_provider`؛ التغيير في سطر واحد داخل `lib/di/locator.dart`.

## الإصدارات المثبّتة، وتحذير مهم

| الحزمة | الإصدار | ملاحظة |
| --- | --- | --- |
| `material_ui` | 1.14.0 | طريق Material المعتمد على Flutter 3.47+ |
| `get_it` | 9.3.0 | انظر التحذير أدناه |

**تحذير `get_it` 9.3.0:** إذا سجّلت خدمة كسولًا (`registerLazySingleton`) وكان مصنعها ينادي `locator<خدمة أخرى>()` كسولة مثلها، يرمي get_it الخطأ `Bad state: Future already completed` (StateError) عند أول طلب. الحل المستخدم هنا في `lib/di/locator.dart`: نحلّ التخزين أولًا ثم نسجّل المخزن كنسخة جاهزة:

```dart
locator.registerSingleton<NoteStore>(NoteStore(storage: locator<NoteStorage>()));
```

وهناك اختبار في `test/locator_test.dart` يثبت أن التسجيل مرتين لا يرمي، وأن الحل يعمل. إن رقّيت `get_it` فشغّل الاختبارات قبل الاعتماد.

## تنظيم الكود

```
lib/
  main.dart                  نقطة الدخول: يسجّل التبعيات ويحمّل المخزن
  models/note.dart           الملاحظة وJSON
  data/note_storage.dart     الواجهة + تخزين على ملف + تخزين في الذاكرة
  state/note_store.dart      الحالة: إضافة وتعديل وحذف وبحث وحفظ
  di/locator.dart            تسجيل التبعيات وحل مشكلة get_it 9.3.0
  screens/notes_screen.dart  القائمة والبحث
  screens/note_editor_screen.dart نموذج الإضافة والتعديل
test/
  note_test.dart             JSON والنسخ والحقول الناقصة
  note_storage_test.dart     ملف حقيقي في مجلد مؤقت: قراءة وكتابة وملف تالف
  note_store_test.dart       الحالة والبحث وعدد مرات الحفظ
  locator_test.dart          get_it: تسجيل مكرر، نسخة واحدة، الحقن
  app_test.dart              الواجهة: فراغ، إضافة، رفض عنوان فارغ، بحث
```

## ما لا يفعله

لا مزامنة ولا خادم: الملاحظات على الجهاز فقط. لا تسجيل دخول. الواجهة `NoteStorage` هي نقطة الوصل إذا أردت لاحقًا تخزينًا بعيدًا.

</div>
