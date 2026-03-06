#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Chisel — C# Project Scaffolder"
  echo
  echo "Usage:"
  echo "  chisel carve <project-name>    Create a new C# console project"
  echo "  chisel polish                  Build the project"
  echo "  chisel sharpen [args...]       Run the project with optional args"
  echo "  chisel recipe                  Show this help message"
  echo
}

case "$COMMAND" in
  carve)
    if [ -z "$PROJECT" ]; then
      echo "Please specify a project name."
      exit 1
    fi

    echo "Carving new C# project: $PROJECT"
    dotnet new console -n "$PROJECT"
    echo "Project $PROJECT created!"
    ;;

  polish)
    echo "Building project..."
    dotnet build
    ;;

  sharpen)
    shift 1
    echo "Running project..."
    dotnet run -- "$@"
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
