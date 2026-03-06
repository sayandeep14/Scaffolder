package main

import (
    "fmt"
    "os"
    "os/exec"
    "path/filepath"
)

func main() {
    scriptName := "scalpel.sh"

    // Get the current executable path
    exePath, err := os.Executable()
    if err != nil {
        fmt.Fprintln(os.Stderr, "Could not determine executable path:", err)
        os.Exit(1)
    }

    // Assume script is in same directory
    dir := filepath.Dir(exePath)
    scriptPath := filepath.Join(dir, scriptName)

    // Check if script exists
    if _, err := os.Stat(scriptPath); os.IsNotExist(err) {
        fmt.Fprintf(os.Stderr, "%s not found in: %s\n", scriptName, dir)
        os.Exit(1)
    }

    // Build the command to run the shell script with forwarded arguments
    args := append([]string{scriptPath}, os.Args[1:]...)
    cmd := exec.Command("bash", args...)
    cmd.Stdout = os.Stdout
    cmd.Stderr = os.Stderr
    cmd.Stdin = os.Stdin

    // Run it
    if err := cmd.Run(); err != nil {
        fmt.Fprintln(os.Stderr, "Error running scalpel:", err)
        os.Exit(1)
    }
}
