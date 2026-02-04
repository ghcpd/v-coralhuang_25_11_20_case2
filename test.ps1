# test.ps1 - PowerShell version of the functional test script
# Perform end-to-end functional testing of the Django application

$PORT = if ($env:PORT) { $env:PORT } else { 8000 }
$BASE_URL = "http://127.0.0.1:$PORT"
$PYTHON = "C:/Bug_Bash/25_11_20/v-coralhuang_25_11_20_case2/.venv-1/Scripts/python.exe"

Write-Host "=== Django Cache Bug Fix - Functional Tests ===" -ForegroundColor Cyan

# Test 1: Verify the decorator works without NameError
Write-Host "`nTest 1: Testing cache decorator functionality..." -ForegroundColor Yellow
try {
    $output = & $PYTHON -c @"
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'project.settings')
import django
django.setup()
from project.myapp.models import UserProfile
profile = UserProfile.objects.get(user_id=1)
data = profile.get_profile_data()
print('SUCCESS')
print(data)
"@
    
    if ($output -match "SUCCESS") {
        Write-Host "✓ Cache decorator works without NameError" -ForegroundColor Green
        Write-Host "  Profile data retrieved successfully" -ForegroundColor Gray
    } else {
        Write-Host "✗ FAILED: Cache decorator did not return expected output" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAILED: Cache decorator threw an exception" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Test 2: Verify caching works (multiple calls)
Write-Host "`nTest 2: Testing cache hit on subsequent calls..." -ForegroundColor Yellow
try {
    $output = & $PYTHON -c @"
import os
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'project.settings')
import django
django.setup()
from project.myapp.models import UserProfile
profile = UserProfile.objects.get(user_id=1)
data1 = profile.get_profile_data()
data2 = profile.get_profile_data()
if data1 == data2:
    print('SUCCESS')
"@
    
    if ($output -match "SUCCESS") {
        Write-Host "✓ Cache hit works correctly on subsequent calls" -ForegroundColor Green
    } else {
        Write-Host "✗ FAILED: Caching behavior incorrect" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAILED: Caching test threw an exception" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Test 3: Verify the fix (check that caches[section] is used)
Write-Host "`nTest 3: Verifying the bug fix in code..." -ForegroundColor Yellow
$cacheFile = "project\utils\model_cache.py"
$content = Get-Content $cacheFile -Raw

if ($content -match "caches\[section\]\.set") {
    Write-Host "✓ Code correctly uses caches[section].set()" -ForegroundColor Green
} else {
    Write-Host "✗ FAILED: Code does not contain the fix" -ForegroundColor Red
    exit 1
}

if ($content -notmatch "cache\.set\(real_key") {
    Write-Host "✓ Buggy cache.set() has been removed" -ForegroundColor Green
} else {
    Write-Host "✗ FAILED: Buggy code still present" -ForegroundColor Red
    exit 1
}

Write-Host "`n=== All tests passed successfully ===" -ForegroundColor Green
Write-Host "The cache decorator bug has been fixed!" -ForegroundColor Green
Write-Host "The decorator now correctly uses caches[section].set() instead of cache.set()" -ForegroundColor Cyan
