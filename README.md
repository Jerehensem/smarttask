<div align="center">

# Smart Task

**Emerald Glass Edition · V8**

*A cross-platform productivity workspace for a more focused day.*

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![PHP](https://img.shields.io/badge/PHP-777BB4?style=flat-square&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20Web-246447?style=flat-square)
![Version](https://img.shields.io/badge/Edition-V8-9ACD63?style=flat-square)

**[Live web demo](https://hakiinventory.my.id/smarttask/)** · [Features](#features) · [Architecture](#architecture) · [Getting started](#getting-started)

</div>

![Smart Task desktop dashboard in Emerald Glass dark mode](docs/screenshots/desktop-dashboard.jpg)

## Overview

Smart Task is a full-stack academic project that explores how a single Flutter codebase can deliver an adaptive experience on Android and the web while sharing data through a PHP REST API and MySQL. The Emerald Glass edition combines a deep-green visual identity, lime accents, translucent surfaces and responsive navigation with practical task management.

Developed as part of the Mobile Programming course at Universitas Katolik Musi Charitas (UKMC), the project demonstrates cross-platform UI design, REST integration and deployment to a shared hosting environment.

## Android experience

<div align="center">
  <img src="docs/screenshots/mobile-dashboard.jpg" width="30%" alt="Android dashboard" />
  <img src="docs/screenshots/mobile-tasks.jpg" width="30%" alt="Android task gallery" />
  <img src="docs/screenshots/mobile-calendar.jpg" width="30%" alt="Android calendar" />
</div>

<div align="center">
  <sub>Dashboard · Task management · Calendar</sub>
</div>

## Features

| Feature | Implementation |
| --- | --- |
| Task management | Create, view, update and delete tasks; mark tasks complete |
| Organization | Low, Medium and High priorities, deadlines and status filters |
| Workspace views | Gallery, Board and Table, with search and sorting |
| Analytics | Task totals, completion progress, overdue counts, priority distribution and a seven-day deadline chart |
| Calendar | Monthly navigation and daily deadline agenda |
| Adaptive UI | Desktop navigation rail, mobile bottom navigation and responsive task layouts |
| Appearance | Emerald Glass styling; Light, Dark and System theme preferences |
| Shared data | Periodic automatic refresh through a common REST API and database |

<details>
<summary><strong>More web screenshots</strong></summary>

### Task workspace
![Desktop task management](docs/screenshots/desktop-tasks.jpg)

### Calendar and agenda
![Desktop calendar](docs/screenshots/desktop-calendar.jpg)

### Appearance settings
![Desktop theme settings](docs/screenshots/desktop-settings.jpg)

</details>

<details>
<summary><strong>More Android screenshots</strong></summary>

<div align="center">
  <img src="docs/screenshots/mobile-analytics.jpg" width="32%" alt="Mobile analytics and upcoming tasks" />
  <img src="docs/screenshots/mobile-settings.jpg" width="32%" alt="Mobile theme settings" />
</div>

</details>

## Architecture

```mermaid
graph TD
    A[Flutter Android] -->|HTTPS / JSON| C[PHP REST API]
    B[Flutter Web] -->|HTTPS / JSON| C
    C <-->|PDO / SQL| D[(MySQL)]
```

Both clients use the same API and database. Changes become visible across clients through periodic polling; this is not a WebSocket or server-push implementation.

### Technology stack

| Layer | Technologies |
| --- | --- |
| Client | Flutter, Dart, Material UI |
| Networking | HTTP, JSON, REST |
| Preferences | shared_preferences |
| Server | PHP, PDO |
| Storage | MySQL |
| Deployment | Android release APK and Flutter Web on cPanel |

## API reference

Base endpoint: `tasks.php` in your deployed API directory.

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/tasks.php` | Retrieve all tasks |
| POST | `/tasks.php` | Create a task |
| PATCH | `/tasks.php?id=1` | Update selected fields of a task |
| DELETE | `/tasks.php?id=1` | Delete a task |
| OPTIONS | `/tasks.php` | CORS preflight |

Example POST body:

```json
{
  "title": "Prepare portfolio documentation",
  "note": "Add Android and Web screenshots",
  "priority": "High",
  "deadline": "2026-12-31",
  "done": false
}
```

## Project structure

```text
smarttask/
├── flutter_app/
│   ├── android/
│   ├── web/
│   ├── lib/
│   │   ├── config/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── theme/
│   │   └── widgets/
│   ├── test/
│   └── pubspec.yaml
├── backend_api/
│   ├── config.example.php
│   ├── schema.sql
│   └── tasks.php
├── docs/screenshots/
└── README.md
```

## Getting started

**Prerequisites:** Flutter SDK (with Dart), Android SDK for Android builds, Chrome for web development, and a PHP server with PDO MySQL, mbstring and a MySQL database.

1. Clone the repository.

   ```sh
   git clone https://github.com/Jerehensem/smarttask.git
   cd smarttask
   ```

2. Create a development database and import `backend_api/schema.sql`. Copy `backend_api/config.example.php` to `backend_api/config.php`, configure your own database credentials, and serve the backend over HTTP(S). Keep the actual configuration private.
3. Install dependencies and run the client. Replace the example API URL with your own server URL (reachable from your device).

   ```sh
   cd flutter_app
   flutter pub get
   flutter analyze
   flutter test
   flutter run -d chrome --dart-define=API_BASE_URL=https://your-host.example/ukmc_api
   ```

   For Android, connect a device or launch an emulator and use `flutter run` with the same `--dart-define` argument.

### Release builds

```sh
flutter build apk --release --split-per-abi --dart-define=API_BASE_URL=https://your-host.example/ukmc_api
flutter build web --release --base-href=/smarttask/ --dart-define=API_BASE_URL=https://your-host.example/ukmc_api
```

APK output: `flutter_app/build/app/outputs/flutter-apk/`. Web output: `flutter_app/build/web/`. Deploy the contents of the web output to the matching hosting subdirectory.

## Demo limitations

This is an educational prototype. The current demo API does not implement authentication or per-user authorization and uses shared task data. Use only disposable sample data; never enter personal or confidential information. Authentication, authorization, restricted CORS and production-grade security controls are required before use with real users.

## Author

**Jeremia Sandy Pratama** · Jerehensem  
Informatics — Universitas Katolik Musi Charitas  
[GitHub profile](https://github.com/Jerehensem)

---

<div align="center">
  <sub>Designed for focus. Built across platforms.</sub>
</div>
