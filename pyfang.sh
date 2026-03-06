#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Pyfang — Python Project Scaffolder (Hatch-based)"
  echo
  echo "Usage:"
  echo "  pyfang create <project-name>    Create a new Python project using Hatch"
  echo "  pyfang coil                     Set up environment and install dependencies"
  echo "  pyfang hiss [args...]           Run main.py or any command"
  echo "  pyfang venom <package> [...]    Add dependencies using Hatch"
  echo "  pyfang shedskin <package> [...] Remove dependencies using Hatch"
  echo "  pyfang scale                    Build wheel/sdist"
  echo "  pyfang shed                     Clean build artifacts"
  echo "  pyfang recipe                   Show this help message"
  echo
}

case "$COMMAND" in
  create)
    if [ -z "$PROJECT" ]; then
      echo "Please provide a project name."
      exit 1
    fi

    echo "Creating Python project: $PROJECT"
    hatch new "$PROJECT"
    echo "Project '$PROJECT' created using Hatch."

    cd "$PROJECT/src/$PROJECT"
    echo 'print("Hello World")' > main.py
    ;;

  coil)
    echo "Installing dependencies..."
    hatch env create
    hatch install
    ;;

  hiss)
    shift 1
    PROJECT=$(basename "$PWD")
    if [ -f "main.py" ]; then
      echo "Running main.py..."
      hatch run python main.py "$@"
    elif [ -f "src/main.py" ]; then
      echo "Running src/main.py..."
      hatch run python src/main.py "$@"
    elif [ -f "src/${PROJECT}/main.py" ]; then
      echo "Running src/${PROJECT}/main.py..."
      hatch run python src/${PROJECT}/main.py "$@"
    else
      echo "No main.py found. Running default hatch env..."
      hatch run "$@"
    fi
    ;;

  venom)
    shift 1
    if [ $# -eq 0 ]; then
      echo "Please provide one or more packages to add."
      exit 1
    fi
    echo "Adding packages: $*"
    hatch dep add "$@"
    ;;

  shedskin)
    shift 1
    if [ $# -eq 0 ]; then
      echo "Please provide one or more packages to remove."
      exit 1
    fi
    echo "Removing packages: $*"
    hatch dep remove "$@"
    ;;

  scale)
    echo "Building wheel and sdist..."
    hatch build
    ;;

  shed)
    echo "Cleaning build and cache files..."
    rm -rf dist build __pycache__ .pytest_cache .mypy_cache .hatch
    find . -name '*.pyc' -delete
    find . -name '*.pyo' -delete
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
