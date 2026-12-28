// ChatNest push server (local)
// Realtime Database mein nayi notification aaye to receiver ke phone par push bhejta hai.
//
// Chalane ke liye:  cd server  ->  npm install (sirf pehli dafa)  ->  npm start
// Jab tak yeh chal raha hai tab tak push jayegi. Band: Ctrl+C
// Windows login par khud background mein chalta hai: dekhein background.js

const fs = require('fs');
const path = require('path');
const { initializeApp, cert } = require('firebase-admin/app');
const { getDatabase } = require('firebase-admin/database');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { takeLock } = require('./lock');

const DATABASE_URL =
  'https://sv-batch-1-default-rtdb.asia-southeast1.firebasedatabase.app';

// Admin key isi folder mein honi chahiye. Is file ko kabhi git par na dalein.
const keyFile = fs
  .readdirSync(__dirname)
  .find((name) => name.includes('firebase-adminsdk') && name.endsWith('.json'));
if (!keyFile) {
  console.error('Admin key nahi mili: server/ mein *firebase-adminsdk*.json rakhein');
  process.exit(1);
}

initializeApp({
  credential: cert(path.join(__dirname, keyFile)),
  databaseURL: DATABASE_URL,
});
const users = getFirestore().collection('users');
const notificationsRef = getDatabase().ref('notifications');

async function sendPush(receiverId, item) {
  const [receiver, sender] = await Promise.all([
    users.doc(receiverId).get(),
    users.doc(item.senderId).get(),
  ]);

  const token = receiver.get('fcmToken');
  if (!token) {
    console.log(`- ${receiverId}: token nahi hai (logged out?), push nahi bheji`);
    return;
  }

  try {
    await getMessaging().send({
      token,
      notification: {
        title: sender.get('name') || 'New message',
        body: String(item.text || ''),
      },
      data: { senderId: item.senderId }, // tap par isi ki chat khulti hai
      android: {
        priority: 'high',
        notification: { channelId: 'chat_messages' },
      },
    });
    console.log(`+ Push bheji: ${receiverId}`);
  } catch (e) {
    if (e.code === 'messaging/registration-token-not-registered') {
      // App uninstall ho chuki hai ya token purana hai
      await receiver.ref.update({ fcmToken: '' });
      console.log(`- ${receiverId}: token purana tha, hata diya`);
      return;
    }
    throw e;
  }
}

async function main() {
  await takeLock();

  // Jo notifications pehle se hain un ki push dobara nahi bhejni
  const old = new Set();
  const snapshot = await notificationsRef.once('value');
  snapshot.forEach((user) => {
    user.forEach((item) => {
      old.add(`${user.key}/${item.key}`);
    });
  });

  const onError = (e) => {
    console.error('Database error:', e.message);
    process.exit(1);
  };

  notificationsRef.on('child_added', (user) => {
    user.ref.on('child_added', (snap) => {
      if (old.has(`${user.key}/${snap.key}`)) return;
      const item = snap.val();
      if (!item || !item.senderId || item.read) return;
      sendPush(user.key, item).catch((e) =>
        console.error(`! ${user.key}: push fail:`, e.message),
      );
    }, onError);
  }, onError);

  console.log(`Push server chal raha hai (${old.size} purani notifications chhor di).`);
  console.log('Naye messages ka intezar... Band karne ke liye Ctrl+C');
}

main().catch((e) => {
  console.error('Server start nahi hua:', e.message);
  process.exit(1);
});
