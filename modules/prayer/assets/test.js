const P = require('./prayer.js');
const [y,m,d,lat,lng,tz,method] = process.argv.slice(2);
const r = P.compute({y:+y,m:+m,d:+d}, +lat, +lng, +tz, {method:method||'egypt'});
console.log(JSON.stringify(Object.fromEntries(P.ORDER.map(k=>[k,P.fmt(r[k])]))));
