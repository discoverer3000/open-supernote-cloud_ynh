#!/bin/bash
# Shared helpers for the open-supernote-cloud YunoHost package.
# Sourced by every script before /usr/share/yunohost/helpers; the
# functions below are only called after the helpers are loaded.

# The app must be installed at the root of a dedicated (sub)domain:
# upstream generates absolute URLs and Socket.IO paths.
osc_check_root_path() {
    if [ "${path:-/}" != "/" ]; then
        ynh_die "This app must be installed at the root of a dedicated (sub)domain (path '/'), sub-paths are not supported. / Cette application doit être installée à la racine d'un (sous-)domaine dédié (chemin '/'), les sous-chemins ne sont pas pris en charge."
    fi
}

# Directories the app expects, with restrictive permissions.
osc_ensure_dirs() {
    mkdir -p "$data_dir/config" \
             "$data_dir/storage/system" \
             "$data_dir/storage/supernote-user-data" \
             "$data_dir/storage/supernote-cache" \
             "$data_dir/storage/temp" \
             "/var/log/$app"
    chown -R "$app:$app" "$data_dir"
    chmod 750 "$data_dir"
    chown "$app:$app" "/var/log/$app"
    touch "/var/log/$app/$app.log"
    chown "$app:$app" "/var/log/$app/$app.log"
    chmod 640 "/var/log/$app/$app.log"
}

# Download (integrity-checked by YunoHost against the manifest sha256)
# and unpack the upstream sources and the uv binary.
osc_setup_sources() {
    ynh_setup_source --dest_dir="$install_dir/src" --full_replace
    ynh_setup_source --dest_dir="$install_dir/uv" --source_id="uv" --full_replace
    chmod +x "$install_dir/uv/uv"
    chown -R "$app:$app" "$install_dir"
    chmod 750 "$install_dir"
}

# (Re)create the virtualenv from scratch: isolated Python 3.13 managed
# by uv (Bookworm only ships 3.11), dependencies locked by upstream's
# uv.lock. Everything lives inside $install_dir, nothing system-wide.
osc_build_venv() {
    ynh_safe_rm "$install_dir/venv"
    mkdir -p "$install_dir/.uv-cache" "$install_dir/.python"
    chown -R "$app:$app" "$install_dir"

    pushd "$install_dir/src" >/dev/null
    ynh_exec_as_app env \
        HOME="$install_dir" \
        UV_CACHE_DIR="$install_dir/.uv-cache" \
        UV_PYTHON_INSTALL_DIR="$install_dir/.python" \
        UV_PROJECT_ENVIRONMENT="$install_dir/venv" \
        UV_PYTHON_PREFERENCE="only-managed" \
        UV_LINK_MODE="copy" \
        "$install_dir/uv/uv" sync --frozen --no-dev --extra all --python 3.13
    popd >/dev/null

    if [ ! -x "$install_dir/venv/bin/supernote" ]; then
        ynh_die "The 'supernote' executable was not created in the virtualenv, aborting."
    fi
}

# Regenerate the app configuration from conf/config.yaml.
osc_write_config() {
    mkdir -p "$data_dir/config"
    ynh_config_add --template="config.yaml" --destination="$data_dir/config/config.yaml"
    chown "$app:$app" "$data_dir/config/config.yaml"
    chmod 600 "$data_dir/config/config.yaml"
}

# nginx + systemd + logrotate + YunoHost service integration.
osc_system_config() {
    ynh_config_add_nginx
    ynh_config_add_systemd
    ynh_config_add_logrotate
    yunohost service add "$app" \
        --description="Open Private Cloud for Supernote (unofficial)" \
        --log="/var/log/$app/$app.log"
}

# Wait until the service answers its liveness endpoint, fail loudly
# (with a pointer to the logs) if it does not come up.
osc_wait_healthy() {
    local i
    for i in $(seq 1 45); do
        if curl -fsS --max-time 2 "http://127.0.0.1:$port/api/health" >/dev/null 2>&1; then
            return 0
        fi
        sleep 2
    done
    ynh_die "The service did not answer on http://127.0.0.1:$port/api/health after 90 seconds. Check the logs with: journalctl -u $app -n 100 --no-pager  (and /var/log/$app/$app.log)"
}

osc_start_and_check() {
    ynh_systemctl --service="$app" --action="start"
    osc_wait_healthy
}
