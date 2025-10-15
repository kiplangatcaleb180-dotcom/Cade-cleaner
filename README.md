# duplicate_cleaner

Flutter app to detect and clean duplicate files.

## Web deployment (GitHub Pages)

This repo is configured to auto-deploy the Flutter web build to GitHub Pages using GitHub Actions.

- Pages URL (after first successful deploy): `https://<your-github-username>.github.io/duplicate_cleaner/`
- The workflow sets the correct base href (`/duplicate_cleaner/`) and adds `404.html` for SPA routing.

### Steps
1. Push to `main` (or `master`).
2. In repository Settings → Pages, set Source to "GitHub Actions" (if not auto-configured).
3. Wait for the "Deploy Flutter Web to GitHub Pages" workflow to complete.

### Local web build
```
flutter build web --release --base-href "/duplicate_cleaner/"
```

## Development
- Flutter channel: stable
- Run app: `flutter run`

