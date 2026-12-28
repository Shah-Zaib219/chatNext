// Ek waqt mein sirf ek push server chale, warna har message ki do notifications jayengi.
// Is ke liye ek local port le kar rakhte hain (sirf isi PC se khulta hai).
const net = require('net');

const LOCK_PORT = 47821;
const STOP_CODE = 2;

function takeLock() {
  return new Promise((resolve, reject) => {
    const server = net.createServer((socket) => {
      socket.on('error', () => {});
      socket.once('data', (data) => {
        if (data.toString() !== 'stop') return socket.destroy();
        console.log('Stop ka hukum mila, band ho raha hai.');
        process.exit(STOP_CODE);
      });
    });
    server.once('error', (e) => {
      if (e.code !== 'EADDRINUSE') return reject(e);
      console.log('Push server pehle se chal raha hai. Band karne ke liye: npm run stop');
      process.exit(STOP_CODE);
    });
    server.listen(LOCK_PORT, '127.0.0.1', resolve);
  });
}

module.exports = { LOCK_PORT, STOP_CODE, takeLock };
