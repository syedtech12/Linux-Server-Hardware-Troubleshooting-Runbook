#!/bin/bash
# A disposable VM only. No device names or paths are accepted as input.
set -Eeuo pipefail
export LC_ALL=C TZ=UTC PATH=/usr/sbin:/usr/bin:/sbin:/bin
umask 077

stop() { printf 'STOP: %s\n' "$*" >&2; exit 1; }
[[ $# == 1 && $1 == --disposable-vm ]] || stop 'Requires a disposable Linux VM.'
[[ $EUID == 0 ]] || stop 'Requires root inside the guest.'
systemd-detect-virt --vm --quiet || stop 'No guest VM detected.'
for tool in mdadm modprobe losetup mkfs.ext4 mount umount mountpoint findmnt lsblk udevadm sha256sum dd; do
    command -v "$tool" >/dev/null || stop "Missing $tool"
done
# A private, single-purpose VM avoids any interaction with existing arrays.
md=/dev/md0
sys=/sys/block/md0/md
[[ ! -e $md && ! -L $md ]] || stop 'md0 already exists.'
if compgen -G '/sys/block/md*' >/dev/null; then stop 'An MD device already exists.'; fi
modprobe loop
modprobe raid456
[[ -r /proc/mdstat ]] || stop 'MD is unavailable.'
work=$(mktemp -d /var/tmp/raid5-lab.XXXXXXXX)
data=$work/data
mkdir "$data"
declare -a members=()
created=0

# Check the mapping before any operation that changes a member or array.
is_ours() {
    local i=$1 dev
    dev=${members[$i]}
    [[ $dev =~ ^/dev/loop[0-9]+$ && -b $dev ]] &&
        [[ $(losetup --list --noheadings --raw --output BACK-FILE "$dev") == "$work/disk$i.img" ]]
}
has_only_our_members() {
    local path dev i matched count=0
    [[ $created == 1 && -b $md && -d $sys ]] || return 1
    [[ $(cat "$sys/level") == raid5 && $(cat "$sys/raid_disks") == 4 ]] || return 1
    for path in /sys/block/md0/slaves/*; do
        [[ -e $path ]] || return 1
        dev=/dev/${path##*/}
        matched=0
        for i in "${!members[@]}"; do
            if [[ $dev == "${members[$i]}" ]] && is_ours "$i"; then matched=1; fi
        done
        [[ $matched == 1 ]] || return 1
        count=$((count+1))
    done
    [[ $count == "$1" ]]
}
cleanup() {
    local rc=$? i
    trap - EXIT
    set +e
    if mountpoint -q "$data"; then
        [[ $(findmnt -n -o SOURCE -M "$data") == "$md" ]] && umount "$data" ||
            stop 'Unexpected mount or unmount failure. Discard the disposable VM.'
    fi
    if [[ $created == 1 ]]; then
        has_only_our_members 4 || has_only_our_members 3 ||
            stop 'Array identity changed. Discard the disposable VM.'
        mdadm --stop "$md" || stop 'Failed to stop the lab array. Discard the VM.'
        udevadm settle --timeout=10 || stop 'Device cleanup timed out. Discard the VM.'
    fi
    for i in "${!members[@]}"; do
        is_ours "$i" || stop 'Loop mapping changed. Discard the disposable VM.'
        losetup --detach "${members[$i]}" || stop 'Loop detach failed. Discard the VM.'
    done
    # Only unlink the specific files in the newly created directory.
    rm -f -- "$work"/disk{0,1,2,3}.img "$work/baseline.sha256" "$work/events.txt"
    rmdir "$data" "$work" || stop 'Temporary files still present. Discard the VM.'
    if [[ $rc == 0 ]]; then
        printf 'Cleanup complete. Temporary array stopped and four loop devices detached.\n'
        printf '=== END RAID5 EVIDENCE ===\n'
    fi
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

wait_ready() {
    local until_s=$((SECONDS+180))
    while ((SECONDS < until_s)); do
        if [[ $(cat "$sys/degraded") == 0 && $(cat "$sys/sync_action") == idle ]] &&
           grep -Fq '[4/4] [UUUU]' /proc/mdstat; then return 0; fi
        sleep 1
    done
    stop 'Did not reach four active members with no recovery running.'
}
stamp() { printf '\n--- %s | %s ---\n' "$1" "$(date -u +%FT%TZ)"; }
state() {
    printf '$ cat /proc/mdstat\n'
    cat /proc/mdstat
    printf 'degraded=%s sync_action=%s\n' "$(cat "$sys/degraded")" "$(cat "$sys/sync_action")"
    printf '$ mdadm --detail /dev/md0\n'
    mdadm --detail "$md"
}
mount_test() {
    mount -o ro,nosuid,nodev,noexec "$md" "$data"
    [[ $(findmnt -n -o SOURCE -M "$data") == "$md" ]] || stop 'Unexpected mount source.'
    [[ $(findmnt -n -o SOURCE -T "$work/baseline.sha256") != "$md" ]] || stop 'Baseline must be outside md0.'
    printf '$ findmnt -n -o SOURCE,FSTYPE,TARGET -T "$data/probe.bin"\n'
    findmnt -n -o SOURCE,FSTYPE,TARGET -T "$data/probe.bin"
}
verify_file() {
    local digest
    mount_test
    printf '$ (cd "$data" && sha256sum -c "$work/baseline.sha256")\n'
    (cd "$data" && sha256sum -c "$work/baseline.sha256")
    # Read the file again with direct I/O to bypass the guest file page cache.
    digest=$(dd if="$data/probe.bin" iflag=direct bs=1M status=none | sha256sum)
    [[ ${digest%% *} == "$(cut -d ' ' -f 1 "$work/baseline.sha256")" ]] ||
        stop 'Direct-read hash mismatch.'
    printf 'Direct-read SHA-256: %s\n' "${digest%% *}"
    umount "$data"
}

printf '=== BEGIN RAID5 EVIDENCE ===\n'
stamp 'New guest run'
grep '^PRETTY_NAME=' /etc/os-release
uname -sr
mdadm --version 2>&1
for i in 0 1 2 3; do
    truncate -s 256M "$work/disk$i.img"
    members+=("$(losetup --find --show --nooverlap "$work/disk$i.img")")
    is_ours "$i" || stop 'Unexpected loop device.'
done
[[ $(printf '%s\n' "${members[@]}" | sort -u | wc -l) == 4 ]] || stop 'Expected four distinct devices.'
[[ ! -e $md && ! -L $md && ! -e /sys/block/md0 ]] || stop 'md0 is no longer free.'
mdadm --create "$md" --run --metadata=1.2 --homehost=raidlab --name=replay \
    --level=5 --raid-devices=4 --bitmap=none --chunk=64 "${members[@]}"
created=1
udevadm settle --timeout=15
wait_ready
has_only_our_members 4 || stop 'Unexpected member set before filesystem creation.'
mkfs.ext4 -q "$md"
mount -o nosuid,nodev,noexec "$md" "$data"
[[ $(findmnt -n -o SOURCE -M "$data") == "$md" ]] || stop 'Unexpected mount source.'
dd if=/dev/urandom of="$data/probe.bin" bs=1M count=32 conv=fsync status=none
(cd "$data" && sha256sum probe.bin) > "$work/baseline.sha256"
umount "$data"

stamp '1. Healthy baseline'
printf '$ lsblk -dn -o NAME,SIZE,TYPE "$md" "${members[@]}"\n'
lsblk -dn -o NAME,SIZE,TYPE "$md" "${members[@]}"
state
printf 'Baseline outside array: '
cat "$work/baseline.sha256"
verify_file

stamp '2. Single member failure'
has_only_our_members 4 && is_ours 1 || stop 'Cannot confirm the test member.'
victim=${members[1]}
mdadm --manage "$md" --fail "$victim"
[[ $(cat "$sys/degraded") == 1 ]] || stop 'Expected one degraded position.'
state
verify_file
[[ $(cat "$sys/degraded") == 1 ]] || stop 'Array state changed during degraded read.'

stamp '3. Recovery in progress'
has_only_our_members 4 && is_ours 1 || stop 'Unexpected member before removal.'
mdadm --manage "$md" --remove "$victim"
# Limit only this temporary array so the progress line is observable.
printf '8192\n' > "$sys/sync_speed_max"
has_only_our_members 3 && is_ours 1 || stop 'Cannot confirm the remaining set and returning disk.'
mdadm --manage "$md" --add-spare "$victim"
seen=0
for attempt in {1..160}; do
    snapshot=$(cat /proc/mdstat)
    if grep -Eq 'recovery[[:space:]]*=[[:space:]]*[1-9][0-9]?\.[0-9]+%' <<< "$snapshot"; then
        printf '$ cat /proc/mdstat\n%s\n' "$snapshot"
        printf 'sync_action=%s sync_completed=%s\n' "$(cat "$sys/sync_action")" "$(cat "$sys/sync_completed")"
        seen=1
        break
    fi
    sleep 0.2
done
[[ $seen == 1 ]] || stop 'No in-progress recovery sample was observed.'
wait_ready

stamp '4. Restored membership'
has_only_our_members 4 || stop 'Unexpected final member set.'
state
verify_file
[[ $(cat "$sys/degraded") == 0 && $(cat "$sys/sync_action") == idle ]] || stop 'Recovery state changed.'
stamp 'Selected kernel events for md0'
if dmesg --color=never | grep -Ei 'md0.*(fail|disabl|recover|resync|active)|((recover|resync|array).*md0)' > "$work/events.txt"; then
    tail -n 16 "$work/events.txt"
else
    printf 'No matching kernel lines available. Check MD status above.\n'
fi
printf 'PASS: 4 active, 3 active, rebuilding, 4 active. All three file checks passed.\n'
