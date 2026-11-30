#!/bin/sh
# buildix - CLI

BUILD_LANG="Java"

show_help() {
  cat <<'EOF'
Usage: buildix <command> [options]

Commands:
  build                 Build the project (Gradle)
  build = Kotlin        Build as Kotlin
  build = Java          Build as Java
  nano [file]           Simple editor (nano "" opens an unnamed buffer)
  weg --help            WebGradle help
  --help                Show this help

Examples:
  buildix build > log.txt
EOF
}

show_weg_help() {
  cat <<'EOF'
Usage: buildix weg <command>

WebGradle help (Java website with its own language).
EOF
}

run_build() {
  echo "Building ($BUILD_LANG)..."
  if [ -x ./gradlew ]; then
    ./gradlew build -Plang="$BUILD_LANG"
  else
    gradle build -Plang="$BUILD_LANG"
  fi
}

run_editor() {
  filename="$1"
  tmp=$(mktemp) || return 1

  # Load existing file content, if any
  [ -n "$filename" ] && [ -f "$filename" ] && cat "$filename" > "$tmp"

  echo "--- nano: ${filename:-[Unnamed]} --- (.save saves, .exit quits)"
  [ -s "$tmp" ] && cat -n "$tmp"

  while printf '> ' && IFS= read -r line; do
    case "$line" in
      .exit)
        rm -f "$tmp"
        return 0
        ;;
      .save)
        # Ask for a name only when saving an unnamed buffer
        if [ -z "$filename" ]; then
          printf 'File name: '
          read -r filename
          if [ -z "$filename" ]; then
            echo "nano: empty name, not saved"
            continue
          fi
        fi
        cp "$tmp" "$filename" && echo "Saved to $filename"
        ;;
      *)
        printf '%s\n' "$line" >> "$tmp"
        ;;
    esac
  done

  rm -f "$tmp"
}

case "$1" in
  ""|--help|-h)
    show_help
    ;;
  build)
    # Syntax: buildix build = Kotlin | Java
    if [ "$2" = "=" ]; then
      case "$3" in
        Kotlin|kotlin) BUILD_LANG="Kotlin" ;;
        Java|java)     BUILD_LANG="Java" ;;
        *)
          echo "buildix: use 'build = Kotlin' or 'build = Java'" >&2
          exit 1
          ;;
      esac
    fi
    run_build
    ;;
  nano)
    run_editor "$2"
    ;;
  weg)
    case "$2" in
      --help|-h) show_weg_help ;;
      *)
        echo "buildix weg: unknown command (use --help)" >&2
        exit 1
        ;;
    esac
    ;;
  *)
    echo "buildix: unknown command '$1'" >&2
    show_help >&2
    exit 1
    ;;
esac
