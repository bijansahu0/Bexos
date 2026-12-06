// Bexos common helpers (Firebase init, auth, small utils)
const $ = s => document.querySelector(s);
const esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const ld = (k, d) => { try { const v = localStorage.getItem(k); return v ? JSON.parse(v) : d; } catch(e){ return d; } };
const sv = (k, v) => { try { localStorage.setItem(k, JSON.stringify(v)); } catch(e){} };
function toast(msg){
  const t = $('#toast'); if(!t) return;
  t.textContent = msg; t.className = 's';
  clearTimeout(toast.t); toast.t = setTimeout(() => t.className = '', 2600);
}

const STATUS = {placed:'Order placed', accepted:'Preparing', ready:'Ready for pickup', picked:'Out for delivery', delivered:'Delivered', cancelled:'Cancelled'};
const fmtTime = t => { try { return new Date(t).toLocaleString('en-IN', {dateStyle:'short', timeStyle:'short'}); } catch(e){ return ''; } };
const sortNew = a => a.sort((x, y) => (y.createdAt || 0) - (x.createdAt || 0));

let auth = null, db = null;
const CFG = window.FIREBASE_CONFIG || {};
const NOFB = (typeof firebase === 'undefined');
const NOCFG = !CFG.apiKey || String(CFG.apiKey).indexOf('PASTE') === 0 || String(CFG.projectId).indexOf('PASTE') === 0;
if(!NOFB && !NOCFG){
  firebase.initializeApp(CFG);
  auth = firebase.auth();
  db = firebase.firestore();
  try { db.settings({experimentalAutoDetectLongPolling: true, merge: true}); } catch(e){}
}
function needConfig(){
  if(!NOFB && !NOCFG) return false;
  document.body.innerHTML = '<div class="pg" style="max-width:430px;margin:0 auto"><h1>⚙️ Setup baaki hai</h1><div class="box">' +
    (NOFB ? 'Firebase load nahi hua. Internet check karein.' :
     'assets/firebase-config.js me apni Firebase <b>Web app</b> config paste karein, phir dobara build karein.') + '</div></div>';
  return true;
}

function currentUser(){
  return new Promise(res => { const un = auth.onAuthStateChanged(u => { un(); res(u); }); });
}
async function loadProfile(uid){
  const d = await db.collection('users').doc(uid).get();
  if(!d.exists) throw new Error('Profile nahi mila');
  return Object.assign({uid}, d.data());
}
async function signUp(o){
  const c = await auth.createUserWithEmailAndPassword(o.email, o.pass);
  const prof = {name:o.name, email:o.email, phone:o.phone || '', role:o.role, createdAt:Date.now()};
  await db.collection('users').doc(c.user.uid).set(prof);
  return Object.assign({uid:c.user.uid}, prof);
}
async function signIn(email, pass){
  const c = await auth.signInWithEmailAndPassword(email, pass);
  return loadProfile(c.user.uid);
}
function authErr(e){
  const m = {
    'auth/email-already-in-use':'Is email se account pehle se hai. Log In karein.',
    'auth/invalid-email':'Sahi email address daalein.',
    'auth/weak-password':'Password kam se kam 6 characters ka rakhein.',
    'auth/wrong-password':'Email ya password galat hai.',
    'auth/user-not-found':'Email ya password galat hai.',
    'auth/invalid-credential':'Email ya password galat hai.',
    'auth/invalid-login-credentials':'Email ya password galat hai.',
    'auth/network-request-failed':'Internet nahi chal raha. Check karein.',
    'auth/too-many-requests':'Bahut koshish ho gayi, thodi der baad try karein.',
    'auth/operation-not-allowed':'Firebase me Email/Password sign-in ON karein.',
    'permission-denied':'Firestore rules paste/publish nahi hue.'
  };
  return m[e && e.code] || ('Error: ' + ((e && (e.code || e.message)) || 'unknown'));
}
const validEmail = e => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(e);
