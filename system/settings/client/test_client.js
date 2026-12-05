// Offline test with a fake bridge. Run: node test_client.js
const assert = require('assert'); const { create } = require('./mslm-settings-client.js');
const rows = [
 {id:'sound.volume',page:'sound',type:'int',status:'ready',lo:0,hi:100},
 {id:'sound.mute',page:'sound',type:'bool',status:'ready'},
 {id:'power.profile',page:'display',type:'choice',status:'ready',choices:['balanced']},
 {id:'sound.theme',page:'sound',type:'choice',status:'coming-later'}];
const calls = []; const store = {'sound.volume':'70','sound.mute':'true','power.profile':'balanced'};
const bridge = { run: async (cmd, args) => { calls.push([cmd, ...args]);
  if (cmd !== 'mslm-setting') return {code:127,stdout:'',stderr:'no'};
  if (args[0]==='list') return {code:0,stdout:JSON.stringify(rows),stderr:''};
  if (args[0]==='get') return {code:0,stdout:store[args[1]]+'\n',stderr:''};
  if (args[0]==='set') { if (args[2]!=='--') return {code:2,stdout:'',stderr:'error: no -- before value'}; args=[args[0],args[1],args[3]]; if (args[1]==='sound.volume' && +args[2]>100) return {code:2,stdout:'',stderr:'error: must be between 0 and 100\n'}; store[args[1]]=args[2]; return {code:0,stdout:'ok\n',stderr:''}; }
  return {code:2,stdout:'',stderr:'error: usage'}; } };
(async () => {
  const api = create(bridge);
  assert.strictEqual((await api.list()).length, 4);
  assert.strictEqual(await api.get('sound.volume'), 70);
  assert.strictEqual(await api.get('sound.mute'), true);
  assert.strictEqual(await api.get('sound.theme'), null);
  assert.strictEqual(await api.set('sound.mute', false), true); assert.strictEqual(await api.get('sound.mute'), false);
  await assert.rejects(api.set('sound.volume', 150), /between 0 and 100/);
  await assert.rejects(api.set('sound.theme', 'x'), /coming later/);
  await assert.rejects(api.set('nope.nothing', 1), /unknown setting/);
  await assert.rejects(api.get('bad id; rm -rf'), /bad setting id/);
  await assert.rejects(api.set('sound.volume', '1\n2'), /bad value/);
  assert.strictEqual(await api.set('sound.volume', -5), true); assert.strictEqual(await api.get('sound.volume'), -5);
  store['sound.volume']=''; assert.strictEqual(await api.get('sound.volume'), null, 'empty read is unavailable');
  assert.ok(calls.every(c => c[0]==='mslm-setting' && ['list','get','set'].includes(c[1])), 'only list/get/set are sent');
  assert.strictEqual(calls.filter(c=>c[1]==='list').length, 1, 'list is cached');
  assert.ok(!calls.some(c => c[1]==='set' && (c[2]==='sound.theme'||c[2]==='nope.nothing')), 'refused ids never reach the bridge');
  console.log('PASS 14 checks');
})().catch(e => { console.log('FAIL', e.message); process.exit(1); });
