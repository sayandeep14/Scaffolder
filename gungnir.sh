#!/bin/bash

ACTION=$1
PROJECT=$2
shift 2

detect_entry_point() {
  if [ -f "src/main/main.odin" ]; then
    echo "src/main/main.odin"
  elif [ -f "src/${PROJECT}/main.odin" ]; then
    echo "src/${PROJECT}/main.odin"
  elif [ -f "main.odin" ]; then
    echo "main.odin"
  else
    echo ""
  fi
}

case "$ACTION" in
  forge)
    if [ -z "$PROJECT" ]; then
      echo "Please provide a project name."
      exit 1
    fi

    echo "Forging new Odin project: $PROJECT"
    mkdir -p "$PROJECT"/{src/main,src/modules,test,build/output,build/logs,include,scripts,third_party}
    touch "$PROJECT"/src/main/main.odin
    touch "$PROJECT"/README.md
    cat <<EOF > "$PROJECT"/gungnir.toml
[project]
name = "$PROJECT"
version = "0.1.0"
entry = "src/main/main.odin"
build_flags = "-debug"

[platform]
target = "native"
EOF

    echo 'package main

import "core:fmt"

main :: proc() {
    fmt.println("Hello from Odin!")
}' > "$PROJECT"/src/main/main.odin

    echo "Project '$PROJECT' scaffolded successfully."
    ;;

  smite)
    echo "Building Odin project..."
    ENTRY=$(detect_entry_point)

    if [ -z "$ENTRY" ]; then
      echo "No valid entry point found (e.g., main.odin)."
      exit 1
    fi

    mkdir -p build/output build/logs
    echo "Compiling $ENTRY ..."
    shift 1
    odin build "$(dirname "$ENTRY")" -out:build/output/main.exe "$@" 2>&1 | tee build/logs/build.log
    ;;

  summon)
    echo "Running Odin project..."
    ENTRY=$(detect_entry_point)

    if [ -z "$ENTRY" ]; then
      echo "No valid entry point found to run."
      exit 1
    fi

    shift 1
    odin run "$(dirname "$ENTRY")" "$@"
    ;;

  purge)
    echo "Cleaning build artifacts..."
    rm -rf build/output build/logs
    ;;

  *)
    echo "Usage: gungnir <forge|smite|summon|purge> <project-name> [args]"
    ;;
esac
