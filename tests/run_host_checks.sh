#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p host-testclasses
javac -d host-testclasses tests/JavaSyntaxCheck.java
java -cp host-testclasses vn.lakeside.mvstudio.tests.JavaSyntaxCheck $(find app/src/main/java -name '*.java' | sort)
javac -d host-testclasses app/src/main/java/vn/lakeside/mvstudio/core/*.java tests/CoreTests.java tests/FastCycleTests.java tests/ReadbackVerifierTests.java tests/CropGeometryTests.java tests/PairSelectionTests.java tests/SourceManagementTests.java tests/NavigationButtonTests.java tests/ToolbarBackDispatchTests.java
java -cp host-testclasses vn.lakeside.mvstudio.tests.CoreTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.FastCycleTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.ReadbackVerifierTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.CropGeometryTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.PairSelectionTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.SourceManagementTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.NavigationButtonTests
java -cp host-testclasses vn.lakeside.mvstudio.tests.ToolbarBackDispatchTests
echo "LƯU Ý: đây chỉ là kiểm tra cú pháp/lõi Java ở máy host, chưa build APK."
