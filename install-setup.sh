#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo install -Dm644 "$SCRIPT_DIR/config/modprobe.d/rtl8188fu.conf" /etc/modprobe.d/rtl8188fu.conf
sudo install -Dm644 "$SCRIPT_DIR/config/wpa_supplicant.service.d/override.conf" /etc/systemd/system/wpa_supplicant.service.d/override.conf

sudo systemctl daemon-reload
sudo dkms add "$SCRIPT_DIR" 2>/dev/null || true
sudo dkms autoinstall -k "$(uname -r)" || true
sudo depmod -a
sudo systemctl restart wpa_supplicant NetworkManager
echo "Configuração e módulo DKMS aplicados com sucesso."
