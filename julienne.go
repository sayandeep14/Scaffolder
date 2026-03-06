package main

import (
    "fmt"
    "os"
    "os/exec"
    "path/filepath"
)

func main() {
    scriptName := "julienne.sh"

    // Get path to script (assume it's in the same dir as exe)
    exePath, err := os.Executable()
    if err != nil {
        fmt.Println("Failed to get executable path:", err)
        os.Exit(1)
    }

    dir := filepath.Dir(exePath)
    scriptPath := filepath.Join(dir, scriptName)

    // Check if script exists
    if _, err := os.Stat(scriptPath); os.IsNotExist(err) {
        fmt.Printf("%s not found in %s\n", scriptName, dir)
        os.Exit(1)
    }

    // Build command: bash julienne.sh <args...>
    args := append([]string{scriptPath}, os.Args[1:]...)
    cmd := exec.Command("bash", args...)
    cmd.Stdout = os.Stdout
    cmd.Stderr = os.Stderr
    cmd.Stdin = os.Stdin

    // Run the script
    if err := cmd.Run(); err != nil {
        fmt.Println("Error running julienne:", err)
        os.Exit(1)
    }
}
