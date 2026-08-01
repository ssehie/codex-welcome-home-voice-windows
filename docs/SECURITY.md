# Security and Privacy

This workflow can activate a microphone and can involve remote command execution. Treat both as sensitive capabilities.

## Minimum protections

- Use an encrypted transport such as HTTPS, SSH, or MQTT with TLS, even on the local network.
- Keep the Windows trigger on the trusted local network.
- Require a long random bearer token or an equally strong authentication method.
- Do not port-forward the trigger endpoint from the router.
- Limit the endpoint to one fixed command rather than arbitrary shell execution.
- Launch the desktop app through a reviewed AppsFolder identity or verified absolute path, never an unqualified executable name.
- Log successful and rejected requests.
- Add a cooldown to prevent repeated activation.
- Disable the workflow while guests are present if appropriate.

## Presence confidence

A geofence alone can be inaccurate. Recommended verification combines:

- Home zone state
- Trusted Wi-Fi association
- Optional Bluetooth proximity
- Optional recent front-door activity

## Microphone awareness

The system should provide a visible or audible indication when Voice begins. Users should understand when the microphone is active and how to stop the session immediately.

## Locked sessions

Avoid attempting to bypass the Windows lock screen. The automation should fail safely when the computer is locked or no interactive user session is available.
