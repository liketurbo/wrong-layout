# Wrong Layout — AMO listing

## Summary

See your keyboard language inside password fields before you type the wrong
password.

## Description

Wrong Layout places a small language flag inside the password field while you
type. It detects the writing system of the latest letter and helps you notice
when your keyboard is using the wrong language.

The extension supports Latin, Cyrillic, Greek, Arabic, Hebrew, Devanagari,
Hangul, Japanese kana, and Han characters.

Firefox does not expose the operating system's active keyboard layout to
extensions. Wrong Layout therefore detects the language after the first letter
is typed. Layout-switch shortcuts clear the previous flag until another letter
is entered.

## Privacy

Wrong Layout does not collect, store, sell, or transmit any personal data.
Password values are never read. All language detection happens locally from
keyboard events already delivered to the page.

## Suggested category

Privacy & Security

## Suggested keywords

keyboard, layout, language, password, typing

## Reviewer notes

The content script listens only for keyboard events targeting password inputs.
It examines `event.key` to identify the Unicode writing system of a typed
letter. It never accesses the input's value and makes no network requests.
