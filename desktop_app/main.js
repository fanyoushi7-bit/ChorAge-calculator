const path = require('path');
const { spawn } = require('child_process');
const { app, BrowserWindow, dialog } = require('electron');

let backendProcess;

const resolveFrontendEntry = () => {
    if (app.isPackaged) {
        return path.join(process.resourcesPath, 'frontend', 'index.html');
    }
    return path.resolve(__dirname, '..', 'frontend', 'index.html');
};

const resolveBackendPath = () => {
    if (app.isPackaged) {
        return path.join(process.resourcesPath, 'backend');
    }
    return path.resolve(__dirname, '..', 'backend');
};

const resolveConfigPath = () => {
    if (app.isPackaged) {
        return path.join(process.resourcesPath, 'config');
    }
    return path.resolve(__dirname, '..', 'config');
};

const createMainWindow = () => {
    const mainWindow = new BrowserWindow({
        width: 1280,
        height: 900,
        webPreferences: {
            preload: path.join(__dirname, 'preload.js'),
        },
    });

    const indexPath = resolveFrontendEntry();
    mainWindow.loadFile(indexPath).catch(err => {
        console.error('Failed to load frontend:', err);
        dialog.showErrorBox('加载前端失败', `无法加载 ${indexPath}\n错误：${err.message}`);
    });
};

const startBackendServer = () => {
    const backendDir = resolveBackendPath();
    const configDir = resolveConfigPath();
    const pythonCmd = process.env.BIOAGE_PYTHON || 'python';
    const apiPort = process.env.API_PORT || '8000';
    const args = ['-m', 'uvicorn', 'app:app', '--host', '127.0.0.1', '--port', apiPort];

    backendProcess = spawn(pythonCmd, args, {
        cwd: backendDir,
        env: {
            ...process.env,
            PYTHONUNBUFFERED: '1',
            BIOAGE_PRIVATE_CONFIG_DIR: process.env.BIOAGE_PRIVATE_CONFIG_DIR || configDir,
        },
        stdio: 'inherit',
        shell: process.platform === 'win32',
    });

    backendProcess.on('error', (err) => {
        console.error('Backend failed to start:', err);
        dialog.showErrorBox('启动后端失败', `请确认 Python 及依赖已安装。\n命令: ${pythonCmd} ${args.join(' ')}\n错误：${err.message}`);
    });

    backendProcess.on('exit', (code, signal) => {
        console.log(`Backend exited (code=${code}, signal=${signal})`);
    });
};

const stopBackendServer = () => {
    if (backendProcess && !backendProcess.killed) {
        backendProcess.kill();
        backendProcess = null;
    }
};

app.whenReady().then(() => {
    startBackendServer();
    createMainWindow();

    app.on('activate', () => {
        if (BrowserWindow.getAllWindows().length === 0) {
            createMainWindow();
        }
    });
});

app.on('window-all-closed', () => {
    if (process.platform !== 'darwin') {
        app.quit();
    }
});

app.on('before-quit', () => {
    stopBackendServer();
});
