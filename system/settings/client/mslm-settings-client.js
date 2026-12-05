/* MSLM OS: Settings API client. Original, CC0. No dependencies, works offline, no network calls.
 * Talks to the one allowed command through the bridge: window.mslm.run('mslm-setting', args) -> Promise<{code, stdout, stderr}>.
 * Only three commands are ever sent: list, get, set. set sends '--' before the value, so a value like -5 is never read as an option (needs the matching change in mslm-setting, PR #33). Nothing else, so the bridge can allow exactly these.
 *
 *   const api = MslmSettings.create(window.mslm);
 *   const rows = await api.list();            // [{id, page, label_en, label_ar, type, status, default, choices, lo, hi, note}]
 *   const v = await api.get('sound.volume');  // typed: 70, true, 'balanced' ...; null = unavailable (show the row as unavailable, do not guess)
 *   await api.set('sound.volume', 70);        // resolves true, or rejects with Error(message) (.code = exit code)
 *
 * A row with status 'coming-later' is read-only: set() refuses it before calling the bridge.
 * NOT TESTED against the real bridge or a real Plasma 6 session; tested with a fake bridge (test_client.js). */
(function (root) {
  'use strict';
  var ID_RE = /^[a-z][a-z0-9_]*\.[a-z][a-z0-9_]*$/;

  function create(mslm) {
    if (!mslm || typeof mslm.run !== 'function') throw new Error('MSLM bridge not available');
    var rows = null, byId = null;

    function call(args) {
      return Promise.resolve(mslm.run('mslm-setting', args)).then(function (r) {
        if (!r || typeof r.code !== 'number') throw new Error('bad answer from the bridge');
        if (r.code !== 0) {
          var m = String(r.stderr || '').trim().replace(/^error:\s*/, '') || 'the settings command failed';
          var e = new Error(m); e.code = r.code; throw e;
        }
        return String(r.stdout || '');
      });
    }
    function checkId(id) {
      if (typeof id !== 'string' || !ID_RE.test(id)) throw new Error('bad setting id');
    }
    function list(force) {
      if (rows && !force) return Promise.resolve(rows);
      return call(['list', '--json']).then(function (out) {
        var data = JSON.parse(out);
        if (!Array.isArray(data)) throw new Error('bad list from mslm-setting');
        rows = data; byId = {};
        data.forEach(function (r) { byId[r.id] = r; });
        return rows;
      });
    }
    function row(id) {
      return Promise.resolve().then(function () { checkId(id); return list(); }).then(function () {
        if (!byId[id]) throw new Error('unknown setting');
        return byId[id];
      });
    }
    function typed(r, text) {
      var s = text.replace(/\r?\n$/, '');
      if (s === '') return null;                 // null means: no value available (read failed or not set)
      if (r.type === 'bool') return s === 'true';
      if (r.type === 'int') { var n = parseInt(s, 10); return isNaN(n) ? null : n; }
      if (r.type === 'float') { var f = parseFloat(s); return isNaN(f) ? null : f; }
      return s;
    }
    function get(id) {
      return row(id).then(function (r) {
        if (r.status !== 'ready') return null;
        return call(['get', id]).then(function (out) { return typed(r, out); });
      });
    }
    function set(id, value) {
      return row(id).then(function (r) {
        if (r.status !== 'ready') throw new Error('coming later: this setting is not available yet');
        if (value === null || value === undefined || /[\r\n\0]/.test(String(value))) throw new Error('bad value');
        var v = typeof value === 'boolean' ? (value ? 'true' : 'false') : String(value);
        return call(['set', id, '--', v]).then(function () { return true; });
      });
    }
    return { list: list, get: get, set: set };
  }

  var api = { create: create };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.MslmSettings = api;
})(typeof window !== 'undefined' ? window : this);
