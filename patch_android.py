import re
p = "android/app/src/main/AndroidManifest.xml"
s = open(p, encoding="utf8").read()
if "android.permission.INTERNET" not in s:
    s = s.replace("<application", '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
if "usesCleartextTraffic" not in s:
    s = s.replace("<application", '<application android:usesCleartextTraffic="true"', 1)
s = re.sub(r'android:label="[^"]*"', 'android:label="Bexos"', s, count=1)
open(p, "w", encoding="utf8").write(s)
print("Manifest patched")
