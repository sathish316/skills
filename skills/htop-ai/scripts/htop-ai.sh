#!/usr/bin/env bash
set -euo pipefail

script_path="$(readlink -f -- "${BASH_SOURCE[0]}")"
script_dir="$(dirname -- "$script_path")"
default_config="$(dirname -- "$script_dir")/htop-ai.yaml"

exec python3 - "$default_config" "$@" <<'PY'
import argparse
import json
import os
import re
import sys
import time


def scalar(value):
    value = value.strip()
    if not value:
        return ""
    if value.startswith("[") or value.startswith('"'):
        return json.loads(value)
    if value in ("true", "false"):
        return value == "true"
    try:
        return json.loads(value)
    except json.JSONDecodeError:
        return value.strip("'")


def read_config(path):
    result = {"groups": []}
    current = None
    try:
        lines = open(path, encoding="utf-8").read().splitlines()
    except OSError as exc:
        raise ValueError(f"cannot read config {path}: {exc}") from exc
    for line_number, raw in enumerate(lines, 1):
        stripped = raw.strip()
        if not stripped or stripped.startswith("#"):
            continue
        indent = len(raw) - len(raw.lstrip(" "))
        if indent == 0:
            key, sep, value = stripped.partition(":")
            if not sep:
                raise ValueError(f"{path}:{line_number}: expected key: value")
            if key == "groups":
                continue
            result[key] = scalar(value)
        elif indent == 2 and stripped.startswith("- "):
            current = {}
            result["groups"].append(current)
            key, sep, value = stripped[2:].partition(":")
            if not sep:
                raise ValueError(f"{path}:{line_number}: expected group key: value")
            current[key.strip()] = scalar(value)
        elif indent == 4 and current is not None:
            key, sep, value = stripped.partition(":")
            if not sep:
                raise ValueError(f"{path}:{line_number}: expected group key: value")
            current[key.strip()] = scalar(value)
        else:
            raise ValueError(f"{path}:{line_number}: unsupported YAML indentation")
    if not result["groups"]:
        raise ValueError(f"{path}: no process groups configured")
    ids = set()
    for group in result["groups"]:
        for key in ("id", "label"):
            if not isinstance(group.get(key), str) or not group[key]:
                raise ValueError(f"each group needs a nonempty {key}")
        if group["id"] in ids:
            raise ValueError(f"duplicate group id: {group['id']}")
        ids.add(group["id"])
        for key in ("names", "arg_patterns"):
            if not isinstance(group.get(key, []), list):
                raise ValueError(f"{group['id']}.{key} must be an array")
        group.setdefault("names", [])
        group.setdefault("arg_patterns", [])
        group.setdefault("env_any", [])
        group.setdefault("include_descendants", False)
        for pattern in group["arg_patterns"]:
            try:
                re.compile(pattern, re.IGNORECASE)
            except re.error as exc:
                raise ValueError(f"bad regex in {group['id']}: {exc}") from exc
    return result


def process_snapshot():
    processes = {}
    for entry in os.scandir("/proc"):
        if not entry.name.isdigit():
            continue
        pid = int(entry.name)
        try:
            stat = open(f"/proc/{pid}/stat", encoding="utf-8").read()
            close = stat.rfind(")")
            if close < 0:
                continue
            comm = stat[stat.find("(") + 1 : close]
            fields = stat[close + 2 :].split()
            ppid = int(fields[1])
            cpu_ticks = int(fields[11]) + int(fields[12])
            start_ticks = int(fields[19])
            rss_pages = max(0, int(fields[21]))
            raw_args = open(f"/proc/{pid}/cmdline", "rb").read()
            argv = [part.decode("utf-8", "replace") for part in raw_args.split(b"\0") if part]
        except (OSError, ValueError, IndexError):
            continue
        try:
            exe = os.readlink(f"/proc/{pid}/exe")
        except OSError:
            exe = ""
        selected_env = {}
        try:
            raw_env = open(f"/proc/{pid}/environ", "rb").read()
            for item in raw_env.split(b"\0"):
                key, sep, value = item.partition(b"=")
                if sep and key in (b"HC_TERMINAL_ID", b"HC_TERMINAL_SOCKET", b"HC_SCOPE"):
                    selected_env[key.decode()] = value.decode("utf-8", "replace")
        except OSError:
            pass
        processes[pid] = {
            "pid": pid,
            "ppid": ppid,
            "comm": comm,
            "argv": argv,
            "exe": exe,
            "env": selected_env,
            "ticks": cpu_ticks,
            "start": start_ticks,
            "rss_pages": rss_pages,
        }
    return processes


def basenames(proc):
    names = {proc["comm"].casefold()}
    if proc["argv"]:
        names.add(os.path.basename(proc["argv"][0]).casefold())
    if proc["exe"]:
        names.add(os.path.basename(proc["exe"]).casefold())
    return names


def direct_group(proc, groups):
    names = basenames(proc)
    command = " ".join(proc["argv"] + [proc["exe"], proc["comm"]])
    for group in groups:
        if names.intersection(name.casefold() for name in group["names"]):
            return group["id"]
        for pattern in group["arg_patterns"]:
            if re.search(pattern, command, re.IGNORECASE):
                return group["id"]
    for group in groups:
        if any(key in proc["env"] for key in group.get("env_any", [])):
            return group["id"]
    return None


def assign_groups(processes, groups):
    direct = {pid: direct_group(proc, groups) for pid, proc in processes.items()}
    direct = {pid: group_id for pid, group_id in direct.items() if group_id}
    by_id = {group["id"]: group for group in groups}
    parent_rules = {}
    for group in groups:
        if group.get("parent"):
            parent_rules[group["parent"]] = group["id"]

    assigned = {}
    for pid, proc in processes.items():
        if pid in direct:
            assigned[pid] = direct[pid]
            continue
        ancestor = proc["ppid"]
        visited = set()
        while ancestor in processes and ancestor not in visited:
            visited.add(ancestor)
            root_id = direct.get(ancestor)
            if root_id:
                if by_id[root_id].get("include_descendants"):
                    assigned[pid] = root_id
                    break
                child_id = parent_rules.get(root_id)
                if child_id:
                    assigned[pid] = child_id
                    break
            ancestor = processes[ancestor]["ppid"]
    return assigned


def main():
    parser = argparse.ArgumentParser(
        description="Summarize configured app and agent process trees on Linux."
    )
    parser.add_argument("--format", choices=("table", "json", "csv"), default="table")
    parser.add_argument("--interval", type=float, help="CPU sample interval in seconds")
    parser.add_argument("--config", help="alternate YAML config path")
    args = parser.parse_args(sys.argv[2:])
    config_path = args.config or sys.argv[1]
    try:
        config = read_config(config_path)
        interval = args.interval if args.interval is not None else float(
            config.get("sample_interval_seconds", 0.5)
        )
        if not (0.05 <= interval <= 30):
            raise ValueError("interval must be between 0.05 and 30 seconds")
        before = process_snapshot()
        started = time.monotonic()
        time.sleep(interval)
        after = process_snapshot()
        elapsed = time.monotonic() - started
        assigned = assign_groups(after, config["groups"])
    except (OSError, ValueError, TypeError) as exc:
        print(f"htop-ai: {exc}", file=sys.stderr)
        return 2

    ticks_per_second = os.sysconf("SC_CLK_TCK")
    page_size = os.sysconf("SC_PAGE_SIZE")
    cpu_by_pid = {}
    for pid, proc in after.items():
        previous = before.get(pid)
        if previous and previous["start"] == proc["start"]:
            delta = max(0, proc["ticks"] - previous["ticks"])
            cpu_by_pid[pid] = delta / ticks_per_second / elapsed * 100.0
        else:
            cpu_by_pid[pid] = 0.0

    rows = []
    for group in config["groups"]:
        members = [proc for pid, proc in after.items() if assigned.get(pid) == group["id"]]
        if group.get("per_core"):
            buckets = {}
            socket_key = group.get("terminal_socket_env", "")
            scope_key = group.get("core_scope_env", "")
            for proc in members:
                identity = proc["env"].get(socket_key) or proc["env"].get(scope_key) or "unknown"
                buckets.setdefault(identity, []).append(proc)
            if not buckets:
                buckets["unknown"] = []
        else:
            buckets = {group["id"]: members}

        for identity, bucket_members in buckets.items():
            socket_value = ""
            terminal_count = None
            label = group["label"]
            if group.get("per_core"):
                socket_key = group.get("terminal_socket_env", "")
                terminal_key = group.get("terminal_id_env", "")
                if bucket_members:
                    socket_value = bucket_members[0]["env"].get(socket_key, "")
                if identity != "unknown":
                    if socket_value:
                        short_id = os.path.basename(socket_value)
                        if short_id.endswith(".sock"):
                            short_id = short_id[:-5]
                    else:
                        short_id = identity[:8]
                    label += " [" + short_id + "]"
                terminal_count = len({proc["env"].get(terminal_key) for proc in bucket_members if proc["env"].get(terminal_key)})
            cpu = sum(cpu_by_pid[proc["pid"]] for proc in bucket_members)
            rss = sum(proc["rss_pages"] for proc in bucket_members) * page_size / (1024 * 1024)
            row = {
                "group": label,
                "processes": len(bucket_members),
                "cpu_percent": round(cpu, 2),
                "rss_mib": round(rss, 2),
            }
            if group.get("per_core"):
                row["terminal_socket"] = socket_value or None
                row["terminals"] = terminal_count
            rows.append(row)
    total = {
        "group": "Total tracked",
        "processes": sum(row["processes"] for row in rows),
        "cpu_percent": round(sum(row["cpu_percent"] for row in rows), 2),
        "rss_mib": round(sum(row["rss_mib"] for row in rows), 2),
    }
    pid_one = after.get(1, {})
    pid_one_command = " ".join(pid_one.get("argv", []) + [pid_one.get("exe", "")])
    scope = "codex-sandbox" if "codex-linux-sandbox" in pid_one_command else "current-process-namespace"

    if args.format == "json":
        print(json.dumps({
            "sample_interval_seconds": round(elapsed, 3),
            "process_scope": scope,
            "cpu_basis": "percent of one logical CPU; 100% equals one core",
            "memory_basis": "RSS MiB; shared pages may be counted in multiple processes",
            "groups": rows,
            "total": total,
        }, separators=(",", ":")))
    elif args.format == "csv":
        print("group,processes,cpu_percent,rss_mib,terminal_socket,terminals,process_scope")
        for row in rows + [total]:
            fields = [row["group"], str(row["processes"]), f"{row['cpu_percent']:.2f}", f"{row['rss_mib']:.2f}", row.get("terminal_socket") or "", str(row.get("terminals", "")), scope]
            print(",".join('"' + value.replace('"', '""') + '"' if "," in value or '"' in value else value for value in fields))
    else:
        print(f"{'Process group':<31} {'Count':>5} {'CPU %':>8} {'RSS MiB':>9}")
        for row in rows + [total]:
            print(f"{row['group']:<31} {row['processes']:>5d} {row['cpu_percent']:>8.2f} {row['rss_mib']:>9.2f}")
        print(f"CPU: 100% = one logical CPU; RSS may double-count shared pages. Scope: {scope}; sample: {elapsed:.2f}s.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY
