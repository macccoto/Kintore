const { app, BrowserWindow, globalShortcut, shell, Tray, Menu, nativeImage } = require('electron');
const path = require('path');

let mainWindow;
let tray;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1280,
    height: 900,
    minWidth: 900,
    minHeight: 600,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
    },
    titleBarStyle: process.platform === 'darwin' ? 'hiddenInset' : 'default',
    backgroundColor: '#080810',
    show: false,
    title: 'WORKOUT.SHEET',
    icon: path.join(__dirname, 'assets', 'icon.png'),
  });

  mainWindow.loadFile('index.html');

  // YouTubeリンクをデフォルトブラウザで開く
  mainWindow.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://www.youtube.com') || url.startsWith('https://youtu.be')) {
      shell.openExternal(url);
      return { action: 'deny' };
    }
    return { action: 'allow' };
  });

  // <a target="_blank"> のリンクもブラウザで開く
  mainWindow.webContents.on('will-navigate', (event, url) => {
    if (url !== mainWindow.webContents.getURL()) {
      event.preventDefault();
      shell.openExternal(url);
    }
  });

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
    mainWindow.focus();
  });

  mainWindow.on('close', (e) => {
    // macではドックから非表示にするだけ
    if (process.platform === 'darwin') {
      e.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.on('closed', () => { mainWindow = null; });
}

function createTray() {
  try {
    const iconPath = path.join(__dirname, 'assets', 'tray-icon.png');
    const icon = nativeImage.createFromPath(iconPath);
    tray = new Tray(icon.isEmpty() ? nativeImage.createEmpty() : icon);
  } catch {
    return; // アイコンなしでもOK
  }

  const menu = Menu.buildFromTemplate([
    { label: '🏋️  WORKOUT.SHEET を表示', click: () => { mainWindow?.show(); mainWindow?.focus(); } },
    { type: 'separator' },
    { label: '進捗をリセット', click: () => {
        mainWindow?.webContents.executeJavaScript('resetProgress()');
    }},
    { type: 'separator' },
    { label: '終了', click: () => { app.exit(0); } },
  ]);

  tray.setToolTip('WORKOUT.SHEET');
  tray.setContextMenu(menu);
  tray.on('click', () => {
    if (mainWindow?.isVisible()) { mainWindow.hide(); }
    else { mainWindow?.show(); mainWindow?.focus(); }
  });
}

app.whenReady().then(() => {
  createWindow();
  createTray();

  // Ctrl+Shift+G でウィンドウをどこからでも呼び出す
  globalShortcut.register('CommandOrControl+Shift+G', () => {
    if (!mainWindow) { createWindow(); return; }
    if (mainWindow.isVisible() && mainWindow.isFocused()) {
      mainWindow.hide();
    } else {
      mainWindow.show();
      mainWindow.focus();
    }
  });

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
    else mainWindow?.show();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

app.on('will-quit', () => {
  globalShortcut.unregisterAll();
});
