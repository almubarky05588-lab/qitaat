# ربط دومين Cloudflare بـ GitHub Pages + تحويل إيميل الدعم — يشتغل من GitHub Actions
# المتغيرات: CF_TOKEN, DOMAIN, FORWARD_TO, ALIAS (مثلاً support)
import json, os, sys, urllib.request

T, DOMAIN, FWD, ALIAS = os.environ['CF_TOKEN'], os.environ['DOMAIN'], os.environ.get('FORWARD_TO', ''), os.environ.get('ALIAS', 'support')
API = 'https://api.cloudflare.com/client/v4'

def cf(method, path, body=None, ok_fail=False):
    req = urllib.request.Request(API + path, method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={'Authorization': 'Bearer ' + T, 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req) as r: return json.load(r)
    except urllib.error.HTTPError as e:
        msg = e.read().decode()[:600]
        print(f'  ⚠ {method} {path} → {e.code}: {msg}')
        if not ok_fail: sys.exit(1)
        return {'success': False, 'result': None}

zone = cf('GET', f'/zones?name={DOMAIN}')['result']
if not zone: sys.exit(f'الدومين {DOMAIN} مو موجود في حساب Cloudflare لهذا التوكن')
Z, ACC = zone[0]['id'], zone[0]['account']['id']
print('zone', Z)

want = [('A', DOMAIN, ip) for ip in ('185.199.108.153', '185.199.109.153', '185.199.110.153', '185.199.111.153')] + [('CNAME', 'www.' + DOMAIN, 'almubarky05588-lab.github.io')]
recs = cf('GET', f'/zones/{Z}/dns_records?per_page=100')['result']
# احذف أي سجل يتعارض على @ أو www (ما عدا سجلات الإيميل MX/TXT)
for r in recs:
    if r['name'] in (DOMAIN, 'www.' + DOMAIN) and r['type'] in ('A', 'AAAA', 'CNAME') and (r['type'], r['name'], r['content']) not in want:
        print('  حذف سجل قديم', r['type'], r['name'], r['content']); cf('DELETE', f'/zones/{Z}/dns_records/{r["id"]}')
have = {(r['type'], r['name'], r['content']): r for r in recs}
for t, n, c in want:
    r = have.get((t, n, c))
    if r and not r['proxied']: print('  موجود', t, n, c); continue
    if r: cf('PATCH', f'/zones/{Z}/dns_records/{r["id"]}', {'proxied': False}); print('  تعديل لرمادي', t, n); continue
    cf('POST', f'/zones/{Z}/dns_records', {'type': t, 'name': n, 'content': c, 'proxied': False, 'ttl': 1}); print('  أضيف', t, n, c)

if FWD:
    print('Email Routing →', FWD)
    cf('POST', f'/zones/{Z}/email/routing/dns', {}, ok_fail=True)
    cf('POST', f'/zones/{Z}/email/routing/enable', {}, ok_fail=True)
    cf('POST', f'/accounts/{ACC}/email/routing/addresses', {'email': FWD}, ok_fail=True)
    rules = cf('GET', f'/zones/{Z}/email/routing/rules', ok_fail=True).get('result') or []
    addr = f'{ALIAS}@{DOMAIN}'
    if not any(any(m.get('value') == addr for m in r.get('matchers', [])) for r in rules):
        cf('POST', f'/zones/{Z}/email/routing/rules', {'name': addr, 'enabled': True, 'matchers': [{'type': 'literal', 'field': 'to', 'value': addr}],
                                                    'actions': [{'type': 'forward', 'value': [FWD]}]}, ok_fail=True)
    print(f'  {addr} → {FWD} (أكّد رسالة التفعيل اللي توصل {FWD} أول مرة)')
print('تم')
