// MSLM OS - qibla bearing. Offline. Returns degrees clockwise from true north.
(function (root) {
  const KAABA = { lat: 21.4225, lng: 39.8262 };
  const R = Math.PI / 180;
  function bearing(lat, lng) {
    const p1 = lat * R, p2 = KAABA.lat * R, dl = (KAABA.lng - lng) * R;
    const y = Math.sin(dl) * Math.cos(p2);
    const x = Math.cos(p1) * Math.sin(p2) - Math.sin(p1) * Math.cos(p2) * Math.cos(dl);
    return (Math.atan2(y, x) / R + 360) % 360;
  }
  function distanceKm(lat, lng) {
    const p1 = lat * R, p2 = KAABA.lat * R, dp = p2 - p1, dl = (KAABA.lng - lng) * R;
    const a = Math.sin(dp / 2) ** 2 + Math.cos(p1) * Math.cos(p2) * Math.sin(dl / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(a));
  }
  const api = { bearing, distanceKm, KAABA };
  if (typeof module !== 'undefined') module.exports = api; else root.Qibla = api;
})(this);
