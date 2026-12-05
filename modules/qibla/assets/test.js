const Q=require('./qibla.js');
for (const [n,la,ln] of [['Cairo',30.0444,31.2357],['Alexandria',31.2001,29.9187],['Aswan',24.0889,32.8998],['London',51.5074,-0.1278],['New York',40.7128,-74.006]])
  console.log(n, Q.bearing(la,ln).toFixed(2), Math.round(Q.distanceKm(la,ln))+'km');
