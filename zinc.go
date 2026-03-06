package main

import (
    "fmt"
    "os"
    "os/exec"
    "path/filepath"
)

func main() {
    scriptName := "zinc.sh"

    // Locate the current executable
    exePath, err := os.Executable()
    if err != nil {
        fmt.Fprintln(os.Stderr, "Failed to get executable path:", err)
        os.Exit(1)
    }

    dir := filepath.Dir(exePath)
    scriptPath := filepath.Join(dir, scriptName)

    // Check if zinc.sh exists
    if _, err := os.Stat(scriptPath); os.IsNotExist(err) {
        fmt.Fprintf(os.Stderr, "%s not found in %s\n", scriptName, dir)
        os.Exit(1)
    }

    // Prepare the command
    args := append([]string{scriptPath}, os.Args[1:]...)
    cmd := exec.Command("bash", args...)
    cmd.Stdout = os.Stdout
    cmd.Stderr = os.Stderr
    cmd.Stdin = os.Stdin

    // Run the script
    if err := cmd.Run(); err != nil {
        fmt.Fprintln(os.Stderr, "Error running zinc:", err)
        os.Exit(1)
    }
}
