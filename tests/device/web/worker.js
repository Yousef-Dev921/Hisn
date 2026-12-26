const names = ['WebAssembly', 'BroadcastChannel', 'OffscreenCanvas', 'indexedDB'];
const report = () => {
  const r = Object.fromEntries(names.map(n => [n, typeof self[n] !== 'undefined']));
  try { r.WebGL = r.OffscreenCanvas && !!new OffscreenCanvas(2, 2).getContext('webgl'); } catch (e) { r.WebGL = false; }
  return r;
};
self.onmessage = e => (e.ports && e.ports[0] || self).postMessage(report());
self.onconnect = e => e.ports[0].postMessage(report());
self.oninstall = () => self.skipWaiting();
