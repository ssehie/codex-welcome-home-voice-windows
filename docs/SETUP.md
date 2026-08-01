# Setup

## 1. Configure the Voice shortcut

Open **Settings > Voice > Voice chat hotkey** in the ChatGPT desktop app and assign a shortcut that starts Voice. Choose a combination that does not conflict with Windows, accessibility software, graphics drivers, or other apps.

This project does not define a default shortcut. The shortcut in the script must exactly match the one configured in the app.

## 2. Choose the Windows script

### AutoHotkey v2

1. Install AutoHotkey v2.
2. Copy `windows/autohotkey/start-codex-voice.ahk` to the PC.
3. Edit `voiceShortcut`.
4. Run the script manually while the PC is unlocked.

### PowerShell

1. Copy `windows/powershell/Start-CodexVoice.ps1` to the PC.
2. Run it manually with the configured shortcut:

```powershell
powershell.exe -NoProfile -File .\Start-CodexVoice.ps1 -VoiceShortcut '^%v'
```

PowerShell SendKeys notation differs from AutoHotkey notation.

Do not weaken the machine's PowerShell execution policy just for this project. If the script is blocked, review its contents and use your organization's approved signing or execution-policy process.

## 3. Expose a trusted local trigger

Home Assistant needs a safe way to ask the Windows PC to run the selected script. This repository intentionally does not include a general-purpose Windows command listener. Possible approaches include:

- A small authenticated HTTPS service restricted to this one action
- Home Assistant's SSH command support
- An MQTT listener restricted to the local network
- A Windows automation agent already trusted by the user

Do not expose an unauthenticated or plaintext command endpoint to the internet or an untrusted LAN.

## 4. Configure Home Assistant

`home-assistant/arrival-automation.yaml` contains several top-level integrations and is designed as a Home Assistant package. Enable packages in `configuration.yaml` if they are not already enabled:

```yaml
homeassistant:
  packages: !include_dir_named packages
```

Then copy the example to `packages/codex_welcome_home_voice_windows.yaml`. Alternatively, merge each top-level section into the matching section of your existing configuration; do not paste the whole file into `automations.yaml`.

Replace:

- Person entity
- Wi-Fi device tracker entity
- Windows PC HTTPS hostname and trusted certificate configuration
- Authentication secret reference
- Quiet hours
- Cooldown period

Reload the affected Home Assistant integrations or restart Home Assistant.

Add the authorization header value to `secrets.yaml`, for example:

```yaml
codex_voice_authorization_header: "Bearer replace-with-a-long-random-value"
```

Never commit the real value to this repository. The Windows endpoint must validate it and accept only the fixed Voice-start action.

If the installed application cannot be launched, inspect its registered AppsFolder identity with:

```powershell
Get-StartApps | Where-Object { $_.Name -match 'ChatGPT|Codex' }
```

Then update the AppsFolder ID list in the selected Windows script. Do not replace it with an unqualified executable name.

## 5. Start in prompted mode

Before automatic microphone activation, consider having Home Assistant announce:

> Welcome home. Start Codex Voice?

Only send the shortcut after an explicit confirmation. Once the workflow is reliable, automatic mode can be enabled intentionally.

## 6. Validate before relying on it

Confirm all of the following:

- The correct app window receives the shortcut
- Voice starts rather than dictation or another feature
- The microphone indicator appears
- The automation does not run repeatedly
- The workflow does not run when the PC is locked
- The workflow respects quiet hours
