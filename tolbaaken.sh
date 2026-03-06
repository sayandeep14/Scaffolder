#!/bin/bash

# Helper: check if build.gradle.kts exists
function ensure_gradle_project() {
    if [[ ! -f "settings.gradle.kts" ]]; then
        echo "Not a Kotlin Gradle project directory."
        exit 1
    fi
}

# Main command handler
case "$1" in
    create)
        # Use second argument as project name, default to 'solution'
        name="${2:-solution}"

        # Create directory structure
        mkdir -p "$name"
        cd "$name" || {
            echo "Failed to enter project directory."
            exit 1
        }

        # Parameters for Gradle init
        TARGET_JAVA_VERSION="21"
        PROJECT_NAME="$name"
        USE_API="no"

        # Run interactive Gradle init
        gradle init --type kotlin-application <<EOF 2>/dev/null
$TARGET_JAVA_VERSION
$PROJECT_NAME
1
1
4
$USE_API
EOF

        echo "Gradle Kotlin project '$PROJECT_NAME' initialized at: $name"
        ;;
    
    build)
        ensure_gradle_project
        ./gradlew build
        ;;
    
    run)
        ensure_gradle_project
        ./gradlew run --args="${@:2}"
        ;;

    *)
        echo "Usage:"
        echo "  tolbaaken create [project-name]   - Create a new Kotlin project"
        echo "  tolbaaken build                   - Build the current Kotlin project"
        echo "  tolbaaken run                     - Run the current Kotlin project"
        exit 1
        ;;
esac
