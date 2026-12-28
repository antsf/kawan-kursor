// Gives the extension's popup.html the one browser API it uses, backed by the settings file.
const {contextBridge, ipcRenderer} = require('electron');
contextBridge.exposeInMainWorld('chrome', {storage: {local: {
  get: defaults => ipcRenderer.invoke('ambil').then(saved => ({...defaults, ...saved})),
  set: change => ipcRenderer.invoke('simpan', change),
}}});
