# Troubleshooting

## The app opens but Voice does not start

- Confirm the app shortcut and script shortcut match.
- Confirm the app window is focused before the shortcut is sent.
- Increase the focus delay.
- Check whether another application intercepts the shortcut.
- Verify that the shortcut starts full Voice rather than dictation.

## Windows refuses to focus the app

Windows limits focus stealing. Try:

- Keeping the app running but minimized
- Triggering only in an unlocked interactive session
- Using AutoHotkey instead of PowerShell SendKeys
- Adding a short delay after restoring the window

## The app cannot be found

Use AutoHotkey Window Spy or PowerShell `Get-Process` to identify the actual executable and window title, then update the candidate list.

## The automation runs repeatedly

- Increase the Home Assistant cooldown.
- Require a state transition from away to home.
- Require the phone to remain home for 30 to 60 seconds.
- Use `mode: single`.

## Microphone permission error

Open Windows Settings and confirm microphone access is allowed for desktop apps and for ChatGPT/Codex. Permission prompts may require one manual approval before automation can work.

## PC is locked

Synthetic keyboard input generally requires an unlocked interactive desktop. Design the workflow to stop safely rather than attempting to unlock Windows.
