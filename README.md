# Bexos Customer
1. Edit `assets/firebase-config.js` (Firebase Console > Project settings > Web app).
2. Enable Auth > Email/Password; create Firestore; publish `firestore.rules`.
3. Replace `assets/qr.jpg` with your UPI QR.
4. Push to GitHub, build with Codemagic (`codemagic.yaml`).
Items: docs in `items` need `name, price, category, section ("food"|"grocery"), status "approved"`, optional `emoji`/`imageUrl`.
