set shell := ["bash", "-euo", "pipefail", "-c"]

repo_path := "/etc/nixos/gamebrosting"
ssh_user := "brodino"
ssh_host := "gamebrosting"
ssh_key := "~/.ssh/id_ed25519"
proxy := "cloudflared access ssh --hostname direct.brodino.net"
ssh_opts := ""

default:
    just --list

fmt:
    alejandra .

check:
    nix flake check --accept-flake-config

build:
    nix build .#nixosConfigurations.gamebrosting.config.system.build.toplevel --accept-flake-config

build-vm:
    nix build .#nixosConfigurations.gamebrosting-vm.config.system.build.vm --accept-flake-config

vm:
    QEMU_OPTS="${QEMU_OPTS:--nographic}" nix run .#gamebrosting-vm --accept-flake-config

vm-ssh:
    ssh -o IdentitiesOnly=yes -i {{ssh_key}} -p 2222 localhost

sops-edit:
    SOPS_AGE_KEY_FILE=secrets/gamebrosting-host.age sops secrets/secrets.yaml

sops-updatekeys:
    SOPS_AGE_KEY_FILE=secrets/gamebrosting-host.age sops updatekeys secrets/secrets.yaml

_ensure-disks-finalized:
    ! rg -q 'REPLACE_WITH_HETZNER_DISK' hosts/gamebrosting/default.nix || (echo "Replace Hetzner disk IDs in hosts/gamebrosting/default.nix first." >&2; exit 1)

_ensure-host-key:
    test -f secrets/gamebrosting-host.age || (echo "Missing secrets/gamebrosting-host.age. Generate/enroll a host Age key first." >&2; exit 1)

# Generate hosts/gamebrosting/facter.json from a Hetzner rescue system. Usage: TARGET_HOST=root@1.2.3.4 just generate-facter
generate-facter:
    #!/usr/bin/env bash
    set -euo pipefail
    : "${TARGET_HOST:?Set TARGET_HOST=root@<hetzner-ip>}"

    nix run github:nix-community/nixos-anywhere -- \
        --flake .#gamebrosting \
        --target-host "$TARGET_HOST" \
        --build-on local \
        --no-substitute-on-destination \
        --generate-hardware-config nixos-facter hosts/gamebrosting/facter.json \
        --phases kexec

# Install NixOS on the Hetzner rescue system. Usage: TARGET_HOST=root@1.2.3.4 just install
install: _ensure-disks-finalized _ensure-host-key
    #!/usr/bin/env bash
    set -euo pipefail
    : "${TARGET_HOST:?Set TARGET_HOST=root@<hetzner-ip>}"

    extra_dir=$(mktemp -d)
    cleanup() {
        rm -rf "$extra_dir"
    }
    trap cleanup EXIT

    mkdir -p "$extra_dir{{repo_path}}"
    rsync -a --delete \
        --exclude '.direnv' \
        --exclude '.envrc' \
        --exclude 'result' \
        --exclude 'result-*' \
        --exclude '*.qcow2' \
        ./ "$extra_dir{{repo_path}}/"

    nix run github:nix-community/nixos-anywhere -- \
        --flake .#gamebrosting \
        --target-host "$TARGET_HOST" \
        --build-on local \
        --no-substitute-on-destination \
        --generate-hardware-config nixos-facter hosts/gamebrosting/facter.json \
        --extra-files "$extra_dir"

    echo "Installed. Configure Cloudflare Access for {{ssh_host}} -> ssh://localhost:22, then use: just ssh"

# Push this checkout to the server copy and switch from /etc/nixos/gamebrosting.
deploy: _ensure-host-key
    #!/usr/bin/env bash
    set -euo pipefail
    rsync_ssh="ssh {{ssh_opts}}"
    remote="{{ssh_user}}@{{ssh_host}}"
    tmp_dir=$(ssh {{ssh_opts}} "$remote" 'mktemp -d')
    cleanup() {
        ssh {{ssh_opts}} "$remote" "rm -rf '$tmp_dir'" >/dev/null 2>&1 || true
    }
    trap cleanup EXIT

    rsync -az --delete --progress \
        --exclude '.direnv' \
        --exclude '.envrc' \
        --exclude 'result' \
        --exclude 'result-*' \
        --exclude '*.qcow2' \
        -e "$rsync_ssh" \
        ./ "$remote:$tmp_dir/"

    ssh {{ssh_opts}} "$remote" "\
        sudo mkdir -p {{repo_path}} && \
        sudo rsync -a --delete '$tmp_dir/' {{repo_path}}/ && \
        sudo chown -R root:root {{repo_path}} && \
        sudo nixos-rebuild switch --flake {{repo_path}}#gamebrosting --accept-flake-config"

ssh:
    ssh {{ssh_opts}} {{ssh_user}}@{{ssh_host}}

status:
    ssh {{ssh_opts}} {{ssh_user}}@{{ssh_host}} "\
        systemctl --no-pager --full status cloudflared-tunnel || true; \
        systemctl --no-pager --full status pelican-wings phpfpm-pelican || true; \
        systemctl --no-pager --full status gamebrosting-compose-metrics || true; \
        systemctl --no-pager --full status gamebrosting-compose-minecraft-postgres || true; \
        systemctl --no-pager --full status gamebrosting-compose-role-channel-blacklist || true; \
        sudo ss -tulpen"

logs service="cloudflared-tunnel":
    journalctl -u {{service}} -f --no-pager

remote-logs service="cloudflared-tunnel":
    ssh {{ssh_opts}} {{ssh_user}}@{{ssh_host}} "sudo journalctl -u {{service}} -f --no-pager"

switch:
    sudo nixos-rebuild switch --flake .#gamebrosting --accept-flake-config

boot:
    sudo nixos-rebuild boot --flake .#gamebrosting --accept-flake-config

server-status:
    systemctl --no-pager --full status cloudflared-tunnel || true
    systemctl --no-pager --full status pelican-wings phpfpm-pelican || true
    systemctl --no-pager --full status gamebrosting-compose-metrics || true
    systemctl --no-pager --full status gamebrosting-compose-minecraft-postgres || true
    systemctl --no-pager --full status gamebrosting-compose-role-channel-blacklist || true
    sudo ss -tulpen
