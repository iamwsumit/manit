# Project Context: MANIT Study Portal

## 1. Executive Summary & Purpose
**MANIT Study Portal** is an open-source, student-focused academic repository and cross-platform learning companion built for students of the **Maulana Azad National Institute of Technology (MANIT / NIT Bhopal)**. 

The portal serves as a central hub providing structured, categorized access to academic resources across core engineering subjects, including:
- **Lecture & Student Notes**
- **Previous Year Question Papers (PYQs / PYPs)**
- **Assignments & Tutorial Sheets with Solutions**
- **Reference Books and Textbooks**
- **Official Syllabus and Departmental Guides**

The platform is delivered across two main client interfaces powered by a GitHub-hosted raw content repository and Firebase hosting:
1. **Web Application (`/web`)**: A lightweight, responsive static web portal hosted on Firebase Hosting with integrated Mozilla PDF.js previewing.
2. **Flutter Application (`/manitfirst`)**: A cross-platform application supporting Android, Windows, and macOS (with codebases for Linux and iOS) featuring offline caching, push notifications, and native/desktop PDF viewers.

---

## 2. Repository Layout & File Map

```
MANIT/
├── content/                                 # Central asset store for academic PDFs & prebuilt binaries
│   ├── beee/                                # Basic Electrical Engineering resources
│   ├── biology/                             # Biology resources
│   ├── chemistry/                           # Engineering Chemistry resources
│   ├── communication-skills/                # Communication Skills resources
│   ├── computer-programming/                # Computer Programming resources
│   ├── evs/                                 # Environmental Science resources
│   ├── graphics/                            # Engineering Graphics resources
│   ├── m1/                                  # Mathematics 1 resources
│   ├── m2/                                  # Mathematics 2 resources
│   ├── manufacturing-science/               # Manufacturing Science resources
│   ├── mechanics/                           # Engineering Mechanics resources
│   ├── physics/                             # Engineering Physics resources
│   ├── StudyPortal.apk                      # Compiled Android APK release
│   └── StudyPortalWindows.exe               # Compiled Windows executable release
├── manitfirst/                              # Cross-platform Flutter client codebase
│   ├── android/                             # Android native runner and configuration
│   ├── ios/                                 # iOS native runner
│   ├── macos/                               # macOS native runner
│   ├── windows/                             # Windows native runner
│   ├── linux/                               # Linux native runner
│   ├── web/                                 # Flutter web runner
│   ├── assets/                              # App assets (manit.png, syllabus.pdf, custom fonts)
│   ├── lib/
│   │   ├── main.dart                        # App entry point (initializes Hive, Theme, OneSignal, Aptabase)
│   │   ├── splash.dart                      # Splash screen & data synchronizer (GitHub raw data fetch + Hive cache fallback)
│   │   ├── home.dart                        # Subject catalog grid view & app navigation
│   │   ├── subject.dart                     # Subject detail page with categorized tabs and resource cards
│   │   ├── announcement.dart                # Noticeboard reading announcement.json
│   │   ├── pdfview.dart                     # Syncfusion-based PDF viewer for Desktop/macOS/Windows
│   │   ├── android_pdfview.dart             # Native Android PDF viewer using flutter_pdfview
│   │   ├── comps/                           # Reusable UI widgets
│   │   │   ├── announcement_card.dart       # Card widget for individual announcement items
│   │   │   ├── download_dialog.dart         # Download progress indicator with percentage & metrics
│   │   │   ├── list.dart                    # ListCard widget for study resources with view/download actions
│   │   │   ├── pdfcontrols.dart             # Zoom & navigation toolbar for Desktop PDF viewing
│   │   │   ├── progress_dialog.dart         # Generic modal loading dialog
│   │   │   ├── subject_card.dart            # Animated subject tile on home screen
│   │   │   └── tabbar.dart                  # Custom tab bar styling
│   │   └── utils/                           # Core utilities, theme, and data layers
│   │       ├── data.dart                    # In-memory JSON data holder
│   │       ├── dimen.dart                   # Shared dimensions, text styles, and card paddings
│   │       ├── storage.dart                 # LocalStorage wrapper over Hive persistent box ('manit')
│   │       ├── theme.dart                   # Light & dark ThemeData definitions with ChangeNotifier
│   │       └── utility.dart                 # Helper functions (toasts, theme checks, browser launches)
│   └── pubspec.yaml                         # Flutter dependencies and asset declarations
├── web/                                     # Static web application
│   ├── index.html                           # Home page with search, 1st-year hero card, ME active, other branches Coming Soon
│   ├── branch.html                          # Department view (First Year / ME) showing official schemes & sequential subjects with codes
│   ├── subjects.html                        # Dynamic subject resource view (parses ?subj= query parameter)
│   ├── syllabus.html                        # Static page listing official schemes & syllabus PDFs across all departments & batches
│   ├── 404.html                             # Custom 404 page
│   ├── download/
│   │   ├── index.html                       # App showcase & download links for APK and Windows installer
│   │   └── ss/                              # UI screenshots for Android and Windows
│   ├── scripts/
│   │   ├── main.js                          # Dynamic header/navbar, footer, and active tab injector
│   │   ├── home.js                          # Real-time subject/code search on home page
│   │   ├── branch.js                        # Department view filtering data.json by dep and displaying subject codes
│   │   ├── subject.js                       # Fetches data.json, displays subject code badge and category tabs
│   │   └── firebase-analytics.js            # Firebase Analytics client initialization
│   ├── styles/
│   │   ├── home.css                         # Layout styles for branch cards, coming-soon cards, subject-code badges, and grids
│   │   └── main.css                         # CSS custom properties (color variables, fonts, reset)
│   └── assets/                              # Web brand icons, images, and syllabus PDF
├── announcement.json                        # Real-time remote broadcast notification data
├── data.json                                # Master catalog of all subjects (with code, year, dep, and resource categories)
├── firebase.json                            # Firebase Hosting deployment config (targets /web directory)
└── .firebaserc                              # Firebase project mapping (`manitfirst`)
```

---

## 3. Technology Stack

| Domain | Technology / Library | Purpose |
| :--- | :--- | :--- |
| **Mobile & Desktop** | Flutter 3.x / Dart 3.6.1+ | Cross-platform client for Android, Windows, macOS |
| **Local Storage** | `hive_flutter` (^1.1.0) | Fast key-value offline persistence for metadata and settings |
| **State Management** | `provider` (^6.1.2) | Reactive theme switching (`MyTheme`) |
| **PDF Viewing (Desktop)** | `syncfusion_flutter_pdfviewer` (^28.1.37) | High-performance PDF renderer for Windows/macOS |
| **PDF Viewing (Android)** | `flutter_pdfview` | Native Android PDF viewer integration |
| **Networking & Downloads** | `dio` (^5.7.0) & `http` (^1.2.2) | Network requests, progress tracking, file streaming |
| **Push Notifications** | `onesignal_flutter` (^5.2.8) | Cloud messaging on Android (`18f8141f-...`) |
| **Analytics (App)** | `aptabase_flutter` | Lightweight privacy-first telemetry (`A-US-2667321784`) |
| **Web Frontend** | Vanilla HTML5, CSS3, JavaScript | Lightweight zero-dependency static web client |
| **Web Styling** | Bootstrap 5, FontAwesome 6 | Responsive grid, typography, iconography |
| **Web PDF Viewing** | Mozilla PDF.js | Browser-based PDF viewer wrapper |
| **Hosting & CI/CD** | Firebase Hosting & GitHub Actions | Automated continuous delivery on Git push |
| **Data Architecture** | JSON over GitHub Raw Content | Serverless, decoupled metadata and content distribution |

---

## 4. Data Models & Protocols

### 4.1 Master Catalog (`data.json`)
The application uses a single backwards-compatible catalog (`data.json`) at the repository root:
- **Top-level key**: Unique subject-name slug identifier (e.g., `maths1`, `indian-knowledge-systems`, `engineering-thermodynamics`, `machine-design-2`), ordered sequentially by study year inside each department (`year: 1` for First Year, `year: 2` and `year: 3` for ME; 4th year excluded).
- **Subject Object**:
  - `name` (string): Display name of the subject
  - `code` (string): Single official course code (latest 2025–26 codes for Year 1 & Year 2; 2024 codes for Year 3)
  - `year` (number): Study year (`1`, `2`, `3`)
  - `dep` (string): Department key (`"first_year"` or `"me"`)
  - `data` (object): Dictionary of categories (`Assignments`, `Notes`, `PYPs`, `Books`, `Lab`, etc.)
- **Content Folders**: New subjects map directly to `content/<subject-slug>/` directories named after the subject slug.
- **Resource Object**:
  ```json
  {
    "title": "Resource Name",
    "desc": "Short description of the content",
    "link": "https://raw.githubusercontent.com/iamwsumit/manit/refs/heads/main/content/<folder>/<file>.pdf"
  }
  ```

### 4.2 In-App Announcements (`announcement.json`)
Broadcast messages and alerts fetched dynamically at runtime:
```json
{
  "notifications": [
    {
      "author": "By Author Name",
      "date": "17 Feb 2025",
      "title": "Title",
      "desc": "Detailed message or notification text",
      "link": "https://external-or-internal-link"
    }
  ]
}
```

### 4.3 Content Storage & GitHub Raw Protocol
All PDF files reside under `/content/<subject>/...`. The clients construct or consume direct URLs using GitHub's raw content CDN:
`https://raw.githubusercontent.com/iamwsumit/manit/refs/heads/main/content/...`
This allows immediate, zero-downtime additions of course materials by pushing commits to the repository.

---

## 5. Development & Contribution Conventions

### 5.1 Adding New Study Resources
1. Place the PDF file inside the appropriate directory in `content/<subject>/<category>/`.
2. Update `data.json` under the subject's respective category key:
   - Provide a concise `title`.
   - Provide a helpful `desc`.
   - Set `link` to the raw GitHub URL referencing `main`.
3. Keep PDF file names descriptive and free of whitespace (use underscores or hyphens).

### 5.2 Running the Web Application
```bash
# Serve locally via any static server (e.g. VS Code Live Server or Python http.server)
cd web
python3 -m http.server 5500
# Open http://localhost:5500
```

### 5.3 Running the Flutter Application
```bash
cd manitfirst
flutter pub get
flutter run -d chrome    # Or -d macos, -d windows, or connected Android device
```

### 5.4 Offline Caching & File Hashing
When a user downloads a resource in the Flutter app:
- The resource's URL is hashed using MD5 (`crypto` package):
  `fileName = "${md5.convert(utf8.encode(url))}.pdf"`
- The file is stored in `getApplicationSupportDirectory()`.
- The app checks for the existence of this hashed file to determine `isDownloaded` status and switches seamlessly between local disk playback and network streaming.
