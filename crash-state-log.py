#!/usr/bin/env python3
"""Flight recorder for the silent SoC resets on the Zenbook A16.

Samples machine state twice a second and fdatasync()s every line, so the last
line on disk after a hard reset is at most ~0.5 s older than the reset. The
journal cannot do this: it is only synced periodically, and RAM does not
survive these resets (no pstore).

Needs no root. One file per boot in ~/.local/state/a16-crashlog/, named by
start time and boot id; the newest 40 are kept.

  crash-state-log.py            run the recorder (Ctrl-C to stop)
  crash-state-log.py last [N]   print the last N (default 20) lines of the
                                previous boot's file, i.e. the run-up to a reset
"""
import glob
import os
import sys
import time

DIR = os.path.expanduser("~/.local/state/a16-crashlog")
PERIOD = 0.5
KEEP = 40


def rd(path, default=""):
    try:
        with open(path) as f:
            return f.read().strip()
    except OSError:
        return default


def rdi(path, default=-1):
    try:
        return int(rd(path))
    except ValueError:
        return default


def zones():
    out = {}
    for z in glob.glob("/sys/class/thermal/thermal_zone*"):
        out.setdefault(rd(z + "/type"), z + "/temp")
    return out


def group_max(zs, prefixes):
    best, name = -1, "-"
    for typ, path in zs.items():
        if typ.startswith(prefixes):
            t = rdi(path)
            if t > best:
                best, name = t, typ
    return "%d@%s" % (best // 1000 if best >= 0 else -1, name.replace("-thermal", ""))


def cpu_times():
    res = {}
    with open("/proc/stat") as f:
        for line in f:
            if line.startswith("cpu") and line[3].isdigit():
                p = line.split()
                v = list(map(int, p[1:9]))
                res[int(p[0][3:])] = (sum(v), v[3] + v[4])
    return res


def idle_usage():
    res = {}
    for d in glob.glob("/sys/devices/system/cpu/cpu[0-9]*/cpuidle/state1/usage"):
        res[int(d.split("/")[5][3:])] = rdi(d, 0)
    return res


def aer_total(path):
    tot = 0
    for line in rd(path).splitlines():
        if line.startswith("TOTAL"):
            tot = int(line.split()[-1])
    return tot


def last(n):
    files = sorted(glob.glob(DIR + "/*.log"))
    boot = rd("/proc/sys/kernel/random/boot_id")
    prev = [f for f in files if boot not in f]
    if not prev:
        sys.exit("no log from an earlier boot in " + DIR)
    print("#", prev[-1])
    with open(prev[-1]) as f:
        lines = f.readlines()
    sys.stdout.writelines(lines[:2] + lines[2:][-n:])


def main():
    os.makedirs(DIR, exist_ok=True)
    for old in sorted(glob.glob(DIR + "/*.log"))[:-KEEP]:
        os.unlink(old)
    boot = rd("/proc/sys/kernel/random/boot_id")
    path = "%s/%s-%s.log" % (DIR, time.strftime("%Y%m%d-%H%M%S"), boot)
    fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o644)

    def emit(s):
        os.write(fd, (s + "\n").encode())
        os.fdatasync(fd)

    emit("# %s boot=%s kernel=%s" % (time.strftime("%F %T %z"), boot, rd("/proc/version")))
    emit("# cmdline: " + rd("/proc/cmdline"))

    zs = zones()
    # The EC fan/pwm attributes are deliberately not sampled: every read is an
    # I2C transaction on a84000.i2c, and this recorder must not add bus traffic.
    pols = sorted(glob.glob("/sys/devices/system/cpu/cpufreq/policy*"),
                  key=lambda p: int(p.rsplit("policy", 1)[1]))
    clusters = [[int(c) for c in rd(p + "/related_cpus").split()] for p in pols]
    gpu = "/sys/class/devfreq/3d00000.gpu"
    ps = "/sys/class/power_supply/"
    rp = "/sys/bus/pci/devices/0005:00:00.0/"
    rpm = {
        "gpu": "/sys/devices/platform/soc@0/3d00000.gpu/power/runtime_status",
        "iris": "/sys/devices/platform/soc@0/aa00000.video-codec/power/runtime_status",
    }

    prev_cpu, prev_idle = cpu_times(), idle_usage()
    nxt = time.monotonic()
    while True:
        nxt += PERIOD
        time.sleep(max(0.0, nxt - time.monotonic()))
        cur_cpu, cur_idle = cpu_times(), idle_usage()
        f = ["%s up=%.1f" % (time.strftime("%T"), time.clock_gettime(time.CLOCK_BOOTTIME))]

        ac = max(rdi(ps + "qcom-battmgr-ac/online", 0), rdi(ps + "qcom-battmgr-usb/online", 0))
        f.append("ac=%d bat=%s%%/%s/%.1fW" % (
            ac, rd(ps + "qcom-battmgr-bat/capacity", "?"),
            rd(ps + "qcom-battmgr-bat/status", "?")[:4],
            rdi(ps + "qcom-battmgr-bat/power_now", 0) / 1e6))

        # per cluster: requested/max MHz, governor initial, @delivered MHz (AMU), busy %, idle entries
        for p, cpus in zip(pols, clusters):
            tot = sum(cur_cpu[c][0] - prev_cpu[c][0] for c in cpus if c in cur_cpu and c in prev_cpu)
            idl = sum(cur_cpu[c][1] - prev_cpu[c][1] for c in cpus if c in cur_cpu and c in prev_cpu)
            ent = sum(cur_idle.get(c, 0) - prev_idle.get(c, 0) for c in cpus)
            f.append("c%s=%d/%d%s@%d,%d%%,i%d" % (
                cpus[0], rdi(p + "/scaling_cur_freq") // 1000, rdi(p + "/scaling_max_freq") // 1000,
                rd(p + "/scaling_governor")[:1], rdi(p + "/cpuinfo_avg_freq", 0) // 1000,
                100 * (tot - idl) // tot if tot else 0, ent))
        f.append("boost=" + rd("/sys/devices/system/cpu/cpufreq/boost", "?"))

        f.append("Tcpu=" + group_max(zs, ("cpu-", "cpullc", "cpuillc")))
        f.append("Tgpu=" + group_max(zs, ("gpu",)))
        f.append("Tsoc=" + group_max(zs, ("aoss", "qmx", "ddr", "video", "nsp", "camera")))
        f.append("Tpmic=" + group_max(zs, ("pm",)))

        f.append("gpu=%dMHz,%s" % (rdi(gpu + "/cur_freq", 0) // 1000000, rd(rpm["gpu"], "?")[:4]))
        f.append("iris=" + rd(rpm["iris"], "?")[:4])
        f.append("nvme=%s,cor%d,nf%d,f%d" % (
            rd(rp + "current_link_speed", "?").split(" ")[0],
            aer_total(rp + "aer_dev_correctable"), aer_total(rp + "aer_dev_nonfatal"),
            aer_total(rp + "aer_dev_fatal")))
        f.append("load=" + " ".join(rd("/proc/loadavg").split()[:1] + rd("/proc/loadavg").split()[3:4]))

        emit(" ".join(f))
        prev_cpu, prev_idle = cur_cpu, cur_idle


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "last":
        last(int(sys.argv[2]) if len(sys.argv) > 2 else 20)
    else:
        try:
            main()
        except KeyboardInterrupt:
            pass
