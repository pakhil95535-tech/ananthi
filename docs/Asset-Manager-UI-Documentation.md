# Asset Manager Mobile UI Specification

Version: 1.0  
Owner: Product / Design  
Platforms: Flutter (iOS, Android)  
Code Reference: [lib/main.dart](file:///Users/nani/Documents/code/INV/avanthi/lib/main.dart)

## 1. Overview
- Purpose: Provide a clean, modern SaaS-style UI for uploading, managing, and viewing video/image assets securely.
- Design Goals: Red and white theme, rounded cards, soft shadows, modern typography, responsive mobile layout.
- IA (High-Level): Splash / Welcome → Login → Home Dashboard → Upload / Assets / Profile.

## 2. Design System
- Colors
  - Primary: `#E53935` (Red)
  - Background: `#FFFFFF` (White)
  - Surface: `#FFFFFF` with soft shadow
  - Accent elements: light reds (`#FFEBEE`, `#FFE5E5`)
  - Status / success chip: text `#E53935`, bg `#FFEBEE`
- Typography
  - Titles: weight 700; 22–28px
  - Body: weight 400–500; 14–16px
- Radius & Elevation
  - Cards/Tiles: 16–24 radius
  - Shadows: 2–8 blur radius for soft, subtle depth
- Components
  - Card, FilledButton, OutlinedButton, IconButton
  - TextField with icons and visibility toggle
  - Side Navigation Drawer (Dashboard, Upload Video, My Videos / Assets, Profile, Logout)

---

## 3. Screen: Splash / Welcome
### Description
Initial screen displayed on app launch. Shows the product logo centered on a clean white background with a minimal red progress indicator. Automatically transitions to Login after a minimum of 30 seconds.

### UI Components
- Centered Logo
  - Source: assets/avanthi.png
- Progress Indicator
  - LinearProgressIndicator with red color and light red track
- Background
  - White with ample negative space

### Actions / Navigation
- Auto-navigate → Login after 30 seconds

### UI Reference (Wireframe)
```
            (White background)
                [   LOGO   ]

           ────────────────
              progress
```

---

## 4. Screen: Login
### Description
Entry point with gradient background and centered card. Supports username/password with a terms agreement gate.

### UI Components
- Logo: Large logo image at top center (assets/avanthi.png)
- Form Card (rounded 24, elevated)
  - Title: “Sign In”
  - Subtitle: “Securely manage and upload your media.”
  - TextField: Username (leading person icon)
  - TextField: Password (leading lock icon, trailing visibility toggle)
  - Checkbox: “I agree to terms of service and privacy policy.”
  - Primary Button: “Start Recording” (disabled until checked)
  - Inline Link: “Don’t have an account? Signup”
  - Secondary Button: “View Public Timeline”

### Actions / Navigation
- Start Recording → Home Dashboard (if terms checked)
- Signup → Signup Screen
- View Public Timeline → Reserved (public feed)

### UI Reference (Wireframe)
```
[ Gradient Background ]
   ┌───────────────────────────────┐
   │  [Avanthi Institute  (AI)]   │
   │  Sign In                      │
   │  Securely manage...          │
   │  [ Username  (👤) ]          │
   │  [ Password  (🔒  👁) ]       │
   │  [☑] I agree...              │
   │  [ Start Recording ]         │
   │  Don't have an account? Signup
   │  [ View Public Timeline ]    │
   └───────────────────────────────┘
```

---

## 5. Screen: Home Dashboard
### Description
Primary landing after authentication with a large centered logo, a welcome message, and optional quick tiles. Navigation is via a side drawer.

### UI Components
- AppBar
  - Title: centered product logo
  - Trailing: Profile icon (quick access)
- Header Copy
  - Subtitle text describing secure upload/streaming
- Primary Tiles (rounded 20, soft shadows)
  - Upload Video (cloud upload icon, light red tile)
  - My Videos (folder/play icon, light red tile)
- Bottom Quick Bar
  - Profile / Upload / Assets icons in rounded container

### Actions / Navigation
- Upload Video → Upload Asset Screen
- My Videos → Assets Screen
- Quick Bar:
  - Profile → Profile Screen
  - Upload → Upload Asset Screen
  - Assets → Assets Screen

### UI Reference (Wireframe)
```
Home                         (profile)
Securely manage and upload your video assets...
┌───────────────────────────────────────────┐
│ [ Upload Video ]  →                      │
│ Drag and drop or select files...         │
└───────────────────────────────────────────┘
┌───────────────────────────────────────────┐
│ [ My Videos ] →                           │
│ Access and organize your library.        │
└───────────────────────────────────────────┘
[ (Profile)   (Upload)   (Assets) ]
```

---

## 6. Screen: Signup
### Description
Account creation screen with username, email, and password fields. Features logo at the top and red primary actions.

### UI Components
- Logo at top (assets/avanthi.png)
- Form Card
  - TextField: Username
  - TextField: Email
  - TextField: Password with visibility toggle
  - Primary Button: “Create Account”
  - Secondary Button: “Back to Login”

### Actions / Navigation
- Create Account → Returns to Login (demo flow)
- Back to Login → Login Screen

### UI Reference (Wireframe)
```
        [   LOGO   ]
   ┌───────────────────────┐
   │ Username  (👤)       │
   │ Email     (@)        │
   │ Password  (🔒  👁)    │
   │ [ Create Account ]    │
   │ [ Back to Login ]     │
   └───────────────────────┘
```

---

## 7. Screen: Profile
### Description
User profile with avatar, bio, quick actions, stats summary, and details list.

### UI Components
- AppBar: “Profile”
- Header Section
  - Avatar (circular)
  - Username
  - Bio text (2–3 lines)
  - Buttons: Edit Profile (tonal), Logout (outlined)
- Stats Row (3 cards)
  - Videos
  - Total Views
  - Uploads
- Details Card
  - Email (with icon)
  - Location (with icon)
  - Account Status (with verified icon)

### Actions / Navigation
- Edit Profile → Reserved (future profile edit view)
- Logout → Return flow (navigate back)

### UI Reference (Wireframe)
```
Profile
   (Avatar)
   AlexChen
   Video Content Manager...
 [ Edit Profile ]   [ Logout ]
 ┌─────┬───────────┬─────────┐
 │Vid. │ Views     │ Uploads │
 └─────┴───────────┴─────────┘
 ┌────────────────────────────┐
 │ Email        alex@...      │
 │ Location     San Francisco │
 │ Status       Verified      │
 └────────────────────────────┘
```

---

## 8. Screen: Upload Asset
### Description
Drag & drop–style tile for selecting a local file, with optional preview, and clear primary/secondary actions.

### UI Components
- AppBar: “Upload Asset”
- Upload Area (rounded 16, light red–tinted surface)
  - Icon: cloud upload
  - Headline: “Upload a local file”
  - Subtitle: “Drag and drop your video here, or browse files”
  - Tap simulates a selection (demo)
- File Title Field
  - Label: “File title”
  - Hint: “Enter file title”
- Preview
  - If selected: 16:9 image with play overlay
  - Else: list tile “No file selected”
- Actions
  - Primary: Upload (filled)
  - Secondary: Cancel (outlined)

### Actions / Navigation
- Upload → Reserved (backend integration point)
- Cancel → Back to previous screen

### UI Reference (Wireframe)
```
Upload Asset
┌───────────────────────────────────────┐
│   ⛅ Upload a local file              │
│   Drag/drop or browse files          │
└───────────────────────────────────────┘
[ File title: ____________________ ]
[ Preview … (or “No file selected”) ]
[ Upload ]    [ Cancel ]
```

---

## 9. Screen: Assets
### Description
Grid-based media library with filter controls, smooth loading animation, and per-card actions.

### UI Components
- AppBar: centered product logo
  - Filter Dropdown: Latest / Oldest
- Content
  - Skeleton shimmer grid while loading
  - Grid of Asset Cards (rounded 16, soft shadow)
    - Thumbnail (image/video)
    - Title (2 lines max)
    - Status Chip: Safe (success style)
    - Delete IconButton
 - Drawer available for global navigation

### Actions / Navigation
- Filter change → reorder list
- Delete → removes item locally (demo)
- Card tap → Reserved (future detail/play view)
- Drawer → Dashboard / Upload / Assets / Profile / Logout

### UI Reference (Wireframe)
```
Assets                                    [ Latest ▾ ]
┌──────────────┐ ┌──────────────┐
│  [thumb ▶]   │ │  [thumb ▶]   │
│ Title…       │ │ Title…       │
│ [Safe]   🗑   │ │ [Safe]   🗑   │
└──────────────┘ └──────────────┘
... grid continues ...
```

---

## 10. Navigation Map
- Splash / Welcome
  - Auto-advance to Login after 30 seconds
- Login
  - Start Recording → Home Dashboard (if terms checked)
  - Signup → Signup Screen
  - View Public Timeline → placeholder
- Signup
  - Create Account → Login
  - Back to Login → Login
- Home Dashboard
  - Drawer: Dashboard, Upload Video, My Videos / Assets, Profile, Logout
- Assets
  - Filter: Latest/Oldest
  - Delete: local remove
- Upload Asset
  - Upload: placeholder action
  - Cancel: back
- Profile
  - Edit Profile: placeholder
  - Logout: back

---

## 11. Accessibility & Responsiveness
- Minimum touch targets: 44x44dp
- Contrast: Primary on white meets AA
- Text scaling: Support system font scaling up to 120%
- Orientation: Portrait primary; cards and grid adapt spacing across common phone widths

---

## 12. Implementation Notes
- Screen files:
  - lib/screens/splash_screen.dart
  - lib/screens/login_screen.dart
  - lib/screens/signup_screen.dart
  - lib/screens/home_dashboard_screen.dart
  - lib/screens/profile_screen.dart
  - lib/screens/upload_asset_screen.dart
  - lib/screens/assets_screen.dart
- Single entry point: [lib/main.dart](file:///Users/nani/Documents/code/INV/avanthi/lib/main.dart)
- Replace branding placeholders with real assets (pubspec.yaml) for production.
- Backend integration points marked as “Reserved”.
