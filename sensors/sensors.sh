
#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/lib/common.sh"

sensors_once() {
    local cpu ram temp gpu_temp gpu_util gpu_name updated

    cpu="$(read_value "$DATA/current.env" cpu N/A)"
    ram="$(read_value "$DATA/current.env" ram N/A)"
    temp="$(read_value "$DATA/current.env" temperature N/A)"
    gpu_temp="$(read_value "$DATA/current.env" gpu_temperature N/A)"
    gpu_util="$(read_value "$DATA/current.env" gpu_util N/A)"
    gpu_name="$(read_value "$DATA/current.env" gpu_name "Not detected")"

    updated="$(date '+%F %T')"

    {
        printf 'status=ACTIVE\n'
        printf 'cpu_usage=%s\n' "$cpu"
        printf 'ram_usage=%s\n' "$ram"
        printf 'cpu_temperature=%s\n' "$temp"
        printf 'gpu_temperature=%s\n' "$gpu_temp"
        printf 'gpu_utilization=%s\n' "$gpu_util"
        printf 'gpu_name=%s\n' "$gpu_name"
        printf 'updated=%s\n' "$updated"
    } | write_atomic "$DATA/sensors.env"
}

if [[ "${1:-}" == "--once" ]]; then
    sensors_once
    exit 0
fi

while true; do
    sensors_once || log_event ERROR "Sensors module failed"
    sleep 5
done
