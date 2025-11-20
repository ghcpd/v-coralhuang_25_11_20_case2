import urllib.request
import sys

try:
    resp = urllib.request.urlopen('http://127.0.0.1:8000/profile/1/', timeout=5)
    body = resp.read().decode()
    code = resp.getcode()
    print('Status:', code)
    print('Body:', body)
    if code != 200:
        sys.exit(2)
except Exception as e:
    print('Request failed:', e)
    sys.exit(3)
