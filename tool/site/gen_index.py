import sys
sys.path.insert(0, '/home/claude/sitegen')
from common import *

BRANDS = [('تويوتا', 'Toyota'), ('لكزس', 'Lexus'), ('هيونداي', 'Hyundai'), ('نيسان', 'Nissan'), ('جي إم سي', 'GMC'), ('شيفروليه', 'Chevrolet'), ('فورد', 'Ford'), ('كيا', 'Kia'),
          ('هوندا', 'Honda'), ('مرسيدس', 'Mercedes-Benz'), ('بي إم دبليو', 'BMW'), ('ميتسوبيشي', 'Mitsubishi'), ('مازدا', 'Mazda'), ('جيب', 'Jeep'), ('دودج', 'Dodge'), ('لاند روفر', 'Land Rover'),
          ('أودي', 'Audi'), ('إنفينيتي', 'Infiniti'), ('جينيسيس', 'Genesis'), ('شانجان', 'Changan'), ('جيلي', 'Geely'), ('إم جي', 'MG')]
br = ''.join(f'<span>{a} <i>{l}</i></span>' for a, l in BRANDS)

def li(t, soon=False):
    return f'<li class="{"soon" if soon else ""}">{ic("check")}<span>{t}{" <small>قريباً</small>" if soon else ""}</span></li>'

Y = f'<span class="yes">{ic("check")}</span>'
N = '<span class="no">—</span>'

FAQ = [
    ('هل التطبيق مجاني للمشترين؟', 'نعم، التحميل والتسجيل وطلب القطع واستقبال العروض كلها مجانية للمشتري. تدفع فقط قيمة القطعة اللي تختارها مع الشحن والضريبة.'),
    ('كيف تضمنون حقي كمشتري؟', 'تدفع داخل التطبيق ومبلغك ما يوصل التاجر مباشرة؛ يبقى محفوظ لفترة ضمان بعد الشحن (<span class="num" data-s="payout_business_days">7</span> أيام عمل). لو وصلتك قطعة غير مطابقة تفتح طلب دعم من التطبيق خلال هذي الفترة ونراجعه.'),
    ('من هم التجار في التطبيق؟', 'محلات قطع غيار وموردين داخل المملكة، والموثّق منهم راجعنا سجله التجاري ومستنداته وتظهر جنب اسمه شارة التوثيق.'),
    ('كم يستغرق وصول العروض؟', 'طلبك يوصل مباشرة للتجار المتخصصين في ماركة سيارتك، وأغلب العروض توصل خلال ساعات. يبقى الطلب مفتوح لاستقبال العروض لمدة <span class="num" data-s="request_hours">48</span> ساعة.'),
    ('وش هو السوم؟', 'بعض القطع يعرضها التاجر بسعر مبدئي، والمشترين يسومون عليها لين ينتهي الوقت، وأعلى سومة تفوز بالقطعة.'),
    ('ليش ما أقدر أرسل رقمي في المحادثة؟', 'لحمايتك من الاحتيال؛ التطبيق يحجب الأرقام والروابط في المحادثات عشان يتم البيع والدفع داخل التطبيق ويبقى حقك محفوظ.'),
    ('كيف أسجّل متجري؟', 'حمّل التطبيق واختر «تاجر / مورد»، أكمل بيانات محلك والماركات اللي تبيع قطعها، وارفع السجل التجاري للتوثيق. ولو عندك حساب مشتري تقدر تحوّله لتاجر من صفحة حسابك.'),
    ('متى توصلني أرباحي كتاجر؟', 'بعد شحن الطلب تبدأ فترة الضمان (<span class="num" data-s="payout_business_days">7</span> أيام عمل)، بعدها يصير المبلغ متاح ويتحوّل لحسابك البنكي بعد خصم عمولة باقتك وضريبتها.'),
    ('هل أقدر أغيّر باقتي أو ألغيها؟', 'نعم، تقدر ترقّي أو ترجع للباقة المجانية بأي وقت من صفحة الباقات في التطبيق.'),
]
faq = ''.join(f'<details><summary>{q}{ic("plus")}</summary><p>{a}</p></details>' for q, a in FAQ)

html = head('قطعة سيارتك — سوق قطع غيار السيارات في السعودية',
            'اطلب قطعة سيارتك وتوصلك عروض من تجار متخصصين في ماركتك، أو اشترِ قطع جاهزة وادخل السوم. دفع آمن داخل التطبيق وتجار موثّقين.') + nav(True) + f'''
<main>
<section class="hero"><div class="wrap">
  <div>
    <span class="eyebrow">سوق قطع غيار السيارات في السعودية</span>
    <h1>قطعة سيارتك<br><em>توصلك</em> من المختص</h1>
    <p class="lead">اكتب القطعة اللي تدوّر عليها، وتوصلك عروض من تجار متخصصين في ماركة سيارتك. أو تصفّح القطع الجاهزة وادخل السوم. والدفع داخل التطبيق ومبلغك محفوظ لين توصلك القطعة.</p>
    <div id="download">{stores()}</div>
    <div class="hero-note"><span>{ic("check")}تجار موثّقين بسجل تجاري</span><span>{ic("check")}دفع محمي داخل التطبيق</span><span>{ic("check")}فاتورة لكل طلب</span></div>
  </div>
  <div class="phones" aria-hidden="true">
    <div class="phone b"><img src="/img/3-part.webp" alt="" loading="eager" width="516" height="1118"></div>
    <div class="phone a"><img src="/img/1-home.webp" alt="" loading="eager" width="516" height="1118"></div>
  </div>
</div>
<div class="brands" aria-label="ماركات السيارات"><div class="track">{br}{br}</div></div>
</section>

<section id="ways"><div class="wrap">
  <div class="sec-hd reveal"><span class="k">ثلاث طرق</span><h2>دوّر على قطعتك بالطريقة اللي تناسبك</h2><p>سواء تعرف القطعة بالضبط أو تبي التجار يعرضون عليك، كل شي في مكان واحد.</p></div>
  <div class="ways">
    <div class="way dark reveal"><span class="badge">{ic("send")}</span><div class="n">الأكثر استخداماً</div><h3>اطلب من الموردين</h3><p>حدّد سيارتك والقطع اللي تحتاجها، وطلبك يوصل فقط للتجار المتخصصين في ماركتك. قارن العروض بالسعر والحالة والضمان واختار الأنسب.</p></div>
    <div class="way reveal"><span class="badge">{ic("tag")}</span><div class="n">جاهزة للشراء</div><h3>اشترِ جاهز</h3><p>قطع معروضة بسعر ثابت من تجار في مدن المملكة، مع السيارات المتوافقة لكل قطعة وصور حقيقية. فلتر بالماركة والموديل والسنة والحالة والمدينة.</p></div>
    <div class="way reveal"><span class="badge">{ic("gavel")}</span><div class="n">أفضل سعر</div><h3>ادخل السوم</h3><p>قطع يعرضها التجار بسعر مبدئي وتسوم عليها مع غيرك لين ينتهي الوقت. أعلى سومة تفوز بالقطعة.</p></div>
  </div>
</div></section>

<section class="steps-sec" id="how"><div class="wrap steps">
  <div>
    <div class="sec-hd reveal"><span class="k">كيف يشتغل</span><h2>من الطلب لين الاستلام</h2></div>
    <div class="step reveal"><span class="d num">1</span><div><h3>حدّد سيارتك والقطعة</h3><p>الماركة والموديل والسنة، ورقم الهيكل لو تبي دقة أكثر. أضف كم قطعة تبي في نفس الطلب مع صورها.</p></div></div>
    <div class="step reveal"><span class="d num">2</span><div><h3>توصلك العروض</h3><p>التجار المختصين يرسلون عروضهم بالسعر والحالة (أصلي، تجاري، مستعمل) ومدة التوصيل والضمان.</p></div></div>
    <div class="step reveal"><span class="d num">3</span><div><h3>ادفع داخل التطبيق</h3><p>اقبل العرض اللي يعجبك وادفع بأمان. مبلغك محفوظ عندنا وما يوصل التاجر إلا بعد فترة الضمان.</p></div></div>
    <div class="step reveal"><span class="d num">4</span><div><h3>تابع واستلم</h3><p>التاجر يوثّق القطعة بالصور قبل الشحن، وتتابع شحنتك برقم التتبع، وتوصلك فاتورتك داخل التطبيق.</p></div></div>
  </div>
  <div class="shot-pair reveal" aria-hidden="true">
    <div class="phone"><img src="/img/4-request.webp" alt="" loading="lazy" width="516" height="1118"></div>
    <div class="phone"><img src="/img/2-search.webp" alt="" loading="lazy" width="516" height="1118"></div>
  </div>
</div></section>

<section id="trust"><div class="wrap">
  <div class="sec-hd reveal"><span class="k">ليش قطعة سيارتك</span><h2>تشتري وأنت مرتاح</h2><p>بنينا التطبيق عشان يختصر عليك الدوران بين المحلات، ويحفظ حقك في كل خطوة.</p></div>
  <div class="trust">
    <div class="t reveal"><span class="badge">{ic("lock")}</span><h3>مبلغك محفوظ</h3><p>الدفع داخل التطبيق، والمبلغ ما يتحوّل للتاجر إلا بعد الشحن وانتهاء فترة الضمان.</p></div>
    <div class="t reveal"><span class="badge">{ic("badge")}</span><h3>تجار موثّقين</h3><p>نراجع السجل التجاري والرقم الضريبي لكل تاجر قبل ما تظهر شارة التوثيق جنب اسمه.</p></div>
    <div class="t reveal"><span class="badge">{ic("eyeoff")}</span><h3>خصوصيتك محمية</h3><p>رقمك ما يظهر للتاجر، والتطبيق يحجب الأرقام والروابط في المحادثات لحمايتك من الاحتيال.</p></div>
    <div class="t reveal"><span class="badge">{ic("receipt")}</span><h3>فاتورة لكل طلب</h3><p>كل عملية شراء لها فاتورة واضحة فيها سعر القطعة والشحن والضريبة.</p></div>
  </div>
</div></section>

<section id="merchants" style="padding-top:20px"><div class="wrap">
  <div class="merchant reveal">
    <div>
      <div class="sec-hd" style="margin-bottom:26px"><span class="k">للتجار والموردين</span><h2>عندك محل قطع غيار؟ خلّ الطلبات تجيك</h2><p>بدل ما تنتظر الزبون يدخل المحل، توصلك طلبات العملاء اللي يدوّرون على قطع ماركاتك في نفس اللحظة.</p></div>
      <ul class="checks">
        <li>{ic("check")}<span>طلبات العملاء المطابقة لماركاتك وأصناف قطعك توصلك أول بأول</span></li>
        <li>{ic("check")}<span>اعرض مخزونك بسعر ثابت أو على السوم، مع السيارات المتوافقة لكل قطعة</span></li>
        <li>{ic("check")}<span>عروض أسعار سريعة بقوالب جاهزة، ومحادثة مباشرة مع العميل</span></li>
        <li>{ic("check")}<span>أرباحك تتحوّل لحسابك البنكي بعد خصم العمولة فقط، بدون رسوم خفية</span></li>
        <li>{ic("check")}<span>لوحة متجر فيها مبيعاتك وأرباحك ونسبة قبول عروضك</span></li>
      </ul>
      <a class="btn light" href="#plans">شوف الباقات</a>
    </div>
    <div class="phone" aria-hidden="true"><img src="/img/6-merchant.webp" alt="" loading="lazy" width="516" height="1118"></div>
  </div>
</div></section>

<section id="plans"><div class="wrap">
  <div class="sec-hd center reveal"><span class="k">الباقات والعمولات</span><h2>ابدأ مجاناً، وكبّر باقتك لما يكبر شغلك</h2><p>التطبيق مجاني دائماً للمشترين. الباقات للتجار، والعمولة تُحسب على قيمة القطعة المباعة فقط.</p></div>
  <div class="plans">
    <div class="plan reveal">
      <h3>لولو المجانية</h3><div class="desc">للبداية وتجربة البيع</div>
      <div class="price"><b class="num" data-s="price_free">0</b><span>ريال / شهرياً</span></div>
      <span class="comm">عمولة <span class="num" data-s="commission_free">4.5</span>٪ على المبيعات</span>
      <ul>{li('<span class="num" data-s="free_listings_per_day">5</span> إعلانات قطع يومياً')}{li('<span class="num" data-s="free_requests_per_month">50</span> طلب مطابق من العملاء شهرياً')}{li('المحادثات والإشعارات والفواتير')}{li('شارة التوثيق بعد اعتماد المستندات')}{li('ملخص مبيعات أساسي')}</ul>
      <a class="btn ghost" href="#download">ابدأ مجاناً</a>
    </div>
    <div class="plan hl reveal">
      <h3>لولو برو</h3><div class="desc">للمحلات النشطة</div>
      <div class="price"><b class="num" data-s="price_pro">99</b><span>ريال / شهرياً</span></div>
      <span class="comm">عمولة <span class="num" data-s="commission_pro">4</span>٪ فقط</span>
      <ul>{li('إعلانات قطع بلا حدود')}{li('طلبات العملاء المطابقة بلا حدود')}{li('تمييز <span class="num" data-s="boost_quota_pro">5</span> إعلانات شهرياً في أعلى القائمة مع جدولة الوقت')}{li('قوالب الرد وعرض السعر')}{li('تنبيه انخفاض المخزون')}{li('تقارير المشاهدات والعروض والمبيعات')}</ul>
      <a class="btn" href="#download">اشترك في برو</a>
    </div>
    <div class="plan reveal">
      <h3>لولو برو ماكس</h3><div class="desc">للموردين والمستودعات الكبيرة</div>
      <div class="price"><b class="num" data-s="price_pro_max">199</b><span>ريال / شهرياً</span></div>
      <span class="comm">عمولة <span class="num" data-s="commission_pro_max">2</span>٪ فقط</span>
      <ul>{li('كل مزايا لولو برو')}{li('تمييز <span class="num" data-s="boost_quota_pro_max">10</span> إعلانات شهرياً مع الجدولة')}{li('أولوية في طلبات العملاء حسب تخصصك')}{li('موقع الصنف داخل المخزن (رف / مستودع)')}{li('دعم بأولوية استجابة')}{li('استيراد وتحديث المخزون من Excel', True)}{li('حسابات موظفين بصلاحيات', True)}{li('اتجاهات الطلب وتقارير مع تصدير', True)}</ul>
      <a class="btn ghost" href="#download">اشترك في برو ماكس</a>
    </div>
  </div>
  <div class="compare reveal"><table>
    <thead><tr><th>المقارنة</th><th>المجانية</th><th>برو</th><th>برو ماكس</th></tr></thead>
    <tbody>
      <tr><td>الاشتراك الشهري</td><td><span class="num" data-s="price_free">0</span> ر.س</td><td><span class="num" data-s="price_pro">99</span> ر.س</td><td><span class="num" data-s="price_pro_max">199</span> ر.س</td></tr>
      <tr><td>العمولة على المبيعات</td><td><span class="num" data-s="commission_free">4.5</span>٪</td><td><span class="num" data-s="commission_pro">4</span>٪</td><td><span class="num" data-s="commission_pro_max">2</span>٪</td></tr>
      <tr><td>إعلانات القطع</td><td><span class="num" data-s="free_listings_per_day">5</span> يومياً</td><td>بلا حدود</td><td>بلا حدود</td></tr>
      <tr><td>طلبات العملاء المطابقة</td><td><span class="num" data-s="free_requests_per_month">50</span> شهرياً</td><td>بلا حدود</td><td>بلا حدود + أولوية</td></tr>
      <tr><td>تمييز الإعلانات</td><td>{N}</td><td><span class="num" data-s="boost_quota_pro">5</span> شهرياً</td><td><span class="num" data-s="boost_quota_pro_max">10</span> شهرياً</td></tr>
      <tr><td>قوالب الرد وعروض الأسعار</td><td>{N}</td><td>{Y}</td><td>{Y}</td></tr>
      <tr><td>تقارير المبيعات والمشاهدات</td><td>أساسي</td><td>{Y}</td><td>{Y}</td></tr>
      <tr><td>مواقع الأصناف في المخزن</td><td>{N}</td><td>{N}</td><td>{Y}</td></tr>
      <tr><td>دعم بأولوية</td><td>{N}</td><td>{N}</td><td>{Y}</td></tr>
    </tbody></table></div>
  <p class="plans-note">الأسعار بالريال السعودي. تُضاف ضريبة القيمة المضافة على العمولة حسب النظام. تقدر تغيّر باقتك أو تلغيها بأي وقت. <a href="/terms/#merchants" style="color:var(--pri)">شروط التجار</a></p>
</div></section>

<section id="faq" style="background:var(--bg2)"><div class="wrap">
  <div class="sec-hd center reveal"><span class="k">الأسئلة الشائعة</span><h2>عندك سؤال؟</h2></div>
  <div class="faq">{faq}</div>
</div></section>

<section><div class="wrap">
  <div class="cta reveal"><img class="mark" src="/img/symbol.svg" alt=""><h2>جاهز تلقى قطعتك؟</h2><p>حمّل التطبيق واطلب قطعتك الحين. وإذا عندك محل قطع غيار، سجّل متجرك وابدأ تستقبل الطلبات اليوم.</p>{stores()}</div>
</div></section>
</main>''' + footer()

open('/home/claude/ghp/index.html', 'w').write(html)
print('ok', len(html))
