# Wrong Layout

Wrong Layout is a small Firefox and Chrome extension that shows the detected
keyboard language as a flag inside password fields.

It helps catch a switched keyboard layout before an entire password is entered
incorrectly.

## How it works

The extension identifies the Unicode writing system of the latest letter typed
in a password field. It supports:

- Latin
- Cyrillic
- Greek
- Arabic
- Hebrew
- Devanagari
- Hangul
- Japanese kana
- Han characters

The flag scales with the password field while remaining within reasonable
minimum and maximum sizes.

## Privacy

Wrong Layout does not collect, store, or transmit data. It never reads the
password field's value and makes no network requests. Detection happens locally
from keyboard events already delivered to the webpage.

## Browser limitation

Browsers do not expose the operating system's active keyboard layout to
extensions. The language can therefore be detected only after a letter is
typed.

Common layout-switch shortcuts such as Alt+Shift and Ctrl+Shift clear the old
flag. The new flag appears after the first letter in the new layout.

## Install for development

### Firefox

1. Open `about:debugging`.
2. Select **This Firefox**.
3. Click **Load Temporary Add-on**.
4. Select `manifest.json`.

### Chrome

1. Run the build script described below.
2. Extract `dist/wrong-layout-chrome-<version>.zip`.
3. Open `chrome://extensions`.
4. Enable **Developer mode**.
5. Click **Load unpacked** and select the extracted directory.

## Build

Run:

```powershell
./build.ps1
```

If Windows blocks local PowerShell scripts, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

The script validates matching manifest versions and creates:

- `dist/wrong-layout-firefox-<version>.zip`
- `dist/wrong-layout-chrome-<version>.zip`

## Store submission material

- [Firefox Add-ons listing](AMO-LISTING.md)
- [Chrome Web Store listing](CHROME-STORE-LISTING.md)

## Repository structure

```text
content.js                 Shared extension logic
manifest.json              Firefox manifest
manifest.chrome.json       Chrome manifest
icons/flags/               Language flag assets
icons/icon.svg             Firefox extension icon
icons/chrome/              Chrome PNG icons
build.ps1                  Reproducible package builder
```

## License

Wrong Layout is available under the [MIT License](LICENSE).
