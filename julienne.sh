#!/bin/bash

set -e

COMMAND=$1
ARG1=$2
ARG2=$3

print_usage() {
  echo "Julienne: Julia Project CLI"
  echo
  echo "Usage:"
  echo "  julienne start <project-name> [--module|--package]   Create a new Julia project"
  echo "  julienne orchestrate                                 Instantiate the environment"
  echo "  julienne add <PackageName>                           Add a Julia package"
  echo "  julienne sprint <file.jl>                            Run a Julia script"
  echo "  julienne ignite                                       Run main.jl"
  echo "  julienne recipe                                       Show this help"
  echo
}

case $COMMAND in
  start)
    if [ -z "$ARG1" ]; then
      echo "Please specify a project name."
      exit 1
    fi

    mkdir -p "$ARG1"
    cd "$ARG1"

    if [ "$ARG2" = "--module" ] || [ "$ARG2" = "--package" ]; then
      echo "Generating Julia module: $ARG1"
      julia -e "using Pkg; Pkg.generate(\"$ARG1\")"
    else
      echo "Creating script project: $ARG1"
      julia --project=. -e 'using Pkg; Pkg.activate("."); Pkg.instantiate()'
      cat <<EOF > main.jl
using Pkg
Pkg.activate(".")
println("Hello from $ARG1!")
EOF
    fi
    ;;

  orchestrate)
    echo "Instantiating environment..."
    julia --project=. -e 'using Pkg; Pkg.instantiate()'
    ;;

  add)
    if [ -z "$ARG1" ]; then
      echo "Please specify a package to add."
      exit 1
    fi
    echo "Adding package: $ARG1"
    julia --project=. -e "using Pkg; Pkg.add(\"$ARG1\")"
    ;;

  sprint)
    if [ -z "$ARG1" ]; then
      echo "Running main.jl..."
      julia --project=. main.jl
    else
      echo "Running $ARG1..."
      julia --project=. "$ARG1"
    fi
    ;;

  ignite)
    echo "Launching main.jl"
    julia --project=. main.jl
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
