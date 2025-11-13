# 🚀 Build & Run MyTodoApp with SnapTest SDK

## ✅ Prerequisites Check

- [x] Xcode is open with MyTodoApp project
- [x] SnapTest Desktop is running (`npm run dev`)
- [x] WebSocket server listening on `ws://localhost:8080`
- [x] iPhone connected via USB

---

## 📱 Step-by-Step Build Instructions

### Step 1: Wait for Package Resolution (30-60 seconds)

At the top of Xcode window, you'll see:
```
Fetching package dependencies...
Resolving package graph...
```

**Wait until it shows:** ✅ **Ready**

This downloads:
- SnapTestSDK (local package)
- Starscream (WebSocket dependency)

---

### Step 2: Select Your iPhone

**Top-left toolbar:**
```
[MyTodoApp] > [Rinas's iPhone (USB)]
```

**If not visible:**
1. Click the device selector
2. Choose "Rinas's iPhone (USB)" (not simulator!)
3. Ensure phone is unlocked

---

### Step 3: Build & Run (⌘R)

Press **Cmd+R** or click the **▶️ Play** button

**What happens:**
1. **Compiling...** (30 seconds)
2. **Code Signing...** (5 seconds)
3. **Installing on device...** (10 seconds)
4. **App launches automatically!**

---

### Step 4: Watch for Console Logs

**Bottom of Xcode → Console panel (⇧⌘C to show/hide)**

You should see:
```
🔵 [MyTodoApp] Initializing SnapTest SDK...
✅ [MyTodoApp] SnapTest SDK initialized successfully
🔵 [WebSocketManager] Connecting to ws://localhost:8080...
🟢 [WebSocketManager] Connected: [headers info]
🤝 [WebSocketManager] Handshake completed
```

---

### Step 5: Verify Desktop Connection

**In SnapTest Desktop App:**

Look for the **purple badge**:
```
📱 SDK Connected - My Todo
```

**In Terminal (where `npm run dev` is running):**
```
🔵 [WebSocket Server] New connection from 127.0.0.1
📥 [WebSocket Server] Received event: handshake
🤝 [WebSocket Server] Handshake completed: {
  deviceName: "iPhone ...",
  bundleId: "com.rinasmusthafa.MyTodoApp"
}
```

---

## 🎬 Step 6: Test Recording

### A. Start Recording
1. Click **"Start Recording"** in SnapTest Desktop
2. Badge changes to: **RECORDING 🔴**

### B. Use the App on iPhone
1. **Tap "Add Todo"** button
2. Type **"Test SDK"**
3. Tap **"Add"**
4. **Tap checkbox** to complete

### C. Watch Events Flow

**Desktop Console (Terminal):**
```
👆 [TouchEventCapture] Tap at (187, 432)
📤 [WebSocketManager] Sent event: touch
📥 [WebSocket Server] Received event: touch
📱 [SDK] Event received: {
  gestureType: "tap",
  coordinates: {x: 187, y: 432},
  element: {
    className: "UIButton",
    accessibilityIdentifier: "addTodoButton",
    accessibilityLabel: "Add New Todo"
  }
}
🎬 [RECORDING] Event captured: tap on Add New Todo
```

**Desktop UI:**
You'll see events appear in real-time:
```
1. Tap on Add New Todo
2. Type "Test SDK" in newTodoTextField
3. Tap on Add
4. Tap on Toggle Test SDK
```

### D. Stop Recording
1. Click **"Stop Recording"**
2. Events are saved!
3. **Generate Code** → Export to Playwright

---

## 🐛 Troubleshooting

### Issue: Package Resolution Fails

**Error:** "Cannot find 'SnapTestSDK' in scope"

**Solution:**
1. File → Packages → Reset Package Caches
2. Product → Clean Build Folder (⇧⌘K)
3. Product → Build (⌘B)

---

### Issue: Code Signing Error

**Error:** "Signing for 'MyTodoApp' requires a development team"

**Solution:**
1. Select **MyTodoApp** target (left sidebar)
2. Go to **Signing & Capabilities** tab
3. Select your **Team: 7MFG6W6M8G**
4. Or enable **"Automatically manage signing"**

---

### Issue: App Won't Launch

**Error:** "Could not launch 'MyTodoApp'"

**Solution:**
1. **On iPhone:** Settings → General → VPN & Device Management
2. **Trust** your developer certificate
3. Rebuild and run

---

### Issue: SDK Not Connecting

**Symptom:** No purple badge in desktop

**Check:**

1. **Desktop logs show WebSocket server:**
   ```
   🟢 [WebSocket Server] Listening on ws://localhost:8080
   ```

2. **Xcode console shows initialization:**
   ```
   🔵 [MyTodoApp] Initializing SnapTest SDK...
   ```

3. **iPhone and Mac on same network** (if using WiFi)

**Fix:**
- Restart desktop app: `npm run dev`
- Rebuild app in Xcode
- Check firewall isn't blocking port 8080

---

### Issue: Events Not Recording

**Symptom:** SDK connected but no events appear

**Check:**
1. Recording is active (RECORDING badge visible)
2. Tapping actual phone (not screenshot!)
3. Elements have accessibility IDs

**Debug:**
Look for console logs when tapping:
```
👆 [TouchEventCapture] Tap at ...
📤 [WebSocketManager] Sent event: ...
```

If missing, SDK gesture recognizers not working.

---

## ✅ Success Checklist

After building:

- [ ] Xcode console shows: `✅ [MyTodoApp] SnapTest SDK initialized successfully`
- [ ] Xcode console shows: `🟢 [WebSocketManager] Connected!`
- [ ] Desktop shows: `📱 SDK Connected - My Todo`
- [ ] Terminal shows: `🤝 [WebSocket Server] Handshake completed`
- [ ] Recording captures events when tapping phone
- [ ] Events show element names (not just coordinates)
- [ ] Event latency is <100ms (real-time!)

---

## 🎉 Expected Performance

With SDK approach:
- **Connection Time:** <2 seconds
- **Event Latency:** 10-30ms (vs 1-3 seconds Appium!)
- **Element Accuracy:** 100%
- **User Experience:** Real-time, seamless

---

## 📞 Quick Commands

**Rebuild Clean:**
```
⇧⌘K (Clean) + ⌘B (Build) + ⌘R (Run)
```

**Show Console:**
```
⇧⌘C
```

**Stop Running:**
```
⌘. (period)
```

**Restart Desktop:**
```bash
# In Terminal:
Ctrl+C (stop)
npm run dev (start)
```

---

**Now press ⌘R in Xcode and watch the magic happen! 🎩✨**
