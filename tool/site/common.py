# قوالب مشتركة لصفحات موقع «قطعة سيارتك»
IC = {
    'check': '<path d="M20 6 9 17l-5-5"/>',
    'plus': '<path d="M5 12h14M12 5v14"/>',
    'menu': '<path d="M4 6h16M4 12h16M4 18h16"/>',
    'send': '<path d="m22 2-7 20-4-9-9-4Z"/><path d="M22 2 11 13"/>',
    'tag': '<path d="M12.586 2.586A2 2 0 0 0 11.172 2H4a2 2 0 0 0-2 2v7.172a2 2 0 0 0 .586 1.414l8.704 8.704a2.426 2.426 0 0 0 3.42 0l6.58-6.58a2.426 2.426 0 0 0 0-3.42z"/><circle cx="7.5" cy="7.5" r="1"/>',
    'gavel': '<path d="m14 13-8.5 8.5a2.12 2.12 0 0 1-3-3L11 10"/><path d="m16 16 6-6"/><path d="m8 8 6-6"/><path d="m9 7 8 8"/><path d="m21 11-8-8"/>',
    'shield': '<path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>',
    'lock': '<rect width="18" height="11" x="3" y="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/>',
    'eyeoff': '<path d="M10.73 5.08A10.4 10.4 0 0 1 12 5c7 0 10 7 10 7a13.2 13.2 0 0 1-1.67 2.68"/><path d="M6.61 6.61A13.5 13.5 0 0 0 2 12s3 7 10 7a9.7 9.7 0 0 0 5.39-1.61"/><path d="m2 2 20 20"/><path d="M14.12 14.12a3 3 0 1 1-4.24-4.24"/>',
    'receipt': '<path d="M4 2v20l2-1 2 1 2-1 2 1 2-1 2 1 2-1 2 1V2l-2 1-2-1-2 1-2-1-2 1-2-1-2 1Z"/><path d="M16 8h-6a2 2 0 1 0 0 4h4a2 2 0 1 1 0 4H8"/><path d="M12 17.5v-11"/>',
    'badge': '<path d="M3.85 8.62a4 4 0 0 1 4.78-4.77 4 4 0 0 1 6.74 0 4 4 0 0 1 4.78 4.78 4 4 0 0 1 0 6.74 4 4 0 0 1-4.77 4.78 4 4 0 0 1-6.75 0 4 4 0 0 1-4.78-4.77 4 4 0 0 1 0-6.76Z"/><path d="m9 12 2 2 4-4"/>',
}
def ic(n, cls='ic'):
    return f'<svg class="{cls}" viewBox="0 0 24 24" aria-hidden="true">{IC[n]}</svg>'

APPLE = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M16.37 12.68c-.02-2.4 1.96-3.56 2.05-3.62-1.12-1.63-2.86-1.86-3.47-1.88-1.47-.15-2.88.87-3.63.87-.75 0-1.9-.85-3.13-.83-1.6.03-3.09.94-3.92 2.38-1.68 2.9-.43 7.19 1.2 9.55.8 1.15 1.74 2.44 2.97 2.4 1.2-.05 1.65-.77 3.1-.77 1.44 0 1.85.77 3.1.75 1.29-.03 2.1-1.17 2.88-2.33.91-1.33 1.28-2.62 1.3-2.69-.03-.01-2.48-.95-2.5-3.79ZM14 5.63c.66-.8 1.1-1.9.98-3.01-.95.04-2.1.63-2.78 1.43-.61.7-1.15 1.84-1 2.92 1.06.08 2.14-.54 2.8-1.34Z"/></svg>'
PLAY = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3.6 2.2c-.3.3-.4.7-.4 1.2v17.2c0 .5.1.9.4 1.2l.1.1 9.6-9.6v-.2L3.7 2.1l-.1.1Z"/><path d="m16.5 15.5-3.2-3.2v-.2l3.2-3.2.1.1 3.8 2.2c1.1.6 1.1 1.6 0 2.2l-3.8 2.1-.1-.0Z" opacity=".85"/><path d="m16.6 15.4-3.3-3.3-9.7 9.7c.4.4 1 .4 1.6.1l11.4-6.5" opacity=".7"/><path d="M16.6 8.8 5.2 2.3c-.6-.4-1.2-.3-1.6.1l9.7 9.7 3.3-3.3Z" opacity=".95"/></svg>'

def stores():
    return f'''<div class="stores">
      <a class="store soon" data-store="ios" href="#">{APPLE}<span><small>حمّله من</small><b>App Store</b></span><span class="soon-tag">قريباً</span></a>
      <a class="store soon" data-store="android" href="#">{PLAY}<span><small>احصل عليه من</small><b>Google Play</b></span><span class="soon-tag">قريباً</span></a>
    </div>'''

def head(title, desc, path=''):
    return f'''<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>{title}</title>
<meta name="description" content="{desc}">
<meta name="theme-color" content="#F6EEE3">
<meta http-equiv="Content-Security-Policy" content="default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src https://fonts.gstatic.com; img-src 'self' data: https:; connect-src https://qgexszdqqvgtxzqnxyek.supabase.co; object-src 'none'; base-uri 'self'; form-action 'none'">
<meta name="referrer" content="strict-origin-when-cross-origin">
<link rel="canonical" href="https://qitaatsayartak.com/{path}">
<meta property="og:type" content="website">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:locale" content="ar_SA">
<meta property="og:image" content="https://qitaatsayartak.com/img/og.png">
<link rel="icon" type="image/svg+xml" href="/img/symbol.svg">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Readex+Pro:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="/site.css?v=2">
</head>
<body>'''

def nav(home=False):
    p = '' if home else '/'
    return f'''<header class="nav" id="nav"><div class="wrap">
  <a class="logo" href="/" aria-label="قطعة سيارتك — الرئيسية"><img src="/img/logo.svg" alt="قطعة سيارتك"></a>
  <nav class="links" id="links">
    <a href="{p}#ways">كيف تلقى قطعتك</a>
    <a href="{p}#trust">ليش قطعة سيارتك</a>
    <a href="{p}#merchants">للتجار</a>
    <a href="{p}#plans">الباقات</a>
    <a href="{p}#faq">الأسئلة الشائعة</a>
    <a href="/support/">الدعم</a>
  </nav>
  <span class="sp"></span>
  <a class="btn" href="{p}#download">حمّل التطبيق</a>
  <button class="menu-btn" id="menuBtn" aria-label="القائمة">{ic('menu')}</button>
</div></header>'''

def footer():
    return f'''<footer><div class="wrap">
  <div class="cols">
    <div class="about"><img src="/img/logo.svg" alt="قطعة سيارتك"><p>سوق سعودي لقطع غيار السيارات، يربط أصحاب السيارات بالتجار والموردين المتخصصين في كل ماركة.</p></div>
    <div><h4>المنصة</h4><ul><li><a href="/#ways">كيف يشتغل</a></li><li><a href="/#merchants">للتجار والموردين</a></li><li><a href="/#plans">الباقات والعمولات</a></li><li><a href="/#faq">الأسئلة الشائعة</a></li></ul></div>
    <div><h4>السياسات</h4><ul><li><a href="/terms/">الشروط والأحكام</a></li><li><a href="/privacy/">سياسة الخصوصية</a></li><li><a href="/refund/">الإلغاء والاسترجاع</a></li><li><a href="/terms/#merchants">شروط التجار</a></li></ul></div>
    <div><h4>تواصل معنا</h4><ul><li><a href="/support/">مركز المساعدة</a></li><li><a data-mail href="mailto:support@qitaatsayartak.com"><span class="num" data-s="support_contact">support@qitaatsayartak.com</span></a></li><li>من داخل التطبيق: حسابي ← الدعم والمساعدة</li></ul></div>
  </div>
  <div class="bottom"><span>© <span class="num">2026</span> قطعة سيارتك — جميع الحقوق محفوظة</span><span>صُنع في المملكة العربية السعودية</span></div>
</div></footer>
<script src="/site.js?v=2" defer></script>
</body></html>'''

def doc_page(title, desc, path, kicker, updated, sections):
    toc = ''.join(f'<a href="#{sid}">{h}</a>' for sid, h, _ in sections)
    body = ''.join(f'<h2 id="{sid}">{h}</h2>{html}' for sid, h, html in sections)
    return head(f'{title} — قطعة سيارتك', desc, path) + nav() + f'''
<main>
  <div class="doc-hero"><div class="wrap"><span class="eyebrow">{kicker}</span><h1>{title}</h1><p>آخر تحديث: {updated}</p></div></div>
  <div class="wrap doc"><aside>{toc}</aside><article>{body}</article></div>
</main>''' + footer()
