#!/bin/sh
# Inspect listening TCP ports and basic SSH/DSM exposure on DSM 7.x (read-only).
set -eu

has_fail=0
has_unknown=0

printf '%s\n' "=== Listening TCP Sockets ==="
if command -v ss >/dev/null 2>&1; then
  if ! ss -tln 2>/dev/null; then
    printf '%s\n' "UNKNOWN: ss failed"
    has_unknown=1
  fi
elif command -v netstat >/dev/null 2>&1; then
  if ! netstat -tln 2>/dev/null; then
    printf '%s\n' "UNKNOWN: netstat failed"
    has_unknown=1
  fi
else
  printf '%s\n' "UNKNOWN: neither ss nor netstat available"
  has_unknown=1
fi

printf '\n%s\n' "=== SSH Daemon Key Directives ==="
_root_login_checked=0
if command -v sshd >/dev/null 2>&1; then
  _sshd_effective="$(sshd -T 2>/dev/null || true)"
  if [ -n "$_sshd_effective" ]; then
    _root_login_checked=1
    printf '%s\n' "$_sshd_effective" | grep -Ei '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kexalgorithms|hostkeyalgorithms|pubkeyacceptedalgorithms|pubkeyacceptedkeytypes|hostkey)[[:space:]]+' || true
    if printf '%s\n' "$_sshd_effective" | grep -Eiq '^permitrootlogin[[:space:]]+yes$'; then
      printf '%s\n' "FAIL: PermitRootLogin yes is enabled (effective sshd -T config)"
      has_fail=1
    fi
    _kex_line="$(printf '%s\n' "$_sshd_effective" | grep -Ei '^kexalgorithms[[:space:]]+' | head -n 1 || true)"
    if [ -n "$_kex_line" ]; then
      case "$_kex_line" in
        *mlkem768x25519-sha256*)
          printf '%s\n' "PASS: Post-quantum KEX (mlkem768x25519-sha256) enabled in effective KexAlgorithms"
          ;;
        *sntrup761x25519-sha512*)
          printf '%s\n' "INFO: Hybrid PQC KEX (sntrup761x25519-sha512) active; prefer mlkem768x25519-sha256 on OpenSSH 9.9+"
          ;;
        *)
          printf '%s\n' "INFO: No PQC KEX in effective KexAlgorithms (expected on pre-9.9 DSM OpenSSH); prefer >= P-384 (ecdh-sha2-nistp521,ecdh-sha2-nistp384) where supported"
          ;;
      esac
      if printf '%s\n' "$_kex_line" | grep -Eiq '[,[:space:]](curve25519-sha256(@libssh\.org)?|ecdh-sha2-nistp256)([,[:space:]]|$)'; then
        printf '%s\n' "WARN: Legacy <384-bit KEX (standalone curve25519-sha256 or ecdh-sha2-nistp256) present in effective KexAlgorithms"
      fi
    fi
    _hostkey_info="$(printf '%s\n' "$_sshd_effective" | grep -Ei '^(hostkey|hostkeyalgorithms|pubkeyacceptedalgorithms|pubkeyacceptedkeytypes)[[:space:]]+' || true)"
    if [ -n "$_hostkey_info" ]; then
      if printf '%s\n' "$_hostkey_info" | grep -Eiq 'ssh_host_ed25519_key|ssh-ed25519|ecdsa-sha2-nistp256'; then
        printf '%s\n' "INFO: Legacy <384-bit SSH key type (Ed25519 or P-256) referenced; prefer ecdsa-sha2-nistp521 / ecdsa-sha2-nistp384 for operator and host keys"
      fi
    fi
  fi
fi

if [ "$_root_login_checked" -eq 0 ]; then
  if [ -r /etc/ssh/sshd_config ]; then
    # Print key directives from main config and readable drop-ins for visibility
    grep -Ei '^[[:space:]]*(Port|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KexAlgorithms|HostKeyAlgorithms|PubkeyAcceptedAlgorithms|PubkeyAcceptedKeyTypes|HostKey)([[:space:]]+|[[:space:]]*=[[:space:]]*)' /etc/ssh/sshd_config || true
    for _dropin in /etc/ssh/sshd_config.d/*.conf; do
      [ -r "$_dropin" ] || continue
      grep -Ei '^[[:space:]]*(Port|PermitRootLogin|PasswordAuthentication|PubkeyAuthentication|KexAlgorithms|HostKeyAlgorithms|PubkeyAcceptedAlgorithms|PubkeyAcceptedKeyTypes|HostKey)([[:space:]]+|[[:space:]]*=[[:space:]]*)' "$_dropin" || true
    done
    # OpenSSH first-match-wins evaluation before the first Match block (including drop-ins)
    _first_root="$(
      awk '
        {
          line = $0
          sub(/\r$/, "", line)
          if (line ~ /^[[:space:]]*(#|$)/) next
          low = tolower(line)
          if (low ~ /^[[:space:]]*match([[:space:]]|$)/) exit
          if (low ~ /^[[:space:]]*permitrootlogin([[:space:]]+|[[:space:]]*=[[:space:]]*)/) {
            sub(/^[[:space:]]*permitrootlogin([[:space:]]+|[[:space:]]*=[[:space:]]*)/, "", low)
            sub(/[[:space:]#].*$/, "", low)
            print low
            exit
          }
        }
      ' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null || true
    )"
    if [ "$_first_root" = "yes" ]; then
      printf '%s\n' "FAIL: PermitRootLogin yes is enabled in sshd config"
      has_fail=1
    fi
  else
    printf '%s\n' "UNKNOWN: /etc/ssh/sshd_config not readable"
    has_unknown=1
  fi
fi

if [ "$has_fail" -ne 0 ]; then
  exit 1
fi
if [ "$has_unknown" -ne 0 ]; then
  exit 3
fi
exit 0
