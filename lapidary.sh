#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Lapidary — Ruby CLI Project Builder"
  echo
  echo "Usage:"
  echo "  lapidary cut <project-name>        Create a new Ruby CLI project"
  echo "  lapidary polish                    Build the gem"
  echo "  lapidary glint [args...]           Run the CLI tool"
  echo "  lapidary facet <gem> [...]         Add gem(s) to Gemfile"
  echo "  lapidary chip <gem> [...]          Remove gem(s) from Gemfile"
  echo "  lapidary dust                      Clean build artifacts"
  echo "  lapidary recipe                    Show this help"
  echo
}

case "$COMMAND" in
  cut)
    if [ -z "$PROJECT" ]; then
      echo "Please provide a project name."
      exit 1
    fi

    echo "Cutting new Ruby CLI project: $PROJECT"
    bundle gem "$PROJECT" --exe --test=minitest --no-coc --no-mit --no-ext

    cd "$PROJECT"
    echo 'puts "Hello from '$PROJECT' CLI!"' > bin/$PROJECT
    chmod +x bin/$PROJECT
    echo "Project '$PROJECT' created!"
    ;;

  polish)
    echo "Building the gem..."
    rake build
    ;;

  glint)
    shift 1
    CURRENT=$(basename "$PWD")
    if [ -x "./bin/$CURRENT" ]; then
      echo "Running bin/$CURRENT..."
      ./bin/$CURRENT "$@"
    else
      echo "Cannot find executable in bin/. Are you in a project folder?"
    fi
    ;;

  facet)
    shift 1
    if [ $# -eq 0 ]; then
      echo "Please specify gem(s) to add."
      exit 1
    fi
    for gem in "$@"; do
      echo "Adding gem: $gem"
      bundle add "$gem"
    done
    ;;

  chip)
    shift 1
    if [ $# -eq 0 ]; then
      echo "Please specify gem(s) to remove."
      exit 1
    fi
    for gem in "$@"; do
      echo "Removing gem: $gem"
      sed -i.bak "/gem \"$gem\"/d" Gemfile
      rm Gemfile.bak
    done
    bundle install
    ;;

  dust)
    echo "Cleaning build artifacts..."
    rm -rf *.gem pkg/ .yardoc coverage/ .rubocop-https* .bundle .gemfile.lock .rbc
    find . -name '*.rbc' -delete
    echo "Cleaned."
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
