const assert = require('node:assert/strict');
const vm = require('node:vm');
const source = require('node:fs').readFileSync(__dirname + '/tweaks/ShotSort/tweak.js', 'utf8');
const tasks = [], sent = [];
let toggle, callback, now = 1800000000000, original = 0;
const env = {
  hook: (name, method, fn) => { callback = fn; },
  cls: () => ({sharedInstance: () => ({applicationWithBundleIdentifier_: id => ({displayName: () => id})})}),
  onSwitch: fn => { toggle = fn; }, after: (_, fn) => tasks.push(fn),
  log: () => {}, Date: {now: () => now}, pref: () => true
};
vm.runInNewContext(source + '\n;deliver = (n,t) => sent.push([n,t]);', {...env, sent});
function capture(id) {
  const result = callback(null, () => ++original, {_bundleIDForCurrentApplication: () => id});
  assert.equal(result,original);
}
capture('微信'); capture('微信'); tasks.shift()();
assert.deepEqual(JSON.parse(JSON.stringify(sent)),[['微信',now]]);
assert.equal(tasks.length,0);
now += 1000;
capture('Safari'); toggle(false); tasks.shift()();
capture('Safari'); assert.equal(tasks.length,0);
toggle(true); now += 1000; capture('com.apple.springboard'); tasks.shift()();
assert.equal(sent[1][0],'主屏幕');
assert.equal(original,5);
// Run the real URL builder separately from capture scheduling.
let link = null;
const delivery = {...env, cls: () => ({
  URLWithString_: value => value,
  sharedApplication: () => ({openURL_options_completionHandler_: value => {link=value;}})
})};
vm.runInNewContext(source, delivery);
delivery.deliver('微信 & #1',now);
assert.equal(new URL(link).searchParams.get('name'),'微信 & #1');
assert.equal(new URL(link).searchParams.get('time'),String(now));
link = null;
delivery.pref = () => false;
delivery.deliver('Safari',now);
assert.equal(link,null);
