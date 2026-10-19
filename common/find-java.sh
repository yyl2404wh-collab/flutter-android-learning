#!/usr/bin/env bash
# ============================================================
#  common/find-java.sh
#  Detect an installed JDK 17+ and print its JAVA_HOME.
#
#  OUTPUT: one line (the JAVA_HOME path) on stdout, nothing else.
#          Exits 1 when no suitable JDK is found.
#
#  Selection rule: the smallest major version >= 17 wins, so a
#  JDK 17 or 21 is preferred over a brand-new JDK 25 that some
#  Gradle / Android Gradle Plugin versions do not support yet.
# ============================================================

set -u

_java_major() {
    # "$1" = candidate JAVA_HOME, echoes the major version (e.g. 17)
    "$1/bin/java" -version 2>&1 | sed -n 's/.*version "\([0-9][0-9]*\).*/\1/p' | head -n 1
}

_candidates=()

_add_candidate() {
    local cand="${1:-}" existing
    [ -n "$cand" ] || return 0
    [ -d "$cand" ] || return 0
    if [ ${#_candidates[@]} -gt 0 ]; then
        for existing in "${_candidates[@]}"; do
            [ "$existing" = "$cand" ] && return 0
        done
    fi
    _candidates+=("$cand")
}

# 1) Explicit overrides and common install roots
_add_candidate "${VIBE_JDK_HOME:-}"
_add_candidate "${JAVA_HOME:-}"
_add_candidate "$HOME/Android/jdk-17"
_add_candidate "$HOME/Android/jdk"
_add_candidate "$HOME/Android/Java"
_add_candidate "$HOME/Android/AndroidStudio/jbr"
_add_candidate "/opt/android-studio/jbr"
_add_candidate "/usr/lib/android-studio/jbr"
_add_candidate "/snap/android-studio/current/jbr"
# macOS: Android Studio and JDK bundles
_add_candidate "/Applications/Android Studio.app/Contents/jbr/Contents/Home"
_add_candidate "$HOME/Applications/Android Studio.app/Contents/jbr/Contents/Home"

# 2) Versioned folders under common roots (jdk-17.0.12, jdk-21, ...)
for root in \
    "$HOME/Android/jdk-17" \
    "$HOME/Android/jdk" \
    "$HOME/Android/Java" \
    "$HOME/.jdks" \
    "$HOME/.sdkman/candidates/java" \
    /usr/lib/jvm \
    /usr/java \
    /opt/java \
    /opt; do
    [ -d "$root" ] || continue
    for cand in "$root"/*; do
        _add_candidate "$cand"
    done
done

# 2b) macOS: JDK bundles use <bundle>/Contents/Home
for root in /Library/Java/JavaVirtualMachines "$HOME/Library/Java/JavaVirtualMachines"; do
    [ -d "$root" ] || continue
    for bundle in "$root"/*; do
        _add_candidate "$bundle/Contents/Home"
    done
done

# 2c) macOS: Homebrew openjdk (Apple Silicon and Intel prefixes)
for root in /opt/homebrew/opt /usr/local/opt; do
    [ -d "$root" ] || continue
    for pkg in "$root"/openjdk*; do
        _add_candidate "$pkg/libexec/openjdk.jdk/Contents/Home"
    done
done
for root in /opt/homebrew/Cellar /usr/local/Cellar; do
    [ -d "$root" ] || continue
    for pkg in "$root"/openjdk*; do
        for ver in "$pkg"/*; do
            _add_candidate "$ver/libexec/openjdk.jdk/Contents/Home"
        done
    done
done

# 3) The java currently on PATH (resolve symlinks without GNU readlink -f)
if command -v java >/dev/null 2>&1; then
    _java_cmd="$(command -v java)"
    _java_bin="$(cd -P "$(dirname "$_java_cmd")" && pwd -P)/$(basename "$_java_cmd")"
    while [ -h "$_java_bin" ]; do
        _link="$(readlink "$_java_bin")"
        case "$_link" in
            /*) _java_bin="$_link" ;;
            *)  _java_bin="$(dirname "$_java_bin")/$_link" ;;
        esac
    done
    _add_candidate "$(dirname "$(dirname "$_java_bin")")"
    _add_candidate "/usr"
fi

# Pick the smallest major version >= 17 that has javac (a full JDK).
_best=""
_best_ver=0
if [ ${#_candidates[@]} -gt 0 ]; then
    for cand in "${_candidates[@]}"; do
        [ -x "$cand/bin/java" ] || continue
        [ -x "$cand/bin/javac" ] || continue
        ver="$(_java_major "$cand")"
        [ -n "$ver" ] || continue
        [ "$ver" -ge 17 ] || continue
        if [ -z "$_best" ] || [ "$ver" -lt "$_best_ver" ]; then
            _best="$cand"
            _best_ver="$ver"
        fi
    done
fi

if [ -n "$_best" ]; then
    echo "$_best"
    exit 0
fi
exit 1
