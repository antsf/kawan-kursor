// A see-through, click-through window over the screen that holds the pointer, drawn by the system's own webview.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde_json::{json, Value};
use std::{fs, path::PathBuf, sync::{mpsc, Mutex}, thread, time::Duration};
use tauri::{
    image::Image, menu::{CheckMenuItem, MenuBuilder, MenuItem}, tray::{MouseButton, MouseButtonState, TrayIcon, TrayIconBuilder, TrayIconEvent},
    webview::PageLoadEvent, AppHandle, Manager, Monitor, PhysicalPosition, State, WebviewUrl, WebviewWindowBuilder, Wry,
};

struct Prefs(Mutex<Value>);
struct Bar { tray: TrayIcon, shown: CheckMenuItem<Wry> }

/// What the mouse hook reports. Buttons count like the DOM: 0 left, 1 middle, 2 right.
enum Mouse { Down(u8), Up, Wheel(f64) }

/// Gives popup.html its storage, backed by the settings file, and drops the browser's own right-click menu.
const STORAGE: &str = "window.simpanan = {
  get: defaults => window.__TAURI_INTERNALS__.invoke('ambil').then(saved => ({...defaults, ...saved})),
  set: change => window.__TAURI_INTERNALS__.invoke('simpan', {change}),
};
addEventListener('contextmenu', e => e.preventDefault());";

fn main() {
    // Wayland hides the pointer from other apps and ignores window positions, so run through X11/XWayland.
    #[cfg(target_os = "linux")]
    std::env::set_var("GDK_BACKEND", "x11");
    tauri::Builder::default()
        .plugin(tauri_plugin_single_instance::init(|app, _, _| settings(app))) // the way in on desktops without a tray
        .invoke_handler(tauri::generate_handler![ambil, simpan])
        .setup(|app| Ok(start(app.handle())?))
        .run(tauri::generate_context!())
        .expect("Kawan Kursor gagal dijalankan");
}

fn start(app: &AppHandle) -> tauri::Result<()> {
    let mut prefs = json!({"aktif": true, "karakter": 0, "ukuran": 1, "warna": {}});
    if let Some(saved) = fs::read(store(app)?).ok().and_then(|b| serde_json::from_slice(&b).ok()) { merge(&mut prefs, saved); }
    app.manage(Prefs(Mutex::new(prefs)));

    let shown = CheckMenuItem::with_id(app, "tampil", "Tampilkan", true, true, None::<&str>)?;
    let menu = MenuBuilder::new(app)
        .item(&MenuItem::with_id(app, "atur", "Karakter, ukuran, warna…", true, None::<&str>)?)
        .item(&shown).separator()
        .item(&MenuItem::with_id(app, "keluar", "Keluar dari Kawan Kursor", true, None::<&str>)?)
        .build()?;
    let tray = TrayIconBuilder::new().tooltip("Kawan Kursor").menu(&menu).show_menu_on_left_click(false)
        .on_menu_event(|app, e| match e.id().as_ref() {
            "atur" => settings(app),
            "tampil" => {
                let on = prefs_of(app)["aktif"] == true;
                save(app, json!({"aktif": !on}));
                if let Some(w) = app.get_webview_window("atur") { let _ = w.eval("location.reload()"); }
            }
            _ => app.exit(0),
        })
        .on_tray_icon_event(|tray, e| if let TrayIconEvent::Click { button: MouseButton::Left, button_state: MouseButtonState::Up, .. } = e { settings(tray.app_handle()) })
        .build(app)?;
    app.manage(Bar { tray, shown });

    let _overlay = WebviewWindowBuilder::new(app, "hewan", WebviewUrl::App("overlay.html#tempel".into()))
        .title("Kawan Kursor").visible(false).transparent(true).decorations(false).shadow(false).resizable(false)
        .focused(false).focusable(false).skip_taskbar(true).always_on_top(true).visible_on_all_workspaces(true)
        .on_page_load(|w, e| if e.event() == PageLoadEvent::Finished { dress(w.app_handle()) })
        .build()?;
    #[cfg(target_os = "linux")]
    {
        use gtk::prelude::*;
        let w = _overlay.gtk_window()?;
        w.set_type_hint(gtk::gdk::WindowTypeHint::Notification); // no shadow from the compositor
        w.input_shape_combine_region(Some(&gtk::cairo::Region::create())); // click-through; Tauri's own call crashes before the window is shown
        // Some window managers (Openbox) wrap a window in a frame that catches the clicks anyway, so keep them out of it.
        w.realize();
        if let Some(g) = w.window() { g.set_override_redirect(true); }
        // Nobody keeps such a window on top for us.
        gtk::glib::timeout_add_local(Duration::from_millis(500), move || {
            if let Some(g) = w.window().filter(|_| w.is_visible()) { g.raise(); }
            gtk::glib::ControlFlow::Continue
        });
    }

    let app = app.clone();
    thread::spawn(move || follow(app));
    Ok(())
}

fn store(app: &AppHandle) -> tauri::Result<PathBuf> { Ok(app.path().app_config_dir()?.join("pengaturan.json")) }
fn prefs_of(app: &AppHandle) -> Value { app.state::<Prefs>().0.lock().unwrap().clone() }
fn merge(into: &mut Value, change: Value) {
    if let (Some(a), Value::Object(b)) = (into.as_object_mut(), change) { a.extend(b); }
}

#[tauri::command]
fn ambil(prefs: State<Prefs>) -> Value { prefs.0.lock().unwrap().clone() }
#[tauri::command]
fn simpan(app: AppHandle, change: Value) { save(&app, change); }

fn save(app: &AppHandle, change: Value) {
    merge(&mut app.state::<Prefs>().0.lock().unwrap(), change);
    let written = store(app).map_err(|e| e.to_string()).and_then(|file| {
        if let Some(dir) = file.parent() { fs::create_dir_all(dir).map_err(|e| e.to_string())?; }
        fs::write(file, prefs_of(app).to_string()).map_err(|e| e.to_string())
    });
    if let Err(e) = written { eprintln!("Pengaturan tidak tersimpan: {e}"); }
    dress(app);
}

fn tell(app: &AppHandle, message: Value) {
    if let Some(w) = app.get_webview_window("hewan") { let _ = w.eval(format!("window.kursor && kursor({message})")); }
}

fn dress(app: &AppHandle) {
    let p = prefs_of(app);
    let (on, who) = (p["aktif"] == true, p["karakter"].as_u64().unwrap_or(0));
    if let Some(w) = app.get_webview_window("hewan") {
        let _ = if on { w.show() } else { w.hide() };
        #[cfg(not(target_os = "linux"))]
        let _ = w.set_ignore_cursor_events(true);
    }
    let colour = p["warna"][who.to_string()].as_str().unwrap_or("");
    tell(app, json!(["skin", who, colour, p["ukuran"]]));
    let bar = app.state::<Bar>();
    let _ = bar.shown.set_checked(on);
    if let Some(icon) = app.asset_resolver().get(format!("gambar/{who}.png")).and_then(|a| Image::from_bytes(&a.bytes).ok()) { let _ = bar.tray.set_icon(Some(icon)); }
}

fn settings(app: &AppHandle) {
    if let Some(w) = app.get_webview_window("atur") { let _ = w.unminimize(); let _ = w.show(); let _ = w.set_focus(); return; }
    let app = app.clone();
    thread::spawn(move || { // on Windows, creating a window inside an event handler deadlocks
        let made = WebviewWindowBuilder::new(&app, "atur", WebviewUrl::App("popup.html".into()))
            .title("Kawan Kursor").inner_size(300., 390.).resizable(false).maximizable(false).center().initialization_script(STORAGE).build();
        if let Err(e) = made { eprintln!("Jendela pengaturan gagal dibuka: {e}"); }
    });
}

/// Passes the pointer on to the page, in the page's own coordinates.
fn follow(app: AppHandle) {
    let (send, mouse) = mpsc::channel();
    #[cfg(any(windows, target_os = "linux"))]
    hook::listen(send.clone());
    let _keep = send; // without a hook the channel stays open and the animal still follows the pointer
    let (mut last, mut screen) = (None, None);
    loop {
        let event = mouse.recv_timeout(Duration::from_millis(16)).ok();
        if prefs_of(&app)["aktif"] != true { continue; }
        let Ok(p) = app.cursor_position() else { continue };
        if event.is_none() && last == Some(p) { continue; }
        let Some((x, y)) = place(&app, p, &mut screen) else { continue };
        if last != Some(p) { tell(&app, json!(["move", x, y])); }
        last = Some(p);
        match event {
            Some(Mouse::Down(b)) => tell(&app, json!(["down", x, y, b])),
            Some(Mouse::Up) => tell(&app, json!(["up"])),
            Some(Mouse::Wheel(d)) => tell(&app, json!(["wheel", d])),
            None => {}
        }
    }
}

/// Moves the overlay to the screen that holds the pointer and returns the position inside it.
fn place(app: &AppHandle, p: PhysicalPosition<f64>, screen: &mut Option<Monitor>) -> Option<(f64, f64)> {
    let (w, m) = (app.get_webview_window("hewan")?, app.monitor_from_point(p.x, p.y).ok()??);
    let moved = screen.as_ref().map_or(true, |s| s.position() != m.position() || s.size() != m.size());
    // Windows resizes the window by itself between screens of different scale; a Linux window manager may nudge it, and arguing with that on every move would never end.
    if moved || cfg!(windows) && (w.outer_position().ok()? != *m.position() || w.outer_size().ok()? != *m.size()) {
        let _ = w.set_position(*m.position()); let _ = w.set_size(*m.size());
    }
    let (at, scale) = (if cfg!(windows) { *m.position() } else { w.inner_position().ok()? }, m.scale_factor());
    *screen = Some(m);
    Some(((p.x - at.x as f64) / scale, (p.y - at.y as f64) / scale))
}

/// Clicks and scrolling, wherever they happen. Only mouse buttons are asked for, never the keyboard.
#[cfg(target_os = "linux")]
mod hook {
    use super::Mouse;
    use std::{error::Error, sync::mpsc::Sender, thread};
    use x11rb::{connection::Connection, protocol::{xinput::{ConnectionExt, Device, EventMask, XIEventMask}, Event}};

    pub fn listen(out: Sender<Mouse>) {
        thread::spawn(move || if let Err(e) = hear(out) { eprintln!("Klik dan gulir tidak terbaca: {e}") });
    }

    fn hear(out: Sender<Mouse>) -> Result<(), Box<dyn Error>> {
        let (c, screen) = x11rb::connect(None)?;
        c.xinput_xi_query_version(2, 2)?.reply()?;
        let mask = EventMask { deviceid: Device::ALL_MASTER.into(), mask: vec![XIEventMask::RAW_BUTTON_PRESS | XIEventMask::RAW_BUTTON_RELEASE] };
        c.xinput_xi_select_events(c.setup().roots[screen].root, &[mask])?.check()?;
        loop {
            out.send(match c.wait_for_event()? { // X counts 1 left, 2 middle, 3 right, 4 wheel up, 5 wheel down
                Event::XinputRawButtonPress(e) => match e.detail { b @ 1..=3 => Mouse::Down(b as u8 - 1), 4 => Mouse::Wheel(-100.), 5 => Mouse::Wheel(100.), _ => continue },
                Event::XinputRawButtonRelease(e) if e.detail <= 3 => Mouse::Up,
                _ => continue,
            })?;
        }
    }
}

/// Clicks and scrolling, wherever they happen. Only the mouse is hooked, never the keyboard.
#[cfg(windows)]
mod hook {
    use super::Mouse;
    use std::{ptr::null_mut, sync::{mpsc::Sender, OnceLock}, thread};
    use windows_sys::Win32::{Foundation::{LPARAM, LRESULT, WPARAM}, UI::WindowsAndMessaging::*};

    static OUT: OnceLock<Sender<Mouse>> = OnceLock::new();

    pub fn listen(out: Sender<Mouse>) {
        let _ = OUT.set(out);
        thread::spawn(|| unsafe {
            if SetWindowsHookExW(WH_MOUSE_LL, Some(heard), null_mut(), 0).is_null() { return eprintln!("Klik dan gulir tidak terbaca"); }
            let mut m: MSG = std::mem::zeroed();
            while GetMessageW(&mut m, null_mut(), 0, 0) > 0 {} // the hook is called from inside this wait
        });
    }

    unsafe extern "system" fn heard(code: i32, kind: WPARAM, info: LPARAM) -> LRESULT {
        if code >= 0 {
            let event = match kind as u32 {
                WM_LBUTTONDOWN => Some(Mouse::Down(0)),
                WM_MBUTTONDOWN => Some(Mouse::Down(1)),
                WM_RBUTTONDOWN => Some(Mouse::Down(2)),
                WM_LBUTTONUP | WM_MBUTTONUP | WM_RBUTTONUP => Some(Mouse::Up),
                WM_MOUSEWHEEL => { // 120 per notch, up is positive; the DOM has 100 per notch, down is positive
                    let turn = ((*(info as *const MSLLHOOKSTRUCT)).mouseData >> 16) as u16 as i16;
                    Some(Mouse::Wheel(-(turn as f64) / 1.2))
                }
                _ => None,
            };
            if let (Some(event), Some(out)) = (event, OUT.get()) { let _ = out.send(event); }
        }
        CallNextHookEx(null_mut(), code, kind, info)
    }
}
