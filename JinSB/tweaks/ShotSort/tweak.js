// JinSB SpringBoard plug-in. Only the app display name and capture time are used.
(() => {
  let active = true;
  let last = -Infinity;
  onSwitch(value => { active = !!value; });
  function currentName(capturer) {
    const id = capturer._bundleIDForCurrentApplication();
    if (!id || id === 'com.apple.springboard') return '主屏幕';
    const controller = cls('SBApplicationController').sharedInstance();
    const app = controller.applicationWithBundleIdentifier_(id);
    return (app && app.displayName()) || id;
  }
  hook('SpringBoard', 'screenCapturer:didCaptureScreenshotsOfScreens:', (self, orig, capturer) => {
    const now = Date.now();
    let name = null;
    try {
      if (active && now - last > 250) name = currentName(capturer);
    } catch (_) {
      log('ShotSort: cannot determine the current app');
    }
    const result = orig();
    if (typeof name === 'string' && name.length && name.length <= 128) {
      last = now;
      after(0.8, () => {
        if (active) deliver(name, now);
      });
    }
    return result;
  });
})();

function deliver(name, timestamp) {
  if (!pref('openHelper') || name === 'ShotSort Helper') return;
  const link = 'shotsort8dcool://capture?time=' + timestamp + '&name=' + encodeURIComponent(name);
  try {
    const url = cls('NSURL').URLWithString_(link);
    const app = cls('UIApplication').sharedApplication();
    app.openURL_options_completionHandler_(url, {}, null);
  } catch (_) {
    log('ShotSort: unable to open helper');
  }
}
