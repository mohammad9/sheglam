# دليل إعداد Firebase Push Notifications - بالعربي

## 📋 الخطوات المطلوبة في Firebase Console

### الخطوة 1: إضافة التطبيق إلى Firebase Project

1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. اختر المشروع `qitaa-ed480` (أو المشروع المخصص لك)
3. اضغط على أيقونة الإعدادات ⚙️ بجانب "Project Overview"
4. اختر "Project settings"

### الخطوة 2: إضافة Android App

1. في صفحة Project settings، اذهب إلى تبويب "Your apps"
2. اضغط على أيقونة Android `</>`
3. أدخل:
   - **Android package name**: `app.glam.store.sheglam` (من `android/app/build.gradle`)
   - **App nickname** (اختياري): `Sheglam Android`
   - **Debug signing certificate SHA-1** (اختياري - يمكن تخطيه الآن)
4. اضغط "Register app"

### الخطوة 3: تحميل ملف google-services.json

1. بعد تسجيل التطبيق، سيظهر لك زر "Download google-services.json"
2. اضغط على الزر لتحميل الملف
3. **مهم جداً**: ضع الملف في المسار التالي:
   ```
   android/app/google-services.json
   ```
   (يجب أن يكون داخل مجلد `android/app/` مباشرة)

### الخطوة 4: إضافة iOS App (إذا كنت تريد دعم iOS)

1. في نفس صفحة "Your apps"، اضغط على أيقونة iOS
2. أدخل:
   - **iOS bundle ID**: Bundle ID من Xcode (عادة `app.glam.store.sheglam`)
   - **App nickname** (اختياري): `Sheglam iOS`
3. اضغط "Register app"
4. حمّل ملف `GoogleService-Info.plist`
5. ضع الملف في المسار:
   ```
   ios/Runner/GoogleService-Info.plist
   ```

### الخطوة 5: تفعيل Cloud Messaging API

1. في Firebase Console، اذهب إلى "Messaging" من القائمة الجانبية
2. إذا ظهرت رسالة تفعيل، اضغط "Enable"
3. انتظر حتى يتم التفعيل

### الخطوة 6: إرسال إشعار تجريبي

#### طريقة 1: إرسال إشعار عام (لجميع المستخدمين)

1. في صفحة "Messaging"، اضغط على "New campaign"
2. اختر "Firebase Notification messages"
3. أدخل:
   - **Notification title**: عنوان الإشعار
   - **Notification text**: نص الإشعار
4. في "Target":
   - اختر "All users" (لإرسال لجميع المستخدمين)
5. (اختياري) في "Additional options":
   - يمكنك إضافة "Custom data" للتنقل:
     ```
     Key: screen
     Value: home
     ```
6. اضغط "Review" ثم "Publish"

#### طريقة 2: إرسال إشعار لمستخدم معين (Token-based)

1. شغّل التطبيق على الجهاز
2. افتح Logcat (Android) أو Console (iOS)
3. ابحث عن "FCM Token" في الـ logs
4. انسخ الـ Token
5. في Firebase Console:
   - اذهب إلى "Messaging" > "New campaign"
   - اختر "Firebase Notification messages"
   - في "Target"، اختر "Single device"
   - الصق الـ Token في الحقل
   - أدخل العنوان والنص
   - اضغط "Publish"

### الخطوة 7: اختبار الإشعارات

#### اختبار في الحالات المختلفة:

1. **التطبيق مفتوح (Foreground)**:
   - شغّل التطبيق
   - أرسل إشعار من Firebase Console
   - يجب أن يظهر الإشعار في أعلى الشاشة

2. **التطبيق في الخلفية (Background)**:
   - اضغط زر Home لتصغير التطبيق
   - أرسل إشعار
   - يجب أن يظهر في Notification Bar
   - اضغط على الإشعار - يجب أن يفتح التطبيق

3. **التطبيق مقفول (Terminated)**:
   - أغلق التطبيق تماماً
   - أرسل إشعار
   - يجب أن يظهر في Notification Bar
   - اضغط على الإشعار - يجب أن يفتح التطبيق

## 🔧 الخطوات المطلوبة في الكود (تم تنفيذها)

✅ تم إضافة Firebase dependencies في `pubspec.yaml`
✅ تم إنشاء `FirebaseMessagingService` في `lib/firebase_messaging_service.dart`
✅ تم تحديث `AndroidManifest.xml` لإضافة permissions
✅ تم تحديث `main.dart` لتهيئة Firebase
✅ تم تحديث `build.gradle` لإضافة Google Services plugin
✅ تم تحديث `AppDelegate.swift` لدعم iOS notifications

## 📱 الخطوات المتبقية (يجب عليك تنفيذها)

### 1. تثبيت Dependencies

افتح Terminal في مجلد المشروع وقم بتشغيل:
```bash
flutter pub get
```

### 2. إضافة ملف google-services.json

- حمّل الملف من Firebase Console (كما شرحنا أعلاه)
- ضعه في `android/app/google-services.json`

### 3. إضافة ملف GoogleService-Info.plist (لـ iOS فقط)

- حمّل الملف من Firebase Console
- ضعه في `ios/Runner/GoogleService-Info.plist`

### 4. Build و Test

```bash
# للـ Android
flutter run

# للـ iOS (يحتاج Mac)
flutter run -d ios
```

## 🎯 ملاحظات مهمة

1. **الإشعارات عامة**: الكود الحالي يدعم إرسال إشعارات عامة لجميع المستخدمين
2. **Navigation**: عند الضغط على الإشعار، سيتم فتح التطبيق والانتقال إلى Home Screen
3. **Custom Data**: يمكنك إضافة بيانات مخصصة في Firebase Console للتنقل لصفحات معينة
4. **Token**: كل جهاز له Token فريد - يمكنك استخدامه لإرسال إشعارات لمستخدم معين

## ❓ حل المشاكل الشائعة

### المشكلة: الإشعارات لا تظهر
- تأكد من إضافة `google-services.json` في المكان الصحيح
- تأكد من تشغيل `flutter pub get`
- تأكد من تفعيل Cloud Messaging API في Firebase Console
- تحقق من الـ logs في Android Studio/Xcode

### المشكلة: الإشعارات تظهر لكن لا تفتح التطبيق
- تأكد من إضافة route `/home` في `main.dart` (تم إضافتها)
- تحقق من الـ logs لمعرفة إذا كان هناك خطأ في Navigation

### المشكلة: Build Error
- تأكد من إضافة Google Services plugin في `build.gradle`
- تأكد من وجود `google-services.json`
- جرب `flutter clean` ثم `flutter pub get`

## 📞 الدعم

إذا واجهت أي مشاكل، تحقق من:
1. Firebase Console - تأكد من تفعيل Cloud Messaging
2. Logs في Android Studio/Xcode
3. ملف `google-services.json` موجود في المكان الصحيح

---

**تم إعداد الكود بالكامل! الآن فقط اتبع الخطوات في Firebase Console وأضف الملفات المطلوبة.**

