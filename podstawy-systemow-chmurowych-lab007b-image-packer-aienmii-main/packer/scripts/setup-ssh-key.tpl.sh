#!/bin/bash
#!/usr/bin/env bash
set -euo pipefail

: "${SSH_PUBLIC_KEY:?Set SSH_PUBLIC_KEY to the public key for the lab image}"
sudo install -d -m 0700 /root/.ssh
printf '%s\n' "$SSH_PUBLIC_KEY" | sudo tee -a /root/.ssh/authorized_keys >/dev/null
sudo chmod 0600 /root/.ssh/authorized_keys
