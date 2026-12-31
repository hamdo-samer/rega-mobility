import json

def load_keys(f):
    with open(f, encoding='utf-8') as file:
        data = json.load(file)
        return set([k for k in data.keys() if not k.startswith('@')])

try:
    en = load_keys('lib/l10n/app_en.arb')
    ar = load_keys('lib/l10n/app_ar.arb')
    tr = load_keys('lib/l10n/app_tr.arb')

    print('Missing in AR:', en - ar)
    print('Missing in TR:', en - tr)
    print('Extra in AR:', ar - en)
    print('Extra in TR:', tr - en)
except Exception as e:
    print('Error:', e)
