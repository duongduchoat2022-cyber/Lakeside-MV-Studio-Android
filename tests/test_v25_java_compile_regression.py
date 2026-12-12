#!/usr/bin/env python3
"""Regression test for Android V2.5.1 javac lambda variable-shadowing build failure.

The host syntax-only parser does not detect duplicate local variables.
This test extracts the real lambda parameter names from MainActivity.java
and compiles a minimal Java method with the same surrounding `v` variable.
"""
import pathlib
import re
import subprocess
import tempfile

project = pathlib.Path(__file__).resolve().parents[1]
main = (project / "app/src/main/java/vn/lakeside/mvstudio/MainActivity.java").read_text(encoding="utf-8")
assert "private void clipDialog(Clip c){" in main
body = main.split("private void clipDialog(Clip c){", 1)[1].split("\n    private ",1)[0]
assert re.search(r"Button\s+h=btn\([^\n]*\),v=btn\(", body), (
    "The existing `v` button variable was changed; revisit this regression test."
)
match = re.search(
    r"field\.setOnFocusChangeListener\(\(\s*([A-Za-z_$][\w$]*)\s*,\s*"
    r"([A-Za-z_$][\w$]*)\s*\)\s*->", body
)
assert match, "Expected focus-change listener not found"
focused_view, has_focus = match.groups()
example = f"""    public class LogoKeyboardCompileRegression {{
  interface FocusListener {{ void onFocusChanged(Object view, boolean focused); }}
  static void listen(FocusListener listener) {{}}
  void clipDialog() {{
    Object v = null; // matches the 9:16 Button v in the real method
    listen(({focused_view},{has_focus})->{{ }});
  }}
}}
"""
with tempfile.TemporaryDirectory() as temporary:
    java = pathlib.Path(temporary) / "LogoKeyboardCompileRegression.java"
    java.write_text(example, encoding="utf-8")
    result = subprocess.run(
        ["javac", "-encoding", "UTF-8", str(java)],
        capture_output=True, text=True, timeout=20
    )
    assert result.returncode == 0, (
        "Compilation failed due to lambda variable collision: "
        + result.stdout + result.stderr
    )
# Negative control: the original V2.5 lambda parameter must be rejected by javac.
with tempfile.TemporaryDirectory() as temporary:
    java = pathlib.Path(temporary) / "LogoKeyboardCompileRegression.java"
    java.write_text(example.replace(f"listen(({focused_view},{has_focus})->",
                                    f"listen((v,{has_focus})->"),encoding="utf-8")
    bad = subprocess.run(["javac", "-encoding", "UTF-8", str(java)],
                         capture_output=True,text=True,timeout=20)
    assert bad.returncode != 0 and "already defined" in bad.stderr, (
        "The regression must detect the original duplicate lambda variable v."
    )
print("PASS: V2.5.1 focus lambda compiles, original V2.5 lambda fails as expected")
