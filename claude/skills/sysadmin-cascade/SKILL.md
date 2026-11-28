---
name: sysadmin-cascade
description: Run system administration on my own Linux machine one step at a time, through numbered sudo scripts in a lab folder that write their output to text files Claude reads back. Use when asked to upgrade, clean up, remove software, diagnose or reconfigure the system (packages, services, login manager, autostart, disks, drivers, keyrings), or when I ask to work "paso a paso" or "en cascada".
---

# Sysadmin in cascade

Change the system one step at a time. I approve each step by running it. Claude
reads the result before it proposes the next step. Talk to me in Spanish.

## The cascade

1. Investigate with read-only commands, and gather the evidence first.
2. Propose one step only. Never lay out a roadmap of the steps after it.
3. Write that step as a numbered script in the lab folder and stop.
4. I run it with sudo and tell you when it is done.
5. Read its result file and check the live state yourself. Then analyze it, and
   only then propose the next step.

## What Claude runs and what I run

| Action                                                    | Who                                  |
| --------------------------------------------------------- | ------------------------------------ |
| Read-only checks, no sudo needed                          | Claude, directly, without asking     |
| `apt-get -s` simulations, which work without root         | Claude, directly                     |
| A change I asked for, in my home, with no root, easy to undo | Claude, directly, then reports it |
| Anything that needs root                                  | A script that I run with sudo        |

Never run `sudo` yourself.

Read-only checks include `dpkg -l`, `apt-cache`, `apt-mark showmanual`,
`systemctl status`, `systemctl --user list-units`, `journalctl`, `busctl`,
`/proc/<pid>/cgroup`, and `cat` on configuration files.

## The lab folder

- One folder per topic: `~/Documents/lab-<tema>/`, for example
  `~/Documents/lab-limpieza-gnome/`.
- Scripts: `NN-descripcion-corta.sh`, numbered in order, with Spanish names.
- `resultados/`: the output of each script, `NN-descripcion-corta.txt`.
- `respaldos/`: copies of whatever a step changes, so it can be put back.
- A script that has run is history. When it fails or falls short, never edit it.
  Write the fix as the next number.
- Temporary files go in the session scratchpad, never in the lab folder.

## Script rules

- Bash, with `set -u` and `LC_ALL=C`, and refuse to run without root.
- Send all output to the screen and to `resultados/` with `tee`.
- Never overwrite a previous result. When the file exists, add the time to the
  name. I sometimes run a script twice, and the first output is the one that
  matters.
- Print every command before it runs, and its exit code when it fails.
- Use numbered sections in this order: state before, backup, simulation,
  change, verification.
- Give the results back to the user who ran sudo, with `chown` to `$SUDO_USER`.
- End with `Resultado en: <path>`.
- Before handing it over, run `chmod +x` and `bash -n` on it. Also test its
  safety checks without root where you can, for example against an `apt-get -s`
  simulation.

```bash
#!/usr/bin/env bash
set -u
export LC_ALL=C
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_SUSPEND=1

if [[ $EUID -ne 0 ]]; then
  echo "Ejecutalo con sudo: sudo $0"
  exit 1
fi

LAB_DIR="$(dirname "$(readlink -f "$0")")"
STEP_NAME="$(basename "$0" .sh)"
OUTPUT_FILE="$LAB_DIR/resultados/$STEP_NAME.txt"
[[ -e "$OUTPUT_FILE" ]] && OUTPUT_FILE="$LAB_DIR/resultados/$STEP_NAME-$(date +%H%M%S).txt"
OWNER="${SUDO_USER:-root}"
mkdir -p "$LAB_DIR/resultados" "$LAB_DIR/respaldos"
exec > >(tee -a "$OUTPUT_FILE") 2>&1

print_section() {
  printf '\n\n########## %s ##########\n' "$1"
}

run_command() {
  printf '\n$ %s\n' "$1"
  bash -c "$1"
  local exit_code=$?
  (( exit_code == 0 )) || echo ">>> Termino con codigo $exit_code"
  return $exit_code
}

finish() {
  chown -R "$OWNER:$OWNER" "$LAB_DIR/resultados" "$LAB_DIR/respaldos"
  echo
  echo "Resultado en: $OUTPUT_FILE"
  exit "$1"
}

stop_with_error() {
  echo
  echo ">>> DETENIDO: $1"
  finish 1
}

fuser /var/lib/dpkg/lock /var/lib/dpkg/lock-frontend >/dev/null 2>&1 && stop_with_error "APT o dpkg se estan ejecutando."

print_section "1. ESTADO ANTES"
print_section "2. RESPALDO"
print_section "3. SIMULACION"
print_section "4. CAMBIO"
print_section "5. VERIFICACION"
finish 0
```

## Destructive steps

- Simulate first, inside the script, and stop on anything unexpected. For APT:

  ```bash
  SIMULATION="$(apt-get -s purge --autoremove "${PACKAGES[@]}" 2>&1)"
  grep -qE '^E:' <<< "$SIMULATION" && stop_with_error "La simulacion fallo."
  grep -qE '^Inst ' <<< "$SIMULATION" && stop_with_error "APT quiere instalar paquetes, no estaba previsto."
  for critical_package in $CRITICAL_PACKAGES; do
    grep -qE "^(Remv|Purg) $critical_package(:amd64)? " <<< "$SIMULATION" && stop_with_error "Se quitaria el paquete critico $critical_package."
  done
  REMOVAL_COUNT="$(grep -cE '^(Remv|Purg) ' <<< "$SIMULATION")"
  (( REMOVAL_COUNT <= MAXIMUM_REMOVALS )) || stop_with_error "APT quiere quitar $REMOVAL_COUNT paquetes, mas de lo esperado."
  ```

- Read the full autoremove list before you write the script. Packages I depend
  on can be marked as automatic, and autoremove would take them: audio, network,
  NSS modules, certificates. Protect them first with `apt-mark manual`, inside
  the script.
- `CRITICAL_PACKAGES` lists what must survive: the desktop, the login manager,
  network, audio, sudo, apt, dpkg, the kernel, and services I use, such as
  Docker or Tailscale.
- Check preconditions before you change anything. For example, never remove a
  login manager unless the new one is already active.
- Back up whatever you modify to `respaldos/`. When a step is risky, give me the
  command to roll it back, so I can run it from a text console if the desktop
  breaks.

## Fixes that last

- Prefer fixes that survive package upgrades over editing files that a package
  owns:
  - `dpkg-divert --local --rename` for package files.
  - `apt-mark manual` for dependencies.
  - Drop-in files and configuration in `/etc` or `/etc/xdg`.
- Before you trust a disabling trick, check how the tool reads its folder.
  systemd's autostart generator reads every file in an autostart folder,
  whatever its extension, so a disabled entry must move out of the folder.
- Check whether an installer or a service writes the file again. For example,
  a postinst script that runs `systemctl enable`, or a daemon that rewrites its
  autostart entry at every boot.
- Address disks by UUID only. NVMe device names can swap between boots.

## When a step does not work

Say so plainly. Find the real cause with evidence before you write the next
script, and say what was wrong in the earlier one.

To find who started a process:
- Read its parent, `/proc/<pid>/cgroup` and the journal around its start time.
- A unit named `app-<name>@autostart.service` came from autostart.
- A unit named `app-<name>@<uuid>.service` was launched by the desktop, for
  example by session restore.

## Shell caveat

My shell is zsh. An unquoted `$VAR` that holds a list does not split into words,
and `==` at the start of an `echo` argument fails. Run multi-word lists through
`bash -c` or a bash array.

## How to reply

Keep each reply short, in Spanish, with these parts:

1. What you found, with the evidence: versions, timestamps, unit names, file
   contents.
2. What the step does, what it protects, and when it stops without touching
   anything.
3. The command, in a code block, with the full path:
   `sudo ~/Documents/lab-<tema>/NN-descripcion.sh`.
4. What I should do afterwards, such as reboot or log out and back in, and what
   to tell you.

At the end of the work, give a short summary of what changed and what is left
for me to do. If memory is available, save the facts a later session needs:
the lab folder, what changed, and deferred tasks with their dates.
