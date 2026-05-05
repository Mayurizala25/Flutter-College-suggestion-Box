#!/usr/bin/env bash
# Firebase Authentication System - Quick Commands & Scripts
# Copy these commands to quickly perform common tasks

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║   Firebase Authentication System - Command Reference           ║"
echo "╚════════════════════════════════════════════════════════════════╝"

# ═══════════════════════════════════════════════════════════════════════════
# SETUP & INSTALLATION
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "📦 SETUP & INSTALLATION"
echo "────────────────────────────────────────────────────────────"

# Install dependencies
echo "▶ Install Flutter dependencies:"
echo "  flutter pub get"

# Run the app
echo ""
echo "▶ Run the app (debug):"
echo "  flutter run"

# Run on specific device
echo ""
echo "▶ Run on specific device:"
echo "  flutter run -d <device-id>"
echo "  flutter devices  # List available devices"

# Run with verbose logging
echo ""
echo "▶ Run with verbose output:"
echo "  flutter run --verbose"

# ═══════════════════════════════════════════════════════════════════════════
# ANDROID & GOOGLE SIGN-IN
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🔐 ANDROID & GOOGLE SIGN-IN SETUP"
echo "────────────────────────────────────────────────────────────"

echo "▶ Get Android SHA-1 fingerprint:"
echo "  keytool -list -v -keystore ~/.android/debug.keystore"
echo ""
echo "  When prompted for password, press Enter (default: 'android')"
echo ""
echo "  Look for: 'SHA1:' line"
echo "  Add this SHA-1 to Firebase Console:"
echo "    • Go to console.firebase.google.com"
echo "    • Select project 'suggestion_box'"
echo "    • Go to Settings → Project Settings"
echo "    • Scroll to 'Android' section"
echo "    • Add SHA-1 fingerprint"

echo ""
echo "▶ Get iOS Bundle ID:"
echo "  open ios/Runner.xcodeproj"
echo ""
echo "  In Xcode:"
echo "    • Select Runner → Build Settings"
echo "    • Search for 'Bundle Identifier'"
echo "    • Copy value"
echo "    • Add to Firebase Console iOS app settings"

# ═══════════════════════════════════════════════════════════════════════════
# BUILD & DEPLOYMENT
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🚀 BUILD & DEPLOYMENT"
echo "────────────────────────────────────────────────────────────"

echo "▶ Build APK (Android):"
echo "  flutter build apk --release"
echo ""
echo "  Output: build/app/outputs/apk/release/"

echo ""
echo "▶ Build iOS (macOS only):"
echo "  flutter build ios --release"
echo ""
echo "  Output: build/ios/iphoneos/"

echo ""
echo "▶ Build Web:"
echo "  flutter build web --release"
echo ""
echo "  Output: build/web/"

# ═══════════════════════════════════════════════════════════════════════════
# FIREBASE CONFIGURATION
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "⚙️  FIREBASE CONFIGURATION"
echo "────────────────────────────────────────────────────────────"

echo "▶ Install Firebase CLI:"
echo "  npm install -g firebase-tools"

echo ""
echo "▶ Login to Firebase:"
echo "  firebase login"

echo ""
echo "▶ Initialize Firebase (if not done):"
echo "  firebase init"

echo ""
echo "▶ Deploy Firestore rules:"
echo "  firebase deploy --only firestore:rules"

echo ""
echo "▶ Deploy functions (if any):"
echo "  firebase deploy --only functions"

echo ""
echo "▶ Reconfigure FlutterFire:"
echo "  flutterfire configure"
echo ""
echo "  Select project: suggestion_box"
echo "  Select platforms: Android, iOS, Web, etc."

# ═══════════════════════════════════════════════════════════════════════════
# TESTING & DEBUGGING
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🧪 TESTING & DEBUGGING"
echo "────────────────────────────────────────────────────────────"

echo "▶ Run Flutter tests:"
echo "  flutter test"

echo ""
echo "▶ Run specific test file:"
echo "  flutter test test/auth_service_test.dart"

echo ""
echo "▶ Enable DevTools:"
echo "  flutter pub global activate devtools"
echo "  devtools"

echo ""
echo "▶ Attach debugger:"
echo "  flutter attach"

echo ""
echo "▶ View device logs:"
echo "  flutter logs"

echo ""
echo "▶ Clear app cache:"
echo "  flutter clean"

echo ""
echo "▶ Rebuild entire project:"
echo "  flutter clean && flutter pub get && flutter run"

# ═══════════════════════════════════════════════════════════════════════════
# CODE ANALYSIS
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "📊 CODE ANALYSIS & FORMATTING"
echo "────────────────────────────────────────────────────────────"

echo "▶ Run analyzer (check for issues):"
echo "  flutter analyze"

echo ""
echo "▶ Format code:"
echo "  dart format lib/"

echo ""
echo "▶ Format all Dart files:"
echo "  dart format ."

echo ""
echo "▶ Fix formatting issues:"
echo "  dart fix --apply"

# ═══════════════════════════════════════════════════════════════════════════
# FIRESTORE RULES
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "📋 FIRESTORE SECURITY RULES"
echo "────────────────────────────────────────────────────────────"

echo "▶ These rules should be in firestore.rules:"
echo ""
cat << 'EOF'
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth.uid == userId;
      allow create: if request.auth.uid == request.resource.data.uid;
      allow update: if request.auth.uid == userId;
      allow delete: if false;
    }
  }
}
EOF
echo ""
echo "▶ Deploy rules:"
echo "  firebase deploy --only firestore:rules"

# ═══════════════════════════════════════════════════════════════════════════
# DATABASE OPERATIONS
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🗄️  DATABASE OPERATIONS"
echo "────────────────────────────────────────────────────────────"

echo "▶ View Firestore data:"
echo "  • Go to: https://console.firebase.google.com"
echo "  • Select: suggestion_box project"
echo "  • Click: Firestore Database"
echo "  • Browse: collections and documents"

echo ""
echo "▶ Query users collection:"
echo "  • Collection: users"
echo "  • Documents: one per Firebase user"
echo "  • Fields:"
echo "    - uid: string"
echo "    - email: string"
echo "    - name: string"
echo "    - role: 'student'"
echo "    - createdAt: timestamp"

echo ""
echo "▶ Delete user (via Firebase Console):"
echo "  • Authentication → Users"
echo "  • Click user → Delete account"
echo ""
echo "  ⚠️  This removes auth user AND Firestore document"

# ═══════════════════════════════════════════════════════════════════════════
# TERMINAL SHORTCUTS
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "⌨️  USEFUL TERMINAL SHORTCUTS"
echo "────────────────────────────────────────────────────────────"

echo "▶ Quick run (shortcut):"
echo "  alias fr='flutter run'"
echo "  alias fc='flutter clean'"
echo "  alias fpg='flutter pub get'"

echo ""
echo "▶ Add to ~/.bashrc or ~/.zshrc, then:"
echo "  source ~/.bashrc  # or ~/.zshrc"

# ═══════════════════════════════════════════════════════════════════════════
# EMERGENCY COMMANDS
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🆘 EMERGENCY / TROUBLESHOOTING"
echo "────────────────────────────────────────────────────────────"

echo "▶ Reset app completely:"
echo "  flutter clean"
echo "  rm -rf build/"
echo "  rm -rf .dart_tool/"
echo "  flutter pub get"
echo "  flutter run"

echo ""
echo "▶ Kill all Flutter processes:"
echo "  killall flutter"
echo "  killall dart"

echo ""
echo "▶ Uninstall app from device:"
echo "  flutter uninstall"

echo ""
echo "▶ Reinstall app:"
echo "  flutter clean && flutter run"

echo ""
echo "▶ Clear pub cache:"
echo "  flutter pub cache repair"

echo ""
echo "▶ Check Flutter doctor:"
echo "  flutter doctor"

echo ""
echo "▶ Check Flutter version:"
echo "  flutter --version"

# ═══════════════════════════════════════════════════════════════════════════
# FIREBASE CLI COMMANDS
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "🔥 FIREBASE CLI COMMANDS"
echo "────────────────────────────────────────────────────────────"

echo "▶ List Firebase projects:"
echo "  firebase projects:list"

echo ""
echo "▶ Set active project:"
echo "  firebase use suggestion_box"

echo ""
echo "▶ Get project info:"
echo "  firebase use"

echo ""
echo "▶ Deploy everything:"
echo "  firebase deploy"

echo ""
echo "▶ Deploy only functions:"
echo "  firebase deploy --only functions"

echo ""
echo "▶ Deploy only Firestore:"
echo "  firebase deploy --only firestore"

echo ""
echo "▶ View logs:"
echo "  firebase functions:log"

echo ""
echo "▶ Clear Firebase cache:"
echo "  firebase use --unalias"

# ═══════════════════════════════════════════════════════════════════════════
# GIT COMMANDS FOR THIS PROJECT
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "📚 GIT COMMANDS"
echo "────────────────────────────────────────────────────────────"

echo "▶ Commit your changes:"
echo "  git add ."
echo "  git commit -m 'feat: add Firebase auth'"

echo ""
echo "▶ Push to repository:"
echo "  git push origin main"

echo ""
echo "▶ View commit history:"
echo "  git log --oneline"

echo ""
echo "▶ Check status:"
echo "  git status"

# ═══════════════════════════════════════════════════════════════════════════
# PERFORMANCE OPTIMIZATION
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "⚡ PERFORMANCE OPTIMIZATION"
echo "────────────────────────────────────────────────────────────"

echo "▶ Profile app performance:"
echo "  flutter run --profile"

echo ""
echo "▶ Release build (best performance):"
echo "  flutter run --release"

echo ""
echo "▶ Size analysis:"
echo "  flutter build apk --analyze-size"

echo ""
echo "▶ View APK contents:"
echo "  flutter build apk --analyze-size"

# ═══════════════════════════════════════════════════════════════════════════
# DOCUMENTATION
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "📖 DOCUMENTATION"
echo "────────────────────────────────────────────────────────────"

echo "▶ Read authentication guide:"
echo "  cat AUTHENTICATION_GUIDE.md"

echo ""
echo "▶ Read implementation summary:"
echo "  cat IMPLEMENTATION_SUMMARY.md"

echo ""
echo "▶ Read architecture:"
echo "  cat ARCHITECTURE.md"

echo ""
echo "▶ Read getting started:"
echo "  cat GETTING_STARTED.md"

echo ""
echo "▶ View quick reference:"
echo "  cat lib/AUTH_QUICK_REFERENCE.dart"

# ═══════════════════════════════════════════════════════════════════════════
# SUMMARY
# ═══════════════════════════════════════════════════════════════════════════

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                    QUICK START CHECKLIST                       ║"
echo "╚════════════════════════════════════════════════════════════════╝"

echo ""
echo "1. ✓ Run app:"
echo "   flutter run"

echo ""
echo "2. ✓ Test student signup"
echo "   • Tap 'Create account'"
echo "   • Fill form"
echo "   • Check email for verification"

echo ""
echo "3. ✓ Test admin login"
echo "   • Email: admin@rku.ac.in"
echo "   • Password: admin123"

echo ""
echo "4. ✓ Test Google Sign-In"
echo "   • Tap 'Continue with Google'"
echo "   • Select account"

echo ""
echo "5. ✓ Check Firebase Console"
echo "   • https://console.firebase.google.com"
echo "   • Verify users created"

echo ""
echo "✨ You're ready to go!"
echo ""
