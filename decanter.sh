#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Decanter — Elixir Project Scaffolder"
  echo
  echo "Usage:"
  echo "  decanter pour <project-name>   Create a new Elixir project (via mix)"
  echo "  decanter ferment                Compile/build the project"
  echo "  decanter taste [args...]       Run the app with optional args"
  echo "  decanter recipe                 Show this help message"
  echo
}

case "$COMMAND" in
  pour)
    if [ -z "$PROJECT" ]; then
      echo "Please specify a project name."
      exit 1
    fi

    echo "Pouring new Elixir project: $PROJECT"
    mix new "$PROJECT" --module "$(echo "$PROJECT" | sed 's/[^a-zA-Z0-9]//g' | sed -E 's/(^|_)([a-z])/\U\2/g')"
    echo "Project $PROJECT created!"
    ;;

  ferment)
    echo "Compiling project..."
    mix compile
    ;;

  taste)
    shift 1
    echo "Running the project..."
    elixir -S mix run "$@"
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
