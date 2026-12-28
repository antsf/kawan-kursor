// Windows and Linux: a see-through, click-through window over the screen that holds the pointer.
const {app, BrowserWindow, Menu, Tray, ipcMain, nativeImage, screen} = require('electron');
const fs = require('fs'), path = require('path');
const file = name => path.join(__dirname, 'app', name);
const linux = process.platform === 'linux';

// Wayland hides the pointer from other apps and ignores window positions, so run through X11/XWayland.
// Electron picks the platform before this script runs, hence the restart.
if (linux && app.commandLine.getSwitchValue('ozone-platform') !== 'x11') {
  app.relaunch({execPath: process.env.APPIMAGE || process.execPath, args: [...process.argv.slice(1), '--ozone-platform=x11']});
  app.exit();
} else if (!app.requestSingleInstanceLock()) app.exit();
else {
  app.on('second-instance', () => settings()); // the way in on desktops without a tray
  app.on('window-all-closed', () => {});
  app.whenReady().then(start);
}

let overlay, popup, tray, hook, last = {}, prefs = {aktif: true, karakter: 0, ukuran: 1, warna: {}};
const store = () => path.join(app.getPath('userData'), 'pengaturan.json');

function start() {
  try { prefs = {...prefs, ...JSON.parse(fs.readFileSync(store(), 'utf8'))}; } catch {} // first run
  ipcMain.handle('ambil', () => prefs);
  ipcMain.handle('simpan', (_, change) => save(change));

  overlay = new BrowserWindow({
    ...screen.getPrimaryDisplay().bounds, show: false, transparent: true, frame: false, hasShadow: false, resizable: false, movable: false,
    focusable: false, skipTaskbar: true, enableLargerThanScreen: true, type: linux ? 'notification' : undefined, webPreferences: {backgroundThrottling: false},
  });
  overlay.setIgnoreMouseEvents(true);
  overlay.setAlwaysOnTop(true, 'screen-saver');
  overlay.setVisibleOnAllWorkspaces(true);
  overlay.webContents.on('did-finish-load', dress);
  overlay.loadFile(file('overlay.html'), {hash: 'tempel'});

  tray = new Tray(icon());
  tray.setToolTip('Kawan Kursor');
  tray.on('click', settings);
  dress();
  setInterval(move, 16);
  listen();
  app.on('will-quit', () => { try { hook?.stop(); } catch {} });
}

const icon = () => nativeImage.createFromPath(file(`gambar/${prefs.karakter}.png`)).resize({width: 32, height: 32});
const tell = (...m) => { if (prefs.aktif && !overlay.webContents.isLoading()) overlay.webContents.executeJavaScript(`window.kursor && kursor(${JSON.stringify(m)})`).catch(() => {}); };

function save(change) {
  prefs = {...prefs, ...change};
  fs.writeFileSync(store(), JSON.stringify(prefs));
  dress();
}

function dress() {
  if (prefs.aktif) overlay.showInactive(); else overlay.hide();
  tell('skin', prefs.karakter, prefs.warna[prefs.karakter] ?? '', prefs.ukuran);
  tray.setImage(icon());
  tray.setContextMenu(Menu.buildFromTemplate([
    {label: 'Karakter, ukuran, warna…', click: settings},
    {label: 'Tampilkan', type: 'checkbox', checked: prefs.aktif, click: () => { save({aktif: !prefs.aktif}); popup?.reload(); }},
    {type: 'separator'},
    {label: 'Keluar dari Kawan Kursor', click: () => app.quit()},
  ]));
}

function settings() {
  if (popup) { popup.show(); return popup.focus(); }
  popup = new BrowserWindow({width: 300, height: 390, useContentSize: true, resizable: false, maximizable: false, autoHideMenuBar: true, icon: file('gambar/ikon.png'), webPreferences: {preload: path.join(__dirname, 'preload.js')}});
  popup.on('closed', () => { popup = null; });
  popup.loadFile(file('popup.html'));
}

/** Pointer position inside the overlay, which follows the pointer from screen to screen. */
function at() {
  const p = screen.getCursorScreenPoint(), {bounds} = screen.getDisplayNearestPoint(p), b = overlay.getBounds();
  if (['x', 'y', 'width', 'height'].some(k => b[k] !== bounds[k])) overlay.setBounds(bounds);
  return [p.x - bounds.x, p.y - bounds.y];
}
function move() {
  if (!prefs.aktif) return;
  const [x, y] = at();
  if (x !== last.x || y !== last.y) tell('move', x, y);
  last = {x, y};
}

/** Clicks and scrolling, wherever they happen. Without the hook the animal still follows the pointer. */
function listen() {
  try {
    hook = require('uiohook-napi').uIOhook;
    hook.on('mousedown', e => tell('down', ...at(), {2: 2, 3: 1}[e.button] ?? 0)); // the page counts like the DOM: 1 middle, 2 right
    hook.on('mouseup', () => tell('up'));
    hook.on('wheel', e => { if (e.direction === 3) tell('wheel', e.rotation * 100); });
    hook.start();
  } catch (e) { hook = null; console.error('Klik dan gulir tidak terbaca:', e.message); }
}
