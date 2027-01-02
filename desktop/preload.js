// Gives the extension's popup.html its storage, backed by the settings file. Not named chrome: Electron already has window.chrome.
const {contextBridge, ipcRenderer} = require('electron');
contextBridge.exposeInMainWorld('simpanan', {
  get: defaults => ipcRenderer.invoke('ambil').then(saved => ({...defaults, ...saved})),
  set: change => ipcRenderer.invoke('simpan', change),
});
