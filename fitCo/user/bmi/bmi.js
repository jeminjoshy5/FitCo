(function () {
  "use strict";

  // ---------- Config ----------
  var HEIGHT_MIN = 100, HEIGHT_MAX = 220; // cm
  var WEIGHT_MIN = 20,  WEIGHT_MAX = 200; // kg

  // ---------- Elements ----------
  var heightInput = document.getElementById('height');
  var heightRange = document.getElementById('heightRange');
  var weightInput = document.getElementById('weight');
  var weightRange = document.getElementById('weightRange');

  var rulerTrack   = document.getElementById('rulerTrack');
  var rulerTicksEl = document.getElementById('rulerTicks');
  var rulerMarker  = document.getElementById('rulerMarker');

  var dialTicksEl  = document.getElementById('dialTicks');
  var dialNeedle   = document.getElementById('dialNeedle');
  var weightReadout = document.getElementById('weightReadout');

  var calcBtn = document.getElementById('calcBtn');
  var resultSection = document.getElementById('resultSection');
  var bmiValueEl = document.getElementById('bmiValue');
  var bmiCategoryEl = document.getElementById('bmiCategory');
  var bmiDescEl = document.getElementById('bmiDesc');
  var bmiRangeMarker = document.getElementById('bmiRangeMarker');
  var saveStatus = document.getElementById('saveStatus');
  var nextBtn = document.getElementById('nextBtn');

  // ---------- Build ruler ticks (every 10cm, labelled every 20cm) ----------
  (function buildRuler() {
    var span = HEIGHT_MAX - HEIGHT_MIN;
    for (var cm = HEIGHT_MIN; cm <= HEIGHT_MAX; cm += 10) {
      var fracFromTop = 1 - (cm - HEIGHT_MIN) / span;
      var topPct = fracFromTop * 100;
      var isMajor = (cm % 20 === 0);

      var tick = document.createElement('div');
      tick.className = 'ruler-tick ' + (isMajor ? 'major' : 'minor');
      tick.style.top = topPct + '%';
      rulerTicksEl.appendChild(tick);

      if (isMajor) {
        var label = document.createElement('span');
        label.className = 'ruler-tick-label';
        label.style.top = topPct + '%';
        label.textContent = cm;
        rulerTicksEl.appendChild(label);
      }
    }
  })();

  // ---------- Build dial ticks (every 20kg around the gauge) ----------
  (function buildDial() {
    var cx = 110, cy = 118, rOuter = 96, rInnerMinor = 84, rInnerMajor = 80;
    var span = WEIGHT_MAX - WEIGHT_MIN;
    var svgNS = "http://www.w3.org/2000/svg";

    for (var kg = WEIGHT_MIN; kg <= WEIGHT_MAX; kg += 20) {
      var frac = (kg - WEIGHT_MIN) / span;       // 0..1
      var thetaDeg = 180 - frac * 180;             // 180 (left) -> 0 (right)
      var theta = thetaDeg * Math.PI / 180;
      var isMajor = ((kg - WEIGHT_MIN) % 40 === 0);
      var rInner = isMajor ? rInnerMajor : rInnerMinor;

      var x1 = cx + rOuter * Math.cos(theta);
      var y1 = cy - rOuter * Math.sin(theta);
      var x2 = cx + rInner * Math.cos(theta);
      var y2 = cy - rInner * Math.sin(theta);

      var line = document.createElementNS(svgNS, 'line');
      line.setAttribute('x1', x1.toFixed(2));
      line.setAttribute('y1', y1.toFixed(2));
      line.setAttribute('x2', x2.toFixed(2));
      line.setAttribute('y2', y2.toFixed(2));
      line.setAttribute('class', 'dial-tick' + (isMajor ? ' major' : ''));
      dialTicksEl.appendChild(line);
    }
  })();

  // ---------- Live visual updates ----------
  function clamp(v, min, max) { return Math.max(min, Math.min(max, v)); }

  function updateRuler(height) {
    var h = clamp(height, HEIGHT_MIN, HEIGHT_MAX);
    var frac = (h - HEIGHT_MIN) / (HEIGHT_MAX - HEIGHT_MIN);
    var topPct = (1 - frac) * 100;
    rulerMarker.style.top = topPct + '%';
  }

  function updateDial(weight) {
    var w = clamp(weight, WEIGHT_MIN, WEIGHT_MAX);
    var frac = (w - WEIGHT_MIN) / (WEIGHT_MAX - WEIGHT_MIN);
    var angle = -90 + frac * 180; // -90deg at min, +90deg at max
    dialNeedle.style.transform = 'rotate(' + angle + 'deg)';
    weightReadout.textContent = w.toFixed(1);
  }

  // Sensible defaults so the visuals aren't sitting at zero before the user types
  updateRuler(Number(heightRange.value));
  updateDial(Number(weightRange.value));

  function syncFromNumber(numInput, rangeInput, updateFn) {
    numInput.addEventListener('input', function () {
      var v = parseFloat(numInput.value);
      if (!isNaN(v)) {
        rangeInput.value = v;
        updateFn(v);
      }
      refreshCalcState();
    });
  }

  function syncFromRange(rangeInput, numInput, updateFn) {
    rangeInput.addEventListener('input', function () {
      var v = parseFloat(rangeInput.value);
      numInput.value = v;
      updateFn(v);
      refreshCalcState();
    });
  }

  syncFromNumber(heightInput, heightRange, updateRuler);
  syncFromRange(heightRange, heightInput, updateRuler);
  syncFromNumber(weightInput, weightRange, updateDial);
  syncFromRange(weightRange, weightInput, updateDial);

  function refreshCalcState() {
    var h = parseFloat(heightInput.value);
    var w = parseFloat(weightInput.value);
    var valid = !isNaN(h) && !isNaN(w) && h >= HEIGHT_MIN && h <= HEIGHT_MAX && w >= WEIGHT_MIN && w <= WEIGHT_MAX;
    calcBtn.disabled = !valid;
  }

  // ---------- BMI logic ----------
  function categorize(bmi) {
    if (bmi < 18.5) {
      return {
        cat: 'Underweight',
        desc: "Your BMI falls in the underweight range. Building strength through resistance training and eating enough to fuel your workouts can help."
      };
    } else if (bmi < 25) {
      return {
        cat: 'Normal weight',
        desc: "Your BMI falls in the normal weight range for most adults. Keep up your current activity and eating habits."
      };
    } else if (bmi < 30) {
      return {
        cat: 'Overweight',
        desc: "Your BMI falls in the overweight range. A mix of regular exercise and balanced meals can help bring it down over time."
      };
    } else {
      return {
        cat: 'Obese',
        desc: "Your BMI falls in the obese range. A gradual, sustainable routine works best here — consider talking to a healthcare provider about a plan that fits you."
      };
    }
  }

  function positionOnRangeBar(bmi) {
    // Bar spans 15 -> 35 BMI
    var min = 15, max = 35;
    var frac = clamp((bmi - min) / (max - min), 0, 1);
    return frac * 100;
  }

  calcBtn.addEventListener('click', function () {
    var height = parseFloat(heightInput.value);
    var weight = parseFloat(weightInput.value);
    if (isNaN(height) || isNaN(weight)) return;

    var meters = height / 100;
    var bmi = weight / (meters * meters);
    bmi = Math.round(bmi * 10) / 10;

    var info = categorize(bmi);

    bmiValueEl.textContent = bmi.toFixed(1);
    bmiCategoryEl.textContent = info.cat;
    bmiDescEl.textContent = info.desc;
    bmiRangeMarker.style.left = positionOnRangeBar(bmi) + '%';

    resultSection.hidden = false;
    resultSection.classList.remove('is-visible');
    void resultSection.offsetWidth;
    resultSection.classList.add('is-visible');

    nextBtn.hidden = true;
    saveStatus.textContent = 'Saving…';
    saveStatus.classList.remove('is-error');

    fetch('save-bmi.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'height=' + encodeURIComponent(height) +
            '&weight=' + encodeURIComponent(weight) +
            '&bmi=' + encodeURIComponent(bmi) +
            '&category=' + encodeURIComponent(info.cat)
    })
      .then(function (res) { return res.json(); })
      .then(function (data) {
        if (data && data.success) {
<<<<<<< HEAD
          saveStatus.textContent = 'Saved — added to your history.';
          nextBtn.hidden = false;
          if (data.record) {
            history.unshift(data.record);
            renderHistory(data.record.bmi_id);
          }
=======
          saveStatus.textContent = 'Saved to your profile.';
          nextBtn.hidden = false;
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
        } else {
          saveStatus.textContent = (data && data.message) ? data.message : 'Could not save right now — you can still continue.';
          saveStatus.classList.add('is-error');
          nextBtn.hidden = false; // don't block the flow on a save hiccup
        }
      })
      .catch(function () {
        saveStatus.textContent = '';
        nextBtn.hidden = false;
      });

    resultSection.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  });

<<<<<<< HEAD
  // ---------- History ----------
  var history = Array.isArray(window.BMI_HISTORY) ? window.BMI_HISTORY : [];
  var historyCount = document.getElementById('historyCount');
  var historyEmpty = document.getElementById('historyEmpty');
  var historyBody  = document.getElementById('historyBody');
  var historyRows  = document.getElementById('historyRows');
  var trendChart   = document.getElementById('trendChart');
  var trendWrap    = document.getElementById('trendWrap');
  var SVGNS = 'http://www.w3.org/2000/svg';

  function fmtDate(iso, withTime) {
    var d = new Date(iso);
    if (isNaN(d)) return iso;
    var opts = { day: '2-digit', month: 'short', year: 'numeric' };
    var out = d.toLocaleDateString('en-IN', opts);
    if (withTime) out += ', ' + d.toLocaleTimeString('en-IN', { hour: 'numeric', minute: '2-digit' });
    return out;
  }
  function num(n, dp) { return Number(n).toFixed(dp); }
  function catClass(cat) {
    var c = String(cat).toLowerCase();
    if (c.indexOf('under') === 0) return 'cat-under';
    if (c.indexOf('normal') === 0) return 'cat-normal';
    if (c.indexOf('over') === 0) return 'cat-over';
    return 'cat-obese';
  }
  function signed(n, dp, unit) {
    var v = Number(n);
    if (Math.abs(v) < Math.pow(10, -dp) / 2) return '±0' + (unit || '');
    return (v > 0 ? '+' : '−') + Math.abs(v).toFixed(dp) + (unit || '');
  }
  function el(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text !== undefined) e.textContent = text;
    return e;
  }

  function renderStats() {
    var latest = history[0], first = history[history.length - 1];
    document.getElementById('statLatest').textContent = num(latest.bmi, 1);
    var latestCat = document.getElementById('statLatestCat');
    latestCat.textContent = latest.category;
    latestCat.className = 'stat-sub pill ' + catClass(latest.category);
    document.getElementById('statWeight').textContent = num(latest.weight, 1) + ' kg';
    document.getElementById('statWeightDate').textContent = fmtDate(latest.created_at, false);
    if (history.length > 1) {
      document.getElementById('statChange').textContent = signed(latest.bmi - first.bmi, 1);
      document.getElementById('statChangeSub').textContent =
        signed(latest.weight - first.weight, 1, ' kg') + ' since ' + fmtDate(first.created_at, false);
    } else {
      document.getElementById('statChange').textContent = '—';
      document.getElementById('statChangeSub').textContent = 'log another reading to compare';
    }
  }

  function renderChart() {
    while (trendChart.firstChild) trendChart.removeChild(trendChart.firstChild);
    var pts = history.slice().reverse(); // oldest -> newest
    if (pts.length < 2) { trendWrap.hidden = true; return; }
    trendWrap.hidden = false;
    var W = Math.max(trendChart.clientWidth || 640, 260), H = 180, pl = 34, pr = 14, pt = 14, pb = 26;
    trendChart.setAttribute('viewBox', '0 0 ' + W + ' ' + H);
    var vals = pts.map(function (p) { return Number(p.bmi); });
    var lo = Math.min.apply(null, vals.concat([18.5])) - 1.5;
    var hi = Math.max.apply(null, vals.concat([24.9])) + 1.5;
    function x(i) { return pl + (W - pl - pr) * (pts.length === 1 ? 0.5 : i / (pts.length - 1)); }
    function y(v) { return pt + (H - pt - pb) * (1 - (v - lo) / (hi - lo)); }
    function add(tag, attrs, text) {
      var e = document.createElementNS(SVGNS, tag);
      for (var k in attrs) e.setAttribute(k, attrs[k]);
      if (text !== undefined) e.textContent = text;
      trendChart.appendChild(e); return e;
    }
    add('rect', { x: pl, y: y(24.9), width: W - pl - pr, height: y(18.5) - y(24.9), class: 'band-normal' });
    [Math.ceil(lo), Math.round((lo + hi) / 2), Math.floor(hi)].forEach(function (v) {
      add('line', { x1: pl, x2: W - pr, y1: y(v), y2: y(v), class: 'grid' });
      add('text', { x: pl - 6, y: y(v) + 3, class: 'axis', 'text-anchor': 'end' }, v);
    });
    var d = pts.map(function (p, i) { return (i ? 'L' : 'M') + x(i).toFixed(1) + ' ' + y(p.bmi).toFixed(1); }).join(' ');
    add('path', { d: d, class: 'line' });
    pts.forEach(function (p, i) {
      var c = add('circle', { cx: x(i), cy: y(p.bmi), r: i === pts.length - 1 ? 4.5 : 3.2, class: 'dot' });
      var t = document.createElementNS(SVGNS, 'title');
      t.textContent = fmtDate(p.created_at, false) + ' — BMI ' + num(p.bmi, 1) + ' (' + p.category + ')';
      c.appendChild(t);
    });
    add('text', { x: x(0), y: H - 6, class: 'axis', 'text-anchor': 'start' }, fmtDate(pts[0].created_at, false));
    add('text', { x: x(pts.length - 1), y: H - 6, class: 'axis', 'text-anchor': 'end' }, fmtDate(pts[pts.length - 1].created_at, false));
  }

  function renderRows(highlightId) {
    historyRows.innerHTML = '';
    history.forEach(function (r, i) {
      var prev = history[i + 1];
      var tr = el('tr');
      if (r.bmi_id === highlightId) tr.className = 'is-new';
      tr.appendChild(el('td', null, fmtDate(r.created_at, true)));
      tr.appendChild(el('td', 'num', num(r.height, 1) + ' cm'));
      tr.appendChild(el('td', 'num', num(r.weight, 1) + ' kg'));
      tr.appendChild(el('td', 'num strong', num(r.bmi, 1)));
      var tdc = el('td'); tdc.appendChild(el('span', 'pill ' + catClass(r.category), r.category)); tr.appendChild(tdc);
      var ch = prev ? Number(r.bmi) - Number(prev.bmi) : null;
      var tdch = el('td', 'num ' + (ch === null ? 'muted' : ch < 0 ? 'down' : ch > 0 ? 'up' : 'muted'),
                    ch === null ? 'first' : signed(ch, 1));
      tr.appendChild(tdch);
      var tdx = el('td', 'actions');
      var btn = el('button', 'del-btn', 'Delete');
      btn.type = 'button';
      btn.setAttribute('aria-label', 'Delete reading from ' + fmtDate(r.created_at, true));
      btn.addEventListener('click', function () { deleteRecord(r, btn); });
      tdx.appendChild(btn); tr.appendChild(tdx);
      historyRows.appendChild(tr);
    });
  }

  function renderHistory(highlightId) {
    var n = history.length;
    historyCount.textContent = n ? n + (n === 1 ? ' reading' : ' readings') : '';
    historyEmpty.hidden = n > 0;
    historyBody.hidden = n === 0;
    if (!n) return;
    renderStats(); renderChart(); renderRows(highlightId);
  }

  function deleteRecord(r, btn) {
    if (btn.dataset.confirm !== '1') {           // two-step confirm, no browser dialog
      btn.dataset.confirm = '1'; btn.textContent = 'Confirm?'; btn.classList.add('is-confirm');
      setTimeout(function () { if (btn.isConnected) { btn.dataset.confirm = ''; btn.textContent = 'Delete'; btn.classList.remove('is-confirm'); } }, 3000);
      return;
    }
    btn.disabled = true; btn.textContent = '…';
    fetch('delete-bmi.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: 'bmi_id=' + encodeURIComponent(r.bmi_id)
    })
      .then(function (res) { return res.json(); })
      .then(function (data) {
        if (data && data.success) {
          history = history.filter(function (h) { return h.bmi_id !== r.bmi_id; });
          renderHistory();
        } else { btn.disabled = false; btn.textContent = 'Failed'; }
      })
      .catch(function () { btn.disabled = false; btn.textContent = 'Failed'; });
  }

  renderHistory();

  // Returning users: start from their latest reading instead of empty fields
  if (history.length) {
    heightInput.value = Number(history[0].height);
    weightInput.value = Number(history[0].weight);
    heightInput.dispatchEvent(new Event('input', { bubbles: true }));
    weightInput.dispatchEvent(new Event('input', { bubbles: true }));
  }

  var resizeTimer;
  window.addEventListener('resize', function () {
    clearTimeout(resizeTimer);
    resizeTimer = setTimeout(function () { if (history.length > 1) renderChart(); }, 150);
  });

=======
>>>>>>> 85156aad4c684ba116717fc3ac7764c05fd70b29
  nextBtn.addEventListener('click', function () {
    window.location.href = '../split/split.php';
  });

})();
