#!/bin/bash

ACTION=$1
PROJECT=$2
shift 2

wsl bash -i <<EOF
set +x
  case "$ACTION" in
    brew)
      if [ -z "$PROJECT" ]; then
        echo "Please provide a project name."
        exit 1
      fi

      echo "Creating new Mojo project: $PROJECT"

      echo "Initializing Pixi environment with Modular and Conda-Forge channels..."
      pixi init "$PROJECT" \
        -c https://conda.modular.com/max-nightly/ -c conda-forge

      echo "Adding Mojo to environment..."
      mkdir -p "$PROJECT/src"
      cd "$PROJECT"
      pixi add mojo

      echo 'fn main():
      print("Hello from Mojo!")' > src/main.mojo

      echo "Project '$PROJECT' created successfully."
      ;;

    ferment)
      echo "Compiling Mojo project (Note: Mojo is interpreted for now)..."
      pixi run mojo build src/main.mojo
      ;;

    sip)
      echo "Running Mojo project..."
      pixi run mojo src/main.mojo "$@"
      ;;

    rinse)
      echo "Cleaning build artifacts..."
      rm -rf .pixi/ __pycache__ *.mojo.o *.mojo.bc
      ;;

    *)
      echo "Usage: mojito <brew|ferment|sip|rinse> <project-name> [args]"
      ;;
  esac
EOF