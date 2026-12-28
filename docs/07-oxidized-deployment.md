# Oxidized deployment

## Deployment model

Oxidized runs as a container with static address `172.30.40.2/28` on the routed Docker bridge. The example Compose file expects the image version to be explicitly selected before deployment.

## Configuration

Start from `oxidized/config.example`. Confirm the syntax against the Oxidized version and output backend selected for the lab. Oxidized model names and options can vary by device family and version.

Do not commit credentials. Use the supported secret/environment mechanism for the chosen image and Oxidized release, and verify how the container reads the resulting configuration.

## Device access

- Use dedicated accounts with the minimum permissions required to retrieve configuration.
- Enable SSH on each device.
- Verify host keys and use strict host-key checking.
- Restrict device management ACLs to the Oxidized source address where possible.
- Test each device model individually before adding it to scheduled collection.

## Git output

Oxidized can write collected configurations to a local Git repository using its Git output backend. This does not by itself guarantee that the repository is pushed to a remote GIT01 server.

Choose and document one transport design:
- Oxidized's supported remote Git output, if available and validated for the deployed version; or
- a controlled push mechanism from the local repository to GIT01.

Use a dedicated Git account, a dedicated SSH key, pinned host keys, and explicit error handling. Never copy a private key into this repository.
