# Quick Setup Guide

## Step 1: Install Dependencies

```bash
npm install
```

## Step 2: Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Enable the following services:
   - **Authentication**: Go to Authentication > Sign-in method > Enable Email/Password
   - **Firestore Database**: Create a database in test mode (we'll add security rules later)
   - **Storage**: Enable Firebase Storage

4. Get your Firebase config:
   - Go to Project Settings > General
   - Scroll down to "Your apps" section
   - Click on the web icon (`</>`) to add a web app
   - Copy the Firebase configuration object

5. Create `.env.local` file in the root directory:
```env
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key_here
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your_auth_domain_here
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your_project_id_here
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your_storage_bucket_here
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_messaging_sender_id_here
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id_here
```

## Step 3: Firestore Security Rules

Go to Firestore Database > Rules and paste:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /portfolio/{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    match /contacts/{document=**} {
      allow read: if request.auth != null;
      allow write: if true;
    }
  }
}
```

## Step 4: Storage Rules

Go to Storage > Rules and paste:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /portfolio/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Step 5: Create Admin Account

1. Go to Authentication > Users
2. Click "Add user"
3. Enter your email and password
4. Save these credentials - you'll use them to log into `/admin`

## Step 6: Run the Development Server

```bash
npm run dev
```

Visit [http://localhost:3000](http://localhost:3000) to see your portfolio!

## Step 7: Access Admin Panel

1. Navigate to [http://localhost:3000/admin](http://localhost:3000/admin)
2. Log in with your Firebase admin credentials
3. Start adding portfolio items!

## Troubleshooting

### Images not loading?
- Make sure Firebase Storage is enabled
- Check that Storage rules allow read access
- Verify image URLs in Firestore are correct

### Can't log into admin?
- Verify Authentication is enabled with Email/Password
- Check that you created a user in Firebase Authentication
- Make sure `.env.local` has correct Firebase config

### Build errors?
- Make sure all dependencies are installed: `npm install`
- Check that Node.js version is 18 or higher
- Clear `.next` folder and rebuild: `rm -rf .next && npm run build`

## Next Steps

- Customize colors in `tailwind.config.js`
- Update profile information in components
- Add your social media links in `components/Contact.tsx` and `components/Footer.tsx`
- Deploy to Vercel, Netlify, or your preferred hosting platform
