# Wrong Layout — Chrome Web Store listing

## Summary

See your keyboard language inside password fields before you type the wrong
password.

## Detailed description

Wrong Layout places a small language flag inside password fields while you
type. It detects the writing system of the latest letter and helps you notice
when your keyboard is using the wrong language.

The extension supports Latin, Cyrillic, Greek, Arabic, Hebrew, Devanagari,
Hangul, Japanese kana, and Han characters.

Chrome does not expose the operating system's active keyboard layout to
extensions. Wrong Layout therefore detects the language after the first letter
is typed. Layout-switch shortcuts clear the previous flag until another letter
is entered.

Wrong Layout does not collect, store, sell, or transmit personal data. Password
values are never read. All detection happens locally in the browser.

## Suggested category

Tools

## Single purpose

Wrong Layout helps users identify the keyboard language being used while they
type in password fields.

## Permission justification

The extension runs a content script on websites so it can detect when a
password field is focused and display the language flag beside it. It does not
read password values or page content and makes no network requests.

## Privacy dashboard answers

- Does the extension collect or use user data? **No**
- Does it sell user data? **No**
- Does it use data for purposes unrelated to its single purpose? **No**
- Does it use remote code? **No**

## Reviewer notes

The content script listens for keyboard events targeting password inputs. It
examines `event.key` only to identify the Unicode writing system of a typed
letter. It never accesses the input's value and makes no network requests.

## Required store graphic

The package includes the required 128×128 PNG icon. The Chrome Web Store also
requires at least one 1280×800 screenshot, which should show the flag inside a
password field on a real webpage.
