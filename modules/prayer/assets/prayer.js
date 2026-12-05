// MSLM OS - prayer times. Offline, no dependencies. Astronomical calculation.
(function (root) {
  const R = Math.PI / 180, D = 180 / Math.PI;
  const sin = a => Math.sin(a * R), cos = a => Math.cos(a * R), tan = a => Math.tan(a * R);
  const asin = x => Math.asin(x) * D, acos = x => Math.acos(x) * D, atan = x => Math.atan(x) * D, atan2 = (y, x) => Math.atan2(y, x) * D;
  const fix = (a, b) => { a = a - b * Math.floor(a / b); return a < 0 ? a + b : a; };

  // Methods: fajr angle, isha angle (or minutes after maghrib)
  const METHODS = {
    egypt: { name: 'الهيئة المصرية العامة للمساحة', fajr: 19.5, isha: 17.5 },
    mwl:   { name: 'رابطة العالم الإسلامي', fajr: 18, isha: 17 },
    makkah:{ name: 'أم القرى', fajr: 18.5, ishaMin: 90 },
    karachi:{ name: 'كراتشي', fajr: 18, isha: 18 },
    isna:  { name: 'أمريكا الشمالية (ISNA)', fajr: 15, isha: 15 }
  };

  function sunPosition(jd) {
    const d = jd - 2451545.0;
    const g = fix(357.529 + 0.98560028 * d, 360);
    const q = fix(280.459 + 0.98564736 * d, 360);
    const L = fix(q + 1.915 * sin(g) + 0.020 * sin(2 * g), 360);
    const e = 23.439 - 0.00000036 * d;
    const RA = atan2(cos(e) * sin(L), cos(L)) / 15;
    return { decl: asin(sin(e) * sin(L)), eqt: q / 15 - fix(RA, 24) };
  }
  function julian(y, m, d) {
    if (m <= 2) { y -= 1; m += 12; }
    const A = Math.floor(y / 100), B = 2 - A + Math.floor(A / 4);
    return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + d + B - 1524.5;
  }

  // date: {y,m,d}; tz: hours offset incl. DST. Returns hours (float) per prayer.
  function compute(date, lat, lng, tz, opts) {
    opts = opts || {};
    const M = METHODS[opts.method || 'egypt'];
    const jd = julian(date.y, date.m, date.d) - lng / (15 * 24);
    const at = h => { const s = sunPosition(jd + h / 24); return s; };
    const noonT = h => 12 - at(h).eqt;
    const angleT = (angle, h, ccw) => {
      const s = at(h), t = (1 / 15) * acos((-sin(angle) - sin(s.decl) * sin(lat)) / (cos(s.decl) * cos(lat)));
      return noonT(h) + (ccw ? -t : t);
    };
    let t = { fajr: 5, sunrise: 6, dhuhr: 12, asr: 13, maghrib: 18, isha: 18 };
    for (let i = 0; i < 2; i++) {
      t.fajr = angleT(M.fajr, t.fajr, true);
      t.sunrise = angleT(0.833, t.sunrise, true);
      t.dhuhr = noonT(t.dhuhr);
      const s = at(t.asr), factor = opts.hanafi ? 2 : 1;
      const aa = atan(1 / (factor + tan(Math.abs(lat - s.decl))));
      const tt = (1 / 15) * acos((sin(aa) - sin(s.decl) * sin(lat)) / (cos(s.decl) * cos(lat)));
      t.asr = noonT(t.asr) + tt;
      t.maghrib = angleT(0.833, t.maghrib, false);
      t.isha = M.ishaMin ? t.maghrib + M.ishaMin / 60 : angleT(M.isha, t.isha, false);
    }
    // High latitudes or polar days: angle never reached -> night/7 rule; no sunrise/sunset -> no times
    if (isNaN(t.sunrise) || isNaN(t.maghrib)) { const o = {}; for (const k in t) o[k] = NaN; return o; }
    const night = fix(t.sunrise - t.maghrib, 24);
    if (isNaN(t.fajr)) t.fajr = t.sunrise - night / 7;
    if (isNaN(t.isha)) t.isha = t.maghrib + night / 7;
    const adj = tz - lng / 15, out = {};
    const offs = opts.offsets || {};
    for (const k in t) out[k] = fix(t[k] + adj + (offs[k] || 0) / 60, 24);
    return out;
  }

  function fmt(h, hour12) {
    if (isNaN(h)) return '--:--';
    let m = Math.round(h * 60), H = Math.floor(m / 60) % 24, mm = m % 60;
    if (!hour12) return String(H).padStart(2, '0') + ':' + String(mm).padStart(2, '0');
    const suf = H >= 12 ? 'م' : 'ص'; H = H % 12 || 12;
    return H + ':' + String(mm).padStart(2, '0') + ' ' + suf;
  }

  // No Cairo here: the one Cairo/default location lives in places.js (EG entry, capital first); the Prayer page reads it from there.
  const CITIES = [
    { ar: 'الإسكندرية', lat: 31.2001, lng: 29.9187 },
    { ar: 'الجيزة', lat: 30.0131, lng: 31.2089 }, { ar: 'المنصورة', lat: 31.0409, lng: 31.3785 },
    { ar: 'أسيوط', lat: 27.1809, lng: 31.1837 }, { ar: 'الأقصر', lat: 25.6872, lng: 32.6396 },
    { ar: 'أسوان', lat: 24.0889, lng: 32.8998 }, { ar: 'مكة المكرمة', lat: 21.4225, lng: 39.8262 },
    { ar: 'المدينة المنورة', lat: 24.4686, lng: 39.6142 }
  ];
  const NAMES = { fajr: 'الفجر', sunrise: 'الشروق', dhuhr: 'الظهر', asr: 'العصر', maghrib: 'المغرب', isha: 'العشاء' };
  const ORDER = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

  const api = { compute, fmt, METHODS, CITIES, NAMES, ORDER };
  if (typeof module !== 'undefined') module.exports = api; else root.Prayer = api;
})(this);
