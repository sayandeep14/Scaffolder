package main

import (
    "fmt"
    "os"
    "os/exec"
    "path/filepath"
)

func main() {
    scriptName := "pyfang.sh"

    exePath, err := os.Executable()
    if err != nil {
        fmt.Fprintln(os.Stderr, "Could not get executable path:", err)
        os.Exit(1)
    }

    dir := filepath.Dir(exePath)
    scriptPath := filepath.Join(dir, scriptName)

    // Check if the script exists
    if _, err := os.Stat(scriptPath); os.IsNotExist(err) {
        fmt.Fprintf(os.Stderr, "%s not found in directory: %s\n", scriptName, dir)
        os.Exit(1)
    }

    // Pass all CLI args to pyfang.sh
    args := append([]string{scriptPath}, os.Args[1:]...)
    cmd := exec.Command("bash", args...)
    cmd.Stdout = os.Stdout
    cmd.Stderr = os.Stderr
    cmd.Stdin = os.Stdin

    if err := cmd.Run(); err != nil {
        fmt.Fprintln(os.Stderr, "Error executing pyfang:", err)
        os.Exit(1)
    }
}