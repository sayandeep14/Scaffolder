#!/bin/bash

set -e

COMMAND=$1
PROJECT=$2

print_usage() {
  echo "Scalpel - CLI Tool for Scala + Gradle Projects"
  echo
  echo "Usage:"
  echo "  scalpel slice <project-name>   Create a new Scala project"
  echo "  scalpel boil                   Build the current project"
  echo "  scalpel sizzle                 Run the project"
  echo "  scalpel recipe                 Show this help message"
  echo
}

case "$COMMAND" in
  slice)
    if [ -z "$PROJECT" ]; then
      echo "Please specify a project name"
      exit 1
    fi

    echo "Creating Scala + Gradle project: $PROJECT"
    mkdir -p "$PROJECT"/src/main/scala
    cd "$PROJECT"

    cat <<EOF > build.gradle
plugins {
    id 'application'
    id 'scala'
}

repositories {
    mavenCentral()
}

dependencies {
    implementation 'org.scala-lang:scala-library:2.13.13'
    testImplementation 'junit:junit:4.13.2'
}

application {
    mainClass = 'Main'
}
EOF

    echo "rootProject.name = '$PROJECT'" > settings.gradle

    cat <<EOF > src/main/scala/Main.scala
object Main {
  def main(args: Array[String]): Unit = {
    println("Hello from $PROJECT!")
  }
}
EOF

    gradle wrapper
    echo "Project $PROJECT created!"
    ;;

  boil)
    echo "Building project..."
    ./gradlew build
    ;;

  sizzle)
    echo "Running project..."
    ./gradlew run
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
