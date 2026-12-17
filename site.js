// موقع قطعة سيارتك — القيم (الأسعار والعمولات وروابط المتاجر) تُقرأ مباشرة من إعدادات لوحة الإدارة
(function () {
  const SB = 'https://qgexszdqqvgtxzqnxyek.supabase.co';
  const KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFnZXhzemRxcXZndHh6cW54eWVrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTQ1MDY3MzIsImV4cCI6MjExMDA4MjczMn0.GhoH9VutUFXCqaiOv0Wz-P5rsPzYOwg0yUoTj4c5UuA';
  const nav = document.getElementById('nav');
  const onScroll = () => nav && nav.classList.toggle('scrolled', scrollY > 8);
  addEventListener('scroll', onScroll, { passive: true }); onScroll();
  const mb = document.getElementById('menuBtn');
  if (mb) mb.onclick = () => nav.classList.toggle('open');
  document.querySelectorAll('#links a').forEach((a) => a.addEventListener('click', () => nav.classList.remove('open')));

  // ظهور تدريجي
  const io = 'IntersectionObserver' in window ? new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } }), { threshold: 0.12 }) : null;
  document.querySelectorAll('.reveal').forEach((el) => (io ? io.observe(el) : el.classList.add('in')));

  const fmt = (v) => { const n = Number(v); return Number.isFinite(n) ? String(+n.toFixed(2)) : String(v); };
  fetch(`${SB}/rest/v1/app_settings?select=key,value`, { headers: { apikey: KEY, Authorization: 'Bearer ' + KEY } })
    .then((r) => (r.ok ? r.json() : []))
    .then((rows) => {
      const S = {}; rows.forEach((r) => (S[r.key] = r.value));
      if (S.plan_prices) { S.price_free = S.plan_prices.free; S.price_pro = S.plan_prices.pro; S.price_pro_max = S.plan_prices.pro_max; }
      document.querySelectorAll('[data-s]').forEach((el) => {
        const v = S[el.dataset.s];
        if (v === undefined || v === null || typeof v === 'object') return;
        el.textContent = typeof v === 'number' ? fmt(v) : v;
      });
      if (typeof S.support_contact === 'string' && S.support_contact.includes('@')) document.querySelectorAll('[data-mail]').forEach((a) => (a.href = 'mailto:' + S.support_contact));
      const links = { ios: S.app_store_url, android: S.play_store_url };
      document.querySelectorAll('[data-store]').forEach((a) => {
        const u = links[a.dataset.store];
        if (typeof u === 'string' && /^https?:/.test(u)) { a.href = u; a.target = '_blank'; a.rel = 'noopener'; a.classList.remove('soon'); const t = a.querySelector('.soon-tag'); if (t) t.remove(); }
      });
    })
    .catch(() => {});
  document.querySelectorAll('.store.soon').forEach((a) => a.addEventListener('click', (e) => { if (a.classList.contains('soon')) e.preventDefault(); }));
})();
