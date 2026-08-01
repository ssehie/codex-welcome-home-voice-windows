#Requires AutoHotkey v2.0
#SingleInstance Force

; Community proof of concept. Untested on physical hardware.
; Change this to the exact shortcut configured in ChatGPT/Codex.
; AutoHotkey examples:
;   ^!v       = Ctrl+Alt+V
;   ^+v       = Ctrl+Shift+V
;   #!v       = Win+Alt+V
voiceShortcut := ""

if (voiceShortcut = "") {
    MsgBox("Set voiceShortcut to the hotkey configured in ChatGPT before running this script.")
    ExitApp(2)
}

; Candidate executable/window identifiers.
; Adjust after inspecting your installed app with Window Spy.
candidates := [
    "ahk_exe ChatGPT.exe",
    "ahk_exe OpenAI.ChatGPT.exe"
]

; Registered Start Menu application IDs vary by release.
; Verify yours with: Get-StartApps | Where-Object Name -Match 'ChatGPT|Codex'
appIds := [
    "OpenAI.Codex_2p2nqsd0c76g0!App",
    "OpenAI.ChatGPT_2p2nqsd0c76g0!App"
]

activateTarget() {
    global candidates, appIds

    for target in candidates {
        if WinExist(target) {
            WinRestore(target)
            WinActivate(target)
            if WinWaitActive(target, , 3) {
                return true
            }
        }
    }

    ; Launch only through reviewed AppsFolder identities, never PATH lookup.
    explorerPath := A_WinDir "\explorer.exe"
    for appId in appIds {
        try {
            Run(Chr(34) explorerPath Chr(34) " shell:AppsFolder\" appId)
            Sleep(3000)

            for target in candidates {
                if WinExist(target) {
                    WinActivate(target)
                    if WinWaitActive(target, , 3) {
                        return true
                    }
                }
            }
        } catch {
            ; Try the next configured AppsFolder identity.
        }
    }

    return false
}

if !activateTarget() {
    MsgBox("Could not find or start ChatGPT. Verify the AppsFolder ID with Get-StartApps and update appIds.")
    ExitApp(1)
}

Sleep(500)
Send(voiceShortcut)
ExitApp(0)
