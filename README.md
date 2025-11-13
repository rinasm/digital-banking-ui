# MyTodoApp - SnapTest SDK Integration Demo

## ✅ Project Created Successfully!

This is a simple SwiftUI Todo app integrated with **SnapTest SDK** for automated test recording.

---

## 📂 Project Structure

```
MyTodoApp/
├── MyTodoApp.xcodeproj/          # Xcode project file
│   └── project.pbxproj            # Project configuration (SDK already linked!)
└── MyTodoApp/
    ├── MyTodoAppApp.swift         # App entry point (SDK initialized here!)
    ├── ContentView.swift          # Main UI (with accessibility IDs)
    ├── Assets.xcassets/           # App assets
    └── Info.plist                 # App configuration
```

---

## 🚀 How to Build & Run

### Step 1: Open in Xcode

```bash
open ~/works/IOS/MyTodoApp/MyTodoApp.xcodeproj
```

**OR** Double-click the project file in Finder.

### Step 2: Wait for Package Resolution

- Xcode will automatically resolve the **SnapTestSDK** package
- Look for: "Fetching package from local path..."
- Wait for "Package resolution complete" (usually 10-30 seconds)

### Step 3: Select Your Device

- **For Simulator**: Select "iPhone 15 Pro" or any simulator
- **For Physical Device**: Connect your iPhone and select it

### Step 4: Build & Run

- Press **Cmd+R** or click the ▶️ Play button
- Xcode will build the app (~30 seconds first time)
- App launches on device/simulator

### Step 5: Check Console Logs

In Xcode's console, you should see:

```
🔵 [MyTodoApp] Initializing SnapTest SDK...
✅ [MyTodoApp] SnapTest SDK initialized successfully
🔵 [WebSocketManager] Connecting to ws://localhost:8080...
🟢 [WebSocketManager] Connected: ...
🤝 [WebSocketManager] Handshake completed
```

---

## 🎯 Features

The app includes:

- ✅ **Add todos** - Tap the "Add Todo" button
- ✅ **Complete todos** - Tap the checkbox
- ✅ **Delete todos** - Swipe left or use Edit mode
- ✅ **Accessibility IDs** - All interactive elements have identifiers for testing

### Accessibility IDs

```swift
- "addTodoButton"          // Add new todo button
- "todoCheckbox_{id}"      // Toggle completion
- "todoTitle_{id}"         // Todo text
- "editButton"             // Edit mode button
- "newTodoTextField"       // Text input in dialog
- "confirmAddButton"       // Confirm add in dialog
- "cancelButton"           // Cancel add in dialog
```

---

## 🧪 Testing with SnapTest

### 1. Ensure Desktop App is Running

Your SnapTest desktop app should already be running from `npm run dev`. Look for:

```
🟢 [WebSocket Server] Listening on ws://localhost:8080
```

### 2. Launch MyTodoApp

- Build and run the app (Cmd+R)
- App connects automatically to desktop

### 3. Check Desktop UI

In the SnapTest desktop app, you should see:

```
📱 SDK Connected - MyTodoApp
```

### 4. Start Recording

- Click "Start Recording" in desktop app
- Interact with MyTodoApp (tap buttons, add todos, etc.)
- All events captured in real-time!

### 5. Verify Events

Desktop console should show:

```
📱 [SDK] Event received: tap at (187, 432)
👆 Tap on Add Todo
```

---

## 🐛 Troubleshooting

### SDK Not Connecting

**Symptom**: No "SDK Connected" badge in desktop

**Check**:
1. Desktop app is running: `npm run dev`
2. MyTodoApp console shows: `🔵 [MyTodoApp] Initializing SnapTest SDK...`
3. Port 8080 is not blocked by firewall

**Fix**:
- Restart desktop app
- Rebuild MyTodoApp (Cmd+Shift+K, then Cmd+B)

### Build Errors

**Common issues**:

1. **"Cannot find 'SnapTestSDK' in scope"**
   - Wait for package resolution to complete
   - Clean build folder: Product → Clean Build Folder
   - Rebuild: Cmd+B

2. **"Missing Starscream dependency"**
   - Package.swift already includes Starscream
   - Xcode will auto-download it
   - Check internet connection

3. **Code signing errors**
   - Select your development team in: Target → Signing & Capabilities
   - Or use "Automatically manage signing"

---

## 📱 Running on Physical Device

### Requirements

- iPhone with iOS 15.0+
- Connected via USB or WiFi
- Same network as Mac running SnapTest

### Update Server URL for Physical Device

If using WiFi, find your Mac's IP address:

```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

Then update `MyTodoAppApp.swift`:

```swift
// Change from:
SnapTest.shared.start(serverURL: "ws://localhost:8080")

// To (use your Mac's IP):
SnapTest.shared.start(serverURL: "ws://192.168.1.100:8080")
```

---

## ✨ What Happens When Recording

1. **User taps "Add Todo" button**
   ```
   → SDK captures tap at (187, 432)
   → Finds button element with ID "addTodoButton"
   → Sends to desktop via WebSocket
   → Desktop shows: "Tap on Add Todo"
   ```

2. **User types in text field**
   ```
   → SDK captures text input
   → Element: "newTodoTextField"
   → Desktop shows: "Type 'Buy milk'"
   ```

3. **User confirms**
   ```
   → SDK captures tap on "confirmAddButton"
   → Desktop shows: "Tap on Add"
   ```

4. **All events saved to recording session**
   - Can export to Playwright code
   - Can replay in CI/CD
   - Full element selectors preserved

---

## 🎉 Success Indicators

Recording is working when you see:

- ✅ Purple "SDK Connected" badge in desktop app
- ✅ Console logs: `🟢 [SnapTest SDK] Connected to desktop app`
- ✅ Events appear in desktop UI in real-time
- ✅ Element names show correctly (e.g., "Add Todo", not just coordinates)

---

## 📚 Next Steps

1. **Test recording** - Try all app features
2. **Generate code** - Export to Playwright
3. **Run tests** - Execute in CI/CD
4. **Integrate more apps** - Add SDK to other iOS apps

---

**Happy Testing! 🚀**
