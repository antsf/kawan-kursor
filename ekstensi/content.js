// Puts the character in a see-through, click-through frame and tells it only where the pointer is.
// The toy gets a small invisible handle of its own, the only spot that takes the mouse away from the page.
let frame = null, ready = false, grip = null;
const home = chrome.runtime.getURL('').slice(0, -1), off = new AbortController();
const send = (...m) => {
  if (!chrome.runtime?.id) { off.abort(); clear(); return; } // the extension was reloaded or removed: this old copy cleans up and stops
  if (ready) frame?.contentWindow?.postMessage(m, home); // until it has loaded, the frame still belongs to the page
};
const clear = () => { frame?.remove(); grip?.remove(); frame = grip = null; ready = false; };
const on = (type, f) => addEventListener(type, f, {capture: true, passive: true, signal: off.signal});

let look = [];
function apply({aktif = true, karakter = 0, ukuran = 1, warna = {}}) {
  look = ['skin', karakter, warna[karakter] ?? '', ukuran];
  if (!aktif) return clear();
  if (frame) return send(...look);
  frame = document.createElement('iframe');
  frame.style.cssText = 'all:initial!important;position:fixed!important;inset:0!important;width:100vw!important;height:100vh!important;border:0!important;background:none!important;color-scheme:light!important;pointer-events:none!important;z-index:2147483647!important';
  frame.setAttribute('aria-hidden', 'true'); frame.tabIndex = -1;
  frame.onload = () => { ready = true; send(...look); };
  frame.src = home + '/overlay.html#tempel-mainan';
  document.documentElement.append(frame);
}
function hold([kind, x, y, r]) {
  if (kind !== 'mainan' || ![x, y, r].every(Number.isFinite)) return;
  if (!grip) {
    grip = document.createElement('div'); grip.setAttribute('aria-hidden', 'true');
    grip.style.cssText = 'all:initial!important;position:fixed!important;left:0!important;top:0!important;border-radius:50%!important;cursor:grab!important;touch-action:none!important;pointer-events:auto!important;z-index:2147483647!important';
    grip.addEventListener('pointerdown', e => grip.setPointerCapture(e.pointerId)); // keeps the drag when the pointer runs ahead of the toy
    grip.addEventListener('mousedown', e => e.preventDefault()); // no text selection, and the page keeps its focus
    for (const type of ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click', 'dblclick']) grip.addEventListener(type, e => e.stopPropagation());
    document.documentElement.append(grip);
  }
  const set = (k, v) => grip.style.setProperty(k, v, 'important');
  set('width', r * 2 + 'px'); set('height', r * 2 + 'px'); set('transform', `translate(${x - r}px,${y - r}px)`);
}
const load = () => chrome.storage.local.get(['aktif', 'karakter', 'ukuran', 'warna']).then(apply);

if (document.documentElement instanceof HTMLElement) {
  load(); chrome.storage.onChanged.addListener(load);
  on('pointermove', e => send('move', e.clientX, e.clientY));
  on('pointerdown', e => send('down', e.clientX, e.clientY, e.button, !!grip && e.target === grip));
  on('pointerup', () => send('up')); on('pointercancel', () => send('up'));
  on('message', e => { if (frame && e.source === frame.contentWindow && e.origin === home && Array.isArray(e.data)) hold(e.data); });
  on('wheel', e => { if (!e.ctrlKey) send('wheel', e.deltaY); });
}
