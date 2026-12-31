#!/sbin/sh
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

LOGFILE="/tmp/recovery.log"
VENDOR_BLOCK="/dev/block/mapper/vendor"
VENDOR_MOUNT="/tmp/vendor"
TEE_OUT="/vendor/tee"
TEE_DRIVER_OUT="$TEE_OUT/driver"

log_msg() {
  echo "I:extract_ta: $1" >> "$LOGFILE"
}

fail() {
  log_msg "ERROR: $1"
  umount "$VENDOR_MOUNT" 2>/dev/null
  rm -rf "$VENDOR_MOUNT"
  setprop crypto.ready 0
  exit 1
}

copy_required() {
  src="$1"
  dst="$2"

  if [ ! -s "$src" ]; then
    log_msg "Missing required TA/driver: $src"
    return 1
  fi

  if ! cp -p "$src" "$dst"; then
    log_msg "Copy failed: $src"
    return 1
  fi

  [ -s "$dst" ]
}

# Never signal readiness until every required item has been copied.
setprop crypto.ready 0

while [ ! -e "$VENDOR_BLOCK" ]; do
  sleep 1
done

mkdir -p "$VENDOR_MOUNT" || fail "Cannot create temporary Vendor mountpoint"
mount -o ro "$VENDOR_BLOCK" "$VENDOR_MOUNT" || fail "Cannot mount dynamic Vendor"

model=$(getprop ro.boot.em.model)
case "$model" in
  "SM-A546E")
    if [ -d "$VENDOR_MOUNT/tee_sea" ]; then
      tee_dir="$VENDOR_MOUNT/tee_sea"
    else
      tee_dir="$VENDOR_MOUNT/tee"
    fi
    ;;
  "SM-A546B")
    if [ -d "$VENDOR_MOUNT/tee_eur" ]; then
      tee_dir="$VENDOR_MOUNT/tee_eur"
    else
      tee_dir="$VENDOR_MOUNT/tee"
    fi
    ;;
  *)
    tee_dir="$VENDOR_MOUNT/tee"
    ;;
esac

[ -d "$tee_dir" ] || fail "Vendor TEE directory not found: $tee_dir"

mkdir -p "$TEE_DRIVER_OUT" || fail "Cannot create TEE output directories"
chmod 0755 "$TEE_OUT" "$TEE_DRIVER_OUT" 2>/dev/null

copy_required "$tee_dir/driver/00000000-0000-0000-0000-53626f786476" \
  "$TEE_DRIVER_OUT/00000000-0000-0000-0000-53626f786476" ||
  fail "Crypto Manager Driver unavailable"

copy_required "$tee_dir/driver/00000000-0000-0000-0000-494363447256" \
  "$TEE_DRIVER_OUT/00000000-0000-0000-0000-494363447256" ||
  fail "ICCC Driver unavailable"

copy_required "$tee_dir/00000000-0000-0000-0000-4b45594d5354" \
  "$TEE_OUT/00000000-0000-0000-0000-4b45594d5354" ||
  fail "KeyMint TA unavailable"

copy_required "$tee_dir/00000000-0000-0000-0000-0053545354ab" \
  "$TEE_OUT/00000000-0000-0000-0000-0053545354ab" ||
  fail "TZ_ICCC TA unavailable"

copy_required "$tee_dir/00000000-0000-0000-0000-474154454b45" \
  "$TEE_OUT/00000000-0000-0000-0000-474154454b45" ||
  fail "Gatekeeper TA unavailable"

umount "$VENDOR_MOUNT" || fail "Could not unmount temporary Vendor"
rm -rf "$VENDOR_MOUNT"

setprop crypto.ready 1
log_msg "Required TEE files copied; crypto.ready=1"
exit 0
