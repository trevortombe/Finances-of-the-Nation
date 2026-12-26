/* =============================================================================
   model.js -- measures for the Quarterly Government Finances Explorer
   -----------------------------------------------------------------------------
   The data (data.js, written by build.R) hold:
     v[gov][item]  revenue, expenditure or balance in millions of dollars,
                   seasonally adjusted at annual rates (SAAR), exactly as in
                   ../qtr_revexp_data.csv ("Millions (Nominal $)"). Packed as
                   {s: index of the first quarter, d: [values]}.
     m.gdp         Canada's nominal GDP, $ millions, SAAR
     m.pop         Canada's population (persons)
     m.defl        price factor that turns nominal into real dollars
                   (= CPI in the base month / CPI in the quarter)
   build.R recovers m.gdp, m.pop and m.defl from the CSV's own normalised
   columns, so every quarterly value here matches the CSV.

   Quarters are numbered from 0 = the first quarter in the data (q0 in
   data.js is that quarter's calendar year * 4 + quarter - 1).

   Units, for a set of quarters Q (one quarter, a calendar or fiscal year, or
   the four quarters of a moving average), with x the nominal value:
     nom   billions of dollars           mean(x) / 1000
     real  billions of base-month $      mean(x * defl) / 1000
     pc    dollars per person            mean(x) * 1e6 / mean(pop)
     rpc   base-month dollars per person mean(x * defl) * 1e6 / mean(pop)
     gdp   per cent of GDP               mean(x) / mean(gdp) * 100
   Because values are at annual rates, the mean of a year's four quarters is
   that year's total. With one quarter these are exactly the CSV's columns.
   A set with any missing quarter gives null.

   validate.R checks every quarterly value against the CSV and recomputes the
   calendar- and fiscal-year values in R.
   ============================================================================= */
(function (root) {
  'use strict';

  var UNITS = ['nom', 'real', 'pc', 'rpc', 'gdp'];

  // Value of a packed series {s, d} at quarter i; null if not available
  function at(s, i) {
    if (!s) return null;
    var k = i - s.s;
    if (k < 0 || k >= s.d.length) return null;
    var x = s.d[k];
    return x === null || x === undefined ? null : x;
  }
  function series(D, g, k) { return D.v[g] ? D.v[g][k] || null : null; }
  function has(D, g, k) { return !!series(D, g, k); }

  // Nominal value ($ millions, SAAR) in quarter i
  function nominal(D, g, k, i) { return at(series(D, g, k), i); }

  // Value of government g, item k, over quarters qs (array of quarter indices), in unit u
  function value(D, g, k, u, qs) {
    var s = series(D, g, k);
    if (!s || !qs || !qs.length) return null;
    var n = qs.length, sx = 0, sr = 0, sp = 0, sg = 0;
    for (var j = 0; j < n; j++) {
      var i = qs[j], x = at(s, i);
      if (x === null || i < 0 || i >= D.nq) return null;
      sx += x; sr += x * D.m.defl[i]; sp += D.m.pop[i]; sg += D.m.gdp[i];
    }
    switch (u) {
      case 'nom':  return sx / n / 1000;
      case 'real': return sr / n / 1000;
      case 'pc':   return sx * 1e6 / sp;
      case 'rpc':  return sr * 1e6 / sp;
      case 'gdp':  return sx / sg * 100;
    }
    return null;
  }

  // Calendar quarter helpers
  function qYear(D, i) { return Math.floor((D.q0 + i) / 4); }
  function qNum(D, i) { return (D.q0 + i) % 4 + 1; }
  function qLabel(D, i) { return qYear(D, i) + ' Q' + qNum(D, i); }
  function qIndex(D, year, q) { return year * 4 + (q - 1) - D.q0; }
  function fyLabel(y) { var e = (y + 1) % 100; return y + '/' + (e < 10 ? '0' : '') + e; }

  // Periods at each frequency. Each period: {id, label, year, qs: [quarter indices]}.
  //   q   quarters; id = quarter index
  //   cy  calendar years with four quarters in the data; id = year
  //   fy  fiscal years April to March with four quarters in the data; id = the year it starts
  var pcache = {};
  function periods(D, f) {
    if (pcache[f] && pcache[f].D === D) return pcache[f].p;
    var out = [], i, y;
    var y0 = qYear(D, 0), y1 = qYear(D, D.nq - 1);
    if (f === 'q') for (i = 0; i < D.nq; i++) out.push({ id: i, label: qLabel(D, i), year: qYear(D, i), qs: [i] });
    else for (y = y0 - 1; y <= y1; y++) {
      var a = f === 'cy' ? qIndex(D, y, 1) : qIndex(D, y, 2);
      if (a < 0 || a + 3 >= D.nq) continue;
      out.push({ id: y, label: f === 'cy' ? String(y) : fyLabel(y), year: y, qs: [a, a + 1, a + 2, a + 3] });
    }
    pcache[f] = { D: D, p: out };
    return out;
  }

  // Quarters behind period p, with an optional trailing 4-quarter moving average for quarters
  function quarters(p, f, ma) {
    if (f === 'q' && ma) { var i = p.qs[0]; return [i - 3, i - 2, i - 1, i]; }
    return p.qs;
  }

  // Value in period index j of periods(D, f), with a transformation:
  //   lvl  level
  //   chg  change from a year earlier, in the same unit (percentage points for % of GDP)
  //   pct  growth from a year earlier, per cent (null if the earlier value is not above zero)
  function get(D, g, k, u, f, j, opt) {
    opt = opt || {};
    var P = periods(D, f), p = P[j];
    if (!p) return null;
    var v = value(D, g, k, u, quarters(p, f, opt.ma));
    if (!opt.show || opt.show === 'lvl' || v === null) return v;
    var lag = f === 'q' ? 4 : 1, b = P[j - lag];
    if (!b) return null;
    var w = value(D, g, k, u, quarters(b, f, opt.ma));
    if (w === null) return null;
    if (opt.show === 'chg') return v - w;
    if (opt.show === 'pct') return w > 0 ? (v / w - 1) * 100 : null;
    return null;
  }

  // First and last quarter with data
  function span(D, g, k) {
    var s = series(D, g, k);
    if (!s) return null;
    var a = null, b = null;
    for (var j = 0; j < s.d.length; j++) if (s.d[j] !== null) { if (a === null) a = s.s + j; b = s.s + j; }
    return a === null ? null : [a, b];
  }

  root.QFSModel = { UNITS: UNITS, at: at, has: has, nominal: nominal, value: value, get: get, periods: periods,
                    quarters: quarters, span: span, qYear: qYear, qNum: qNum, qLabel: qLabel, qIndex: qIndex, fyLabel: fyLabel };
})(typeof window !== 'undefined' ? window : this);
