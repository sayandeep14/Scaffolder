#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Zinc — Zig Project Scaffolder"
  echo
  echo "Usage:"
  echo "  zinc fuse <project-name>     Create a new Zig project"
  echo "  zinc melt                    Build the project (zig build)"
  echo "  zinc spark [args...]         Run the built binary with optional args"
  echo "  zinc recipe                  Show this help message"
  echo
}

case "$COMMAND" in
  fuse)
    if [ -z "$PROJECT" ]; then
      echo "Please provide a project name."
      exit 1
    fi

    echo "Creating Zig project: $PROJECT"
    mkdir -p "$PROJECT"
    cd "$PROJECT"

    zig init

    ## src/main.zig
    cat <<EOF > src/main.zig
const lib = @import("<PROJECT>_lib");
const std = @import("std");

pub fn main() void {
    const stdout = std.io.getStdOut().writer();
    _ = stdout.print("{s}\\n", .{lib.helloWorld()}) catch {};
}
EOF

    ## src/root.zig
    cat <<EOF > src/root.zig
const std = @import("std");
const testing = std.testing;

pub fn helloWorld() []const u8 {
    return "Hello World!";
}
EOF

    # Replace <PROJECT> and <replace-with-project-name> placeholders
    sed -i "s/<PROJECT>/${PROJECT}/g" src/main.zig
    sed -i "s/<replace-with-project-name>/${PROJECT}/g" build.zig
    sed -i "s/<replace-with-project-name>/${PROJECT}/g" build.zig.zon

    echo "Project $PROJECT created!"
    ;;

  melt)
    echo "Building project with zig..."
    zig build
    ;;

  spark)
    shift 1
    echo "Running project..."
    zig build run -- "$@"
    ;;

  recipe | help | --help | -h)
    print_usage
    ;;

  *)
    echo "Unknown command: $COMMAND"
    print_usage
    exit 1
    ;;
esac
