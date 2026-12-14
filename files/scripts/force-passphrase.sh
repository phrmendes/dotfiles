#!/bin/sh
set -u

# Name of the LUKS mapping and the systemd-cryptsetup binary for the TPM attempt.
name=${NAME:?}
systemd_cryptsetup=${CRYPTSETUP:?}

# Partition that holds the stamp file.
esp=${ESP:?}

# File on that partition with the time of the last boot that asked for the passphrase.
stamp=${STAMP:?}

# Seconds that the PIN works after a boot that asked for the passphrase.
interval=${INTERVAL:?}

# Seconds that the TPM attempt can take before the script asks for the passphrase.
tpm_timeout=${TPM_TIMEOUT:?}

# Where the script mounts the partition to read the stamp.
mnt=/run/force-passphrase

# Flag that tells the running system that this boot unlocked the disk with the passphrase.
forced_flag=/run/passphrase-forced

# Read the crypttab line of the mapping into dev, key and opts.
read_crypttab() {
  while read -r entry dev key opts; do
    [ "$entry" = "$name" ] && return 0
  done </etc/crypttab

  echo "force-passphrase: no crypttab entry for $name" >&2
  return 1
}

# Keep the crypttab options that are not TPM options in base_opts.
split_opts() {
  base_opts=
  IFS=,
  for opt in "${opts[@]}"; do
    case $opt in
    tpm2-* | token-timeout=*) ;;
    *) base_opts=${base_opts:+$base_opts,}$opt ;;
    esac
  done
  unset IFS
}

# Print the cryptsetup flags that match the crypttab options.
cryptsetup_flags() {
  IFS=,
  for opt in "${opts[@]}"; do
    case $opt in
    discard) printf '%s\n' --allow-discards ;;
    no-read-workqueue) printf '%s\n' --perf-no_read_workqueue ;;
    no-write-workqueue) printf '%s\n' --perf-no_write_workqueue ;;
    esac
  done
  unset IFS
}

# Wait up to ten seconds for the TPM and the ESP to appear.
wait_for_devices() {
  waited=0
  while [ ! -e /dev/tpmrm0 ] || [ ! -e "$esp" ]; do
    [ "$waited" -lt 100 ] || return 0
    sleep 0.1
    waited=$((waited + 1))
  done
}

# Print the time of the last passphrase boot in seconds, or 0 when none is on record.
read_stamp() {
  last=0
  mkdir -p "$mnt"

  if mount -t vfat -o ro "$esp" "$mnt"; then
    if [ -r "$mnt/$stamp" ]; then
      last=$(cat "$mnt/$stamp")
    fi
    umount "$mnt"
  fi

  case $last in
  "" | *[!0-9]*) last=0 ;;
  esac
  printf '%s\n' "$last"
}

# Succeed when the age is over the interval, or negative because the clock went back.
passphrase_due() {
  [ "$1" -lt 0 ] || [ "$1" -ge "$interval" ]
}

# Succeed when the TPM can unlock the disk in this boot.
tpm_allowed() {
  if [ ! -e /dev/tpmrm0 ]; then
    echo "force-passphrase: no TPM, the passphrase is needed"
    return 1
  fi

  age=$(($(date +%s) - $(read_stamp)))

  if passphrase_due "$age"; then
    echo "force-passphrase: the last passphrase boot is too old, the passphrase is needed"
    return 1
  fi

  echo "force-passphrase: the PIN stays on for $((interval - age)) more seconds"
}

# Try the TPM for a limited time. Succeed when the disk is open. The PIN prompt is part of this attempt.
unlock_with_tpm() {
  timeout "$tpm_timeout" "$systemd_cryptsetup" attach "$name" "$dev" "$key" "${base_opts:+$base_opts,}tpm2-device=auto,token-timeout=10s"
}

# Ask for the passphrase and open the disk without any LUKS token. Try three times.
unlock_with_passphrase() {
  "$systemd_cryptsetup" detach "$name" 2>/dev/null
  flags=$(cryptsetup_flags)
  tries=0
  while [ "$tries" -lt 3 ]; do
    tries=$((tries + 1))
    secret=$(systemd-ask-password --timeout=0 --id="cryptsetup:$dev" --icon=drive-harddisk "Please enter passphrase for disk $name:") || continue
    # $flags holds whole words without spaces.
    # shellcheck disable=SC2086
    if printf '%s' "$secret" | cryptsetup open --type luks --disable-external-tokens --key-file=- "$flags" "$dev" "$name"; then
      touch "$forced_flag"
      return 0
    fi
  done
  return 1
}

wait_for_devices
read_crypttab || exit 1
split_opts

if tpm_allowed && unlock_with_tpm; then
  exit 0
fi

echo "force-passphrase: asking for the passphrase"
unlock_with_passphrase
