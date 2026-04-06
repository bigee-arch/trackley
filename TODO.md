# Trackley1 Improvements TODO

## Plan Overview
Approved plan focusing on UI enhancements per user feedback, plus essential fixes (debugPrint removal, TODOs). Iterative steps.

## Steps (Completed: ✅ | Pending: ⏳)

### 1. ✅ Update pubspec.yaml
   - Add logger package.
   - `flutter pub get`

### 2. ✅ Remove debugPrints & add logger
   - main.dart, database_helper.dart (primary files with prints).
   - Integrate logger.

### 3. ⏳ **UI Focus: Enhance add_habit_sheet.dart** 
   - Add category picker (Health, Productivity, etc.).
   - Better validation, animations, accessibility.

### 4. ✅ **UI Focus: Polish today_screen.dart**
   - Fix finance placeholder with transaction summary.
   - Add shimmer loading, better responsiveness.

### 5. ✅ Fix TODOs
   - habit_provider.dart: Implement weekly frequency logic.
   - dependency_injection.dart: Add MoneyRepository stub.
   - friends_tab.dart: Implement Decline button.

### 6. ✅ Expand gamification_logic.dart
   - Add 2-3 new achievements.

### 7. ✅ General UI/Perf Polish
   - Keys to Lists, const constructors.
   - `flutter analyze` & test `flutter run`.

### 8. ⏳ Final Completion
   - attempt_completion with demo command.

Updated on each step completion.

