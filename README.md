# small_tweaks

> Personal tweaks — a collection of personal fixes and scripts for my machines: Apple MacBook Pro M1, Windows 11 on Intel Haswell / Skylake and AMD Ryzen 9 7900X, and Ubuntu Linux.

## Description

This repository contains small fixes, scripts, and configurations for tuning and optimizing specific hardware and operating systems. Folders are organized by machine name / platform.

## Machines / Platforms

| Folder | Machine / Platform |
|--------|--------------------|
| `mac` | Apple MacBook Pro M1 |
| `windows11` | Windows 11 on Intel Haswell generation (e.g., Core i7-4790K), Intel Skylake generation (e.g., Intel CC150), and AMD Ryzen 9 7900X |
| `linux/ubuntu` | Ubuntu Linux |

> Note: the Windows 11 fixes target the **entire Intel Haswell and Skylake generations**, not only the specific CPUs mentioned above.

## Structure

| Directory | Description |
|-----------|-------------|
| `linux/ubuntu` | Scripts and settings for Ubuntu Linux (e.g., `swap_disable.sh` — disables swap) |
| `mac` | Fixes for Apple MacBook Pro M1 (e.g., `disable_slowdown_keyboard.sh` — disables keyboard slowdown) |
| `windows11` | Fixes and settings for Windows 11 on Intel Haswell / Skylake and AMD Ryzen 9 7900X (e.g., device settings / DenyDeviceIDs) |

## Usage

Each script can be run directly. Please review the file contents before running.

### Linux / Ubuntu

    cd linux/ubuntu
    sudo bash swap_disable.sh

### macOS (MacBook Pro M1)

    cd mac
    bash disable_slowdown_keyboard.sh

### Windows 11 (Intel Haswell / Skylake, AMD Ryzen 9 7900X)

Scripts/configurations are located in the `windows11` directory. Run as administrator if required.

## Requirements

- macOS: Apple MacBook Pro M1
- Windows 11: Intel Haswell or Skylake generation, or AMD Ryzen 9 7900X; PowerShell / command prompt with administrator privileges (if needed)
- Linux: Ubuntu (version depends on the script)

## License

See the [LICENSE](LICENSE) file.
