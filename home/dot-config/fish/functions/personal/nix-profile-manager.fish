function nix-profile-manager --description 'Upgrade or remove nix profile packages via fzf'

    for dep in nix fzf jq
        if not command -q $dep
            echo "error: $dep is required but was not found in PATH" >&2
            return 1
        end
    end

    # name padded to a common width, then TAB, then original flake URL
    set -l entries (nix profile list --json | jq -r '
        .elements
        | (keys | map(length) | max) as $w
        | to_entries[]
        | "\(.key)\((" " * ($w - (.key | length))) + "  ")\t\(.value.originalUrl // "unknown")"')
    if test (count $entries) -eq 0
        echo "No packages found in the profile." >&2
        return 1
    end

    set -l picked (printf '%s\n' $entries | fzf \
            --multi \
            --height=80% \
            --layout=reverse \
            --border \
            --delimiter=\t \
            --prompt='nix profile ❯ ' \
            --header='TAB: toggle   ENTER: confirm   ESC: cancel' \
            --bind='tab:toggle+down')
    if test $status -ne 0; or test (count $picked) -eq 0
        echo "Nothing selected." >&2
        return 1
    end

    # Field 1 is the name; trim the padding we added for display
    set -l names (string split -f1 \t -- $picked | string trim)

    set -l action (printf '%s\n' upgrade remove | fzf \
            --height=8 \
            --layout=reverse \
            --prompt='action ❯ ')
    if test $status -ne 0; or test -z "$action"
        echo "Cancelled." >&2
        return 1
    end

    # Confirm only for the destructive action
    if test "$action" = remove
        echo
        echo "nix profile remove $names"
        read -l -n 1 -P "Remove these packages? [y/N] " answer
        string match -qir '^y' -- "$answer"; or return 1
    end

    nix profile $action $names
end
