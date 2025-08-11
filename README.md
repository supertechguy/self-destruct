# Self Destruct Script

`self_destruct.bash` is a Bash script designed to automatically delete (and optionally securely shred) a file once a specified date and time has passed.

The script is intended to be run every minute via `cron` so it can check regularly if the file’s destruction time has been reached.  
If the `shred` command is installed, it will overwrite the file multiple times before deletion for added security.

## Features
- Deletes a file after a specific date/time has passed.
- Uses `shred` (if installed) for secure deletion before removing the file.
- Cross-platform time parsing (supports Linux GNU `date` and BSD/macOS `date`).
- Safe for cron execution (quiet unless run interactively or with logging enabled).

## Requirements
- **Bash** (v4+ recommended)
- **cron** (to schedule periodic checks)
- [`shred`](https://www.gnu.org/software/coreutils/manual/html_node/shred-invocation.html) (optional, for secure file deletion)

## Installation

1. **Download the script**:
   ```bash
   curl -o self_destruct.bash https://raw.githubusercontent.com/<your-username>/<your-repo>/main/self_destruct.bash
   ```

2. **Make it executable**:
   ```bash
   chmod +x self_destruct.bash
   ```

3. **Move it to a location in your PATH** (optional):
   ```bash
   sudo mv self_destruct.bash /usr/local/bin/self_destruct.bash
   ```

## Configuration

Edit the script and set the following variables near the top:

```bash
file="/full/path/to/your/file.ext"
self_destruct_time="2025-08-15 23:40:00 -0600"
```

## Usage

Run manually:
```bash
./self_destruct.bash
```

If the current date/time is greater than or equal to `self_destruct_time`, the script will delete (and optionally shred) the file.

## Setting up the Cron Job

1. Open your crontab for editing:
   ```bash
   crontab -e
   ```

2. Add the following line to run the script every minute:
   ```cron
   * * * * * /usr/local/bin/self_destruct.bash >/dev/null 2>&1
   ```

3. Save and exit.

## Example

```bash
file="/home/user/secret.txt"
self_destruct_time="2025-08-15 23:40:00 -0600"
```

## Secure Deletion Notes
- If `shred` is installed, the script will:
  - Overwrite the file contents 3 times.
  - Overwrite the file with zeros.
  - Remove the file from disk.
- On SSDs or flash storage, secure deletion is less reliable due to wear-leveling.

## License
MIT License
