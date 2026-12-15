flutter clean &&
flutter pub get &&

xcodebuild -resolvePackageDependencies -workspace ios/Runner.xcworkspace -scheme Runner &&
xcodebuild -resolvePackageDependencies -project ios/Runner.xcodeproj -scheme Runner &&

flutter build ipa --release --obfuscate --split-debug-info="build/obfuscation-debug-symbols/ios" &&

rm -f "installers/ios/Attendance Tracker for Zoom.ipa" &&
mkdir -p "installers/ios/" &&

cp -R "build/ios/ipa/zoom_tracker.ipa" "installers/ios/Attendance Tracker for Zoom.ipa" &&

open "installers/ios/";
