$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
npm install
if (-not (Test-Path 'android')) { npx cap add android }
npx cap sync android
$manifest = 'android/app/src/main/AndroidManifest.xml'
if (Test-Path $manifest) {
  $s = Get-Content $manifest -Raw
  foreach ($perm in @('android.permission.POST_NOTIFICATIONS','android.permission.RECEIVE_BOOT_COMPLETED')) {
    if ($s -notmatch [regex]::Escape($perm)) {
      $s = $s -replace '<application', "<uses-permission android:name=`"$perm`" />`r`n    <application"
    }
  }
  Set-Content -Path $manifest -Value $s -Encoding UTF8
}
Copy-Item 'android-icons/*' 'android/app/src/main/res/' -Recurse -Force
Write-Host 'Android project prepared. Open the android folder in Android Studio.'
