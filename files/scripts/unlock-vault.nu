# Check if KeePassXC owns its D-Bus service name.
def is-keepassxc-running []: nothing -> bool {
    let result = (
        busctl --user call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus NameHasOwner s org.keepassxc.KeePassXC.MainWindow
        | complete
    )

    if $result.exit_code != 0 {
        error make {
            msg: "Could not query the user D-Bus session."
            label: {
                text: "D-Bus query failed"
                span: (metadata $result).span
            }
        }
    }

    ($result.stdout | str trim) == "b true"
}

# Start KeePassXC when necessary and wait for its D-Bus service.
def ensure-keepassxc-running []: nothing -> nothing {
    if (is-keepassxc-running) {
        return
    }

    let start = systemctl --user start keepassxc.service | complete

    if $start.exit_code != 0 {
        error make {
            msg: "Could not start the KeePassXC user service."
            label: {
                text: "service start failed"
                span: (metadata $start).span
            }
        }
    }

    for _ in 0..<100 {
        if (is-keepassxc-running) {
            return
        }

        sleep 100ms
    }

    return (error make {
        msg: "KeePassXC did not connect to D-Bus."
        label: {
            text: "service not ready"
            span: (metadata $start).span
        }
    })
}

# Send the vault unlock request to KeePassXC.
def send-unlock-request [password: string]: nothing -> nothing {
    let vault = $env.HOME | path join Documents keepassxc vault.kdbx
    let result = busctl --user call org.keepassxc.KeePassXC.MainWindow /keepassxc org.keepassxc.KeePassXC.MainWindow openDatabase ss $vault $password | complete

    if $result.exit_code != 0 {
        error make {
            msg: "Could not send the KeePassXC unlock request."
            label: {
                text: "request failed"
                span: (metadata $result).span
            }
        }
    }

    print "Unlock request sent. Check KeePassXC for the result."
}

# Request an unlock of the KeePassXC vault in the desktop session.
def main []: nothing -> nothing {
    let uid = id -u | str trim
    let runtime = $env.XDG_RUNTIME_DIR? | default $"/run/user/($uid)"
    let bus = $env.DBUS_SESSION_BUS_ADDRESS? | default $"unix:path=($runtime)/bus"
    let password = (input --suppress-output "Vault password: ")

    with-env {XDG_RUNTIME_DIR: $runtime, DBUS_SESSION_BUS_ADDRESS: $bus} {
        ensure-keepassxc-running
        send-unlock-request $password
    }
}
