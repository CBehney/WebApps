# Vape Tracker PWA

A minimal Progressive Web App (PWA) that allows users to track their vaping sessions. The app works offline and can be installed on the home screen of iOS devices.

## Features

- **Simple Tracking**: One-tap logging of vaping sessions
- **Offline Support**: Works without internet connection after first load
- **Local Storage**: All data is stored locally using IndexedDB
- **Statistics**: View daily, weekly, and total session counts
- **History**: Scrollable list of all recorded sessions
- **Delete Sessions**: Remove individual sessions from history
- **PWA Ready**: Can be installed on home screen for easy access

## Installation on iOS

1. **Open Safari** on your iPhone
2. **Navigate** to the Vape Tracker website
3. **Tap the Share button** (square with arrow pointing up)
4. **Select "Add to Home Screen"**
5. **Customize the name** if desired
6. **Tap "Add"**

The app will now appear on your home screen and work like a native app!

## How to Use

1. **Log a Session**: Tap the "I vaped again" button to record a new vaping session
2. **View Statistics**: See your daily, weekly, and total session counts at the top
3. **Browse History**: Scroll through your recent sessions below
4. **Delete Sessions**: Tap the "×" button to remove individual sessions

## Technical Details

- **Framework**: Vanilla JavaScript with ES6+ features
- **Storage**: IndexedDB for local data persistence
- **Offline**: Service Worker for caching and offline functionality
- **Design**: Mobile-first responsive design with CSS Grid/Flexbox
- **Icons**: SVG-based icon system with multiple PNG sizes

## File Structure

```
_VapeTracker_Website/
├── index.html          # Main HTML file
├── app.js              # Application logic
├── sw.js               # Service Worker
├── manifest.json       # PWA manifest
├── icons/              # App icons
│   ├── icon.svg        # Source SVG icon
│   └── icon-192x192.png # Generated PNG icons
├── generate-icons.ps1  # PowerShell script to generate icons
└── README.md           # This file
```

## Generating Icons

To generate the PNG icons needed for the PWA manifest:

1. **Install Inkscape** (recommended) or ImageMagick
2. **Run the PowerShell script**: `.\generate-icons.ps1`
3. **Verify** that PNG files are created in the `icons/` directory

## Browser Support

- **iOS Safari**: Full support with home screen installation
- **Chrome**: Full PWA support
- **Firefox**: Full PWA support
- **Edge**: Full PWA support

## Offline Functionality

The app uses a Service Worker to cache essential files:
- HTML, CSS, and JavaScript files
- App icons and manifest
- Works offline after the first visit

## Data Privacy

- All data is stored locally on your device
- No data is sent to external servers
- Data persists between app sessions
- Clear browser data to remove all tracking information

## Customization

You can customize the app by modifying:
- Colors in the CSS variables
- Icon designs in the SVG file
- App name and description in the manifest
- Statistics calculations in the JavaScript

## Troubleshooting

**App won't install on home screen:**
- Ensure you're using Safari on iOS
- Check that the manifest.json file is accessible
- Verify all icon files exist

**Offline functionality not working:**
- Check that the service worker is registered
- Clear browser cache and reload
- Verify HTTPS is enabled (required for service workers)

**Data not persisting:**
- Check IndexedDB support in your browser
- Clear browser data and try again
- Ensure you're not in private/incognito mode

## Development

To run locally:
1. **Start a local server** (required for service workers)
2. **Open in browser** and test functionality
3. **Use browser dev tools** to debug service worker
4. **Test offline mode** by disabling network

## License

This project is open source and available under the MIT License. 