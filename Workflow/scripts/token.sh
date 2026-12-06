#!/bin/zsh --no-rcs

# Keep the API token in the login Keychain instead of Alfred's preferences.
# A token entered in the configuration is moved to the Keychain and the field is set to "keychain".
# If the Keychain cannot be written, the token stays in the configuration and is used from there.

readonly keychain_marker="keychain"

if [[ "${token}" == "${keychain_marker}" ]]; then
    token="$(security find-generic-password -s "${alfred_workflow_bundleid}" -a token -w 2>/dev/null)"
elif [[ "${token}" =~ '^[[:alnum:]]+$' ]]; then
    # security -i reads the command from stdin, so the token never appears in the process list
    printf 'add-generic-password -U -s "%s" -a token -w "%s"\n' "${alfred_workflow_bundleid}" "${token}" | security -i >/dev/null 2>&1
    # Only clear the configuration once the Keychain is known to hold the same token
    if [[ "$(security find-generic-password -s "${alfred_workflow_bundleid}" -a token -w 2>/dev/null)" == "${token}" ]]; then
        osascript -e 'on run argv' \
            -e 'tell application id "com.runningwithcrayons.Alfred" to set configuration "token" to value (item 1 of argv) in workflow (item 2 of argv)' \
            -e 'end run' "${keychain_marker}" "${alfred_workflow_bundleid}" >/dev/null 2>&1
    fi
fi
