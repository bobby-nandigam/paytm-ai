set -e
flutter build bundle --debug --no-pub --asset-dir=build/unit_test_assets
c=$HOME/flutter/bin/cache
e=$c/artifacts/engine/darwin-x64
$c/dart-sdk/bin/dartaotruntime $e/frontend_server_aot.dart.snapshot --sdk-root $c/artifacts/engine/common/flutter_patched_sdk/ --target=flutter --packages=.dart_tool/package_config.json --output-dill build/check.dill test/render.dart >build/compile.log || { head -20 build/compile.log; exit 1; }
$e/flutter_tester --disable-vm-service --non-interactive --use-test-fonts --flutter-assets-dir=$PWD/build/unit_test_assets $PWD/build/check.dill
