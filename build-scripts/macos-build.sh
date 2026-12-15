flutter clean &&
flutter pub get &&

xcodebuild -resolvePackageDependencies -workspace macos/Runner.xcworkspace -scheme Runner &&
xcodebuild -resolvePackageDependencies -project macos/Runner.xcodeproj -scheme Runner &&

rm -rf "installers/dmg_creator/Attendance Tracker for Zoom.app" &&

flutter build macos --release --obfuscate --split-debug-info="build/obfuscation-debug-symbols/macos";

cp -r "build/macos/Build/Products/Release/Attendance Tracker for Zoom.app/" "installers/dmg_creator/Attendance Tracker for Zoom.app" &&

open "installers/dmg_creator/";
