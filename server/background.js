// Push server ko background mein chalata hai (bina window ke).
//   npm run background  -> abhi shuru karo
//   npm run stop        -> band karo
// Windows login par bhi yahi file chalti hai. Log: server/push.log

const fs = require('fs');
const path = require('path');
const net = require('net');
const { spawn } = require('child_process');
const { LOCK_PORT, STOP_CODE } = require('./lock');

const logFile = path.join(__dirname, 'push.log');
const mode = process.argv[2];

if (mode === 'stop') {
  const socket = net.connect(LOCK_PORT, '127.0.0.1', () => socket.end('stop'));
  socket.on('close', (failed) => {
    if (!failed) console.log('Push server band kar diya.');
  });
  socket.on('error', () => console.log('Push server chal hi nahi raha.'));
} else if (mode === 'loop') {
  run();
} else {
  // Alag, chhupa hua process banao aur khud band ho jao
  spawn(process.execPath, [__filename, 'loop'], {
    cwd: __dirname,
    detached: true,
    windowsHide: true,
    stdio: 'ignore',
  }).unref();
  console.log('Push server background mein shuru. Log: server/push.log');
}

function run() {
  // Log bohat bara na ho: 1 MB ke baad naya shuru
  const big = fs.existsSync(logFile) && fs.statSync(logFile).size > 1024 * 1024;
  const log = fs.openSync(logFile, big ? 'w' : 'a');
  fs.writeSync(log, `\n--- ${new Date().toLocaleString()} ---\n`);
  const child = spawn(process.execPath, [path.join(__dirname, 'index.js')], {
    cwd: __dirname,
    windowsHide: true,
    stdio: ['ignore', log, log],
  });
  child.on('exit', (code) => {
    fs.closeSync(log);
    if (code === STOP_CODE) return; // khud band kiya, ya pehle se chal raha hai
    setTimeout(run, 10000); // crash ya internet masla: 10 second baad dobara
  });
}
