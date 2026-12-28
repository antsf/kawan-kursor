// Puts the character in a see-through, click-through frame and tells it only where the pointer is.
let frame = null, ready = false;
const home = chrome.runtime.getURL('').slice(0, -1), off = new AbortController();
const send = (...m) => {
  if (!chrome.runtime?.id) { off.abort(); frame?.remove(); frame = null; return; } // the extension was reloaded or removed: this old copy cleans up and stops
  if (ready) frame?.contentWindow?.postMessage(m, home); // until it has loaded, the frame still belongs to the page
};
const on = (type, f) => addEventListener(type, f, {capture: true, passive: true, signal: off.signal});

let look = [];
function apply({aktif = true, karakter = 0, ukuran = 1, warna = {}}) {
  look = ['skin', karakter, warna[karakter] ?? '', ukuran];
  if (!aktif) { frame?.remove(); frame = null; ready = false; return; }
  if (frame) return send(...look);
  frame = document.createElement('iframe');
  frame.style.cssText = 'all:initial!important;position:fixed!important;inset:0!important;width:100vw!important;height:100vh!important;border:0!important;background:none!important;color-scheme:light!important;pointer-events:none!important;z-index:2147483647!important';
  frame.setAttribute('aria-hidden', 'true'); frame.tabIndex = -1;
  frame.onload = () => { ready = true; send(...look); };
  frame.src = home + '/overlay.html#tempel';
  document.documentElement.append(frame);
}
const load = () => chrome.storage.local.get(['aktif', 'karakter', 'ukuran', 'warna']).then(apply);

if (document.documentElement instanceof HTMLElement) {
  load(); chrome.storage.onChanged.addListener(load);
  on('pointermove', e => send('move', e.clientX, e.clientY));
  on('pointerdown', e => send('down', e.clientX, e.clientY, e.button));
  on('pointerup', () => send('up')); on('pointercancel', () => send('up'));
  on('wheel', e => { if (!e.ctrlKey) send('wheel', e.deltaY); });
}
