# System Architecture: MANIT Study Portal

## 1. Architectural Overview

The **MANIT Study Portal** is architectured around a decoupled, serverless model. GitHub functions as both the primary version-controlled data store and the content delivery network (CDN) for academic PDF documents. Two distinct client interfaces (a static responsive Web App and a multi-platform Flutter client) consume this data asynchronously.

```mermaid
flowchart TD
    subgraph Data & Storage ["Content & Metadata Layer (GitHub)"]
        DataJson["data.json\n(Master Subject Catalog)"]
        AnnounceJson["announcement.json\n(Broadcast Notices)"]
        ContentStore["content/\n(Categorized PDF Resources)"]
        GitCDN["Raw GitHub CDN\n(raw.githubusercontent.com)"]
        DataJson --> GitCDN
        AnnounceJson --> GitCDN
        ContentStore --> GitCDN
    end

    subgraph Hosting ["Continuous Delivery & Hosting"]
        GitHubActions["GitHub Actions\n(firebase-hosting-merge.yml)"]
        FirebaseHosting["Firebase Hosting\n(manitfirst.web.app)"]
        GitHubActions -->|Deploy 'web/'| FirebaseHosting
    end

    subgraph WebClient ["Web Application (Static SPA)"]
        WebIndex["web/index.html\n(Subject Grid & Shell)"]
        WebSubject["web/subjects.html\n(Dynamic Category Viewer)"]
        WebMainJS["web/scripts/main.js\n(Shared Header/Footer)"]
        WebSubjJS["web/scripts/subject.js\n(Parser & DOM Engine)"]
        PDFJS["Mozilla PDF.js\n(In-browser Viewer)"]

        FirebaseHosting --> WebIndex
        FirebaseHosting --> WebSubject
        WebSubjJS -->|Fetch with cache-buster| GitCDN
        WebSubjJS -->|View PDF URL| PDFJS
    end

    subgraph FlutterClient ["Cross-Platform Flutter App (manitfirst)"]
        Splash["splash.dart\n(Sync & Resilience Engine)"]
        HiveBox["Hive Local Storage\n(Box: 'manit')"]
        HomeView["home.dart\n(Interactive Subject Grid)"]
        SubjView["subject.dart\n(Category Tabs & Resource Lists)"]
        Downloader["dio + path_provider\n(MD5 Cache Engine)"]
        LocalDisk["ApplicationSupportDirectory\n(Hashed Local PDFs)"]
        AndroidPDF["AndroidPDFView\n(flutter_pdfview)"]
        DesktopPDF["PDFView\n(syncfusion_flutter_pdfviewer)"]

        Splash -->|5s Timeout Fetch| GitCDN
        Splash -->|Store JSON| HiveBox
        Splash -->|Fallback on failure| HiveBox
        HiveBox --> HomeView
        HomeView --> SubjView
        SubjView -->|Download| Downloader
        Downloader -->|Save file| LocalDisk
        SubjView -->|View on Android| AndroidPDF
        SubjView -->|View on Windows/macOS| DesktopPDF
        LocalDisk --> AndroidPDF
        LocalDisk --> DesktopPDF
        GitCDN --> AndroidPDF
        GitCDN --> DesktopPDF
    end
```

---

## 2. Client Architecture: Flutter Application (`/manitfirst`)

### 2.1 Initialization & App Lifecycle
1. **Binding & Services**:
   - `WidgetsFlutterBinding.ensureInitialized()` is invoked in `main.dart`.
   - `LocalStorage.initialize()` prepares `Hive.initFlutter()` and opens the `manit` box.
   - `MyTheme` loads stored theme preference (`mode`: light/dark/system).
   - Platform-conditional initialization:
     - Android: Registers `OneSignal.initialize('18f8141f-389d-447e-89c5-d2b3f1e124e6')`.
     - Cross-platform: Initializes privacy-first telemetry with `Aptabase.init('A-US-2667321784')`.
2. **Splash Synchronization Sequence (`splash.dart`)**:
   - Executes an HTTP GET request to `data.json` over GitHub raw CDN.
   - Enforces an aggressive 5-second timeout window.
   - **On Success (HTTP 200)**: Writes the full JSON string to Hive under the key `"data"` and transitions to `Home`.
   - **On Failure / Timeout**: Checks `LocalStorage.getString("data")`. If previously cached data exists, it gracefully boots `Home` offline. If no cache exists, it prompts the user with an error toast.

### 2.2 Local Storage & Offline PDF Caching Engine
- **Metadata Cache**: Keyed storage in Hive (`manit` box). Keys:
  - `"data"`: Serialized master subject catalog.
  - `"theme"`: User theme selection (`true` for dark mode).
- **PDF File Hashing & Storage (`subject.dart`)**:
  - The app avoids file name collisions and path formatting issues across platforms by hashing resource URLs with MD5:
    ```dart
    static String getFileName(String path) {
      return '${md5.convert(utf8.encode(path)).toString()}.pdf';
    }
    ```
  - When a user views or downloads a resource:
    1. Checks if `File('$dirPath/$fileName').existsSync()` in `getApplicationSupportDirectory()`.
    2. If present, the resource is flagged `isDownloaded = true` with instant offline access and removal capabilities.
    3. If absent, the download pipeline downloads the binary via `Dio` with real-time byte counters and updates `DownloadDialog`.

### 2.3 Platform-Adaptive PDF Rendering Subsystem
The application implements two separate PDF rendering engines depending on the host OS:
1. **Android (`android_pdfview.dart`)**:
   - Utilizes `flutter_pdfview` for lightweight native Android rendering.
   - Supports 3 source types: URL streaming (`0`), App Asset (`1`), and Local Disk File (`2`).
   - Resolves remote streams by writing incoming bytes to a temporary disk buffer before rendering.
2. **Desktop & macOS (`pdfview.dart`)**:
   - Utilizes `syncfusion_flutter_pdfviewer` (`SfPdfViewer`).
   - Embeds custom zoom controllers, page index tracking, and bottom controls (`comps/pdfcontrols.dart`).
   - Supports dynamic viewer width scaling (500px to 1200px) optimized for wide desktop displays.

---

## 3. Client Architecture: Static Web Application (`/web`)

### 3.1 Routing & Query Parameter State
The web app is implemented as a lightweight, framework-free static application:
- **`index.html`**: Presents a responsive grid of available subjects. Each card links to `subjects.html?subj=<subject_id>`.
- **`subjects.html`**: Single dynamic page handling any subject:
  1. Extracts the `subj` parameter from the URL query string (`window.location.search`).
  2. Fetches `data.json` from GitHub raw with an active timestamp cache-buster (`?_=${timestamp}`).
  3. Dynamically populates a `<select>` dropdown with the subject's categories (`Assignments`, `Notes`, `PYPs`, `Books`, etc.).
  4. Generates tab containers and resource cards inside `#whole-container`.
  5. Implements event listeners to toggle container visibility without page reloads.

### 3.2 Integrated PDF Viewer
Resource cards provide two distinct interactions:
- **Direct Download**: Directs the browser to the raw GitHub link.
- **In-Browser Preview**: Wraps the raw URL into Mozilla PDF.js web viewer:
  `https://mozilla.github.io/pdf.js/web/viewer.html?file=${encodeURIComponent(link)}`

### 3.3 Dynamic Shell (`scripts/main.js`)
All static pages automatically inject standard navigation bars and footers on `DOMContentLoaded` into `#header-container` and `#footer-container`, ensuring unified branding and active tab state synchronization across pages.

---

## 4. Continuous Integration & Deployment (To Be Implemented)

A new GitHub Actions CI/CD pipeline is planned to replace old legacy scripts:
1. **Firebase Hosting Deploy**: Triggered on push to `main` without requiring `npm run build` (direct deployment of `web/`).
2. **Release & Build Pipeline**: Automatic building of Flutter release artifacts (`.apk` and `.exe`) and updating download distribution.


