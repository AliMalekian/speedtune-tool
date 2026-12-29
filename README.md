<div align="center">
  <img src="assets/logo.png" alt="SpeedTune Logo" width="128" height="128" />
  <h1>SpeedTune</h1>
  <p><strong>Low-Resource Performance Tuner, Hibernate/Sleep Manager &amp; Startup Optimizer (Windows &amp; Linux)</strong></p>

  <p>
    <img src="https://img.shields.io/badge/Platform-Windows%2010%2F11%20%7C%20Linux-8B5CF6?style=flat-square" alt="Windows and Linux" />
    <img src="https://img.shields.io/badge/Shell-Batch%20%2B%20PowerShell%20%7C%20Bash-5391FE?style=flat-square" alt="Batch + PowerShell | Bash" />
    <img src="https://img.shields.io/badge/Zero%20Dependencies-Single%20File-22C55E?style=flat-square" alt="Zero Dependencies" />
    <img src="https://github.com/AliMalekian/speedtune-tool/actions/workflows/validate.yml/badge.svg" alt="CI Status" />

    <img src="https://img.shields.io/badge/License-MIT-F59E0B?style=flat-square" alt="MIT License" />
  </p>
</div>

---

## Why SpeedTune?

Older or low-resource PCs feel sluggish because of heavy UI animations, cluttered startup apps, and sub-optimal power settings.

**SpeedTune** is a **single-file, zero-dependency** tuning utility for **Windows** and **Linux** that gives you:

- **Hibernate & Sleep Control** — enable/disable Hibernate (`powercfg /hibernate on/off`), reveal Hibernate/Sleep in the Start Menu, and switch power plans effortlessly.
- **Smart "Best Performance" Visual Preset** — disables animations/shadows while keeping **ONLY** *Show thumbnails instead of icons* and *Smooth edges of screen fonts* enabled (with 1-click restore to default).
- **Startup Apps Backup & Disable** — lists startup entries, backs them up to JSON (or `~/.config/speedtune/autostart-backup/`), disables all or selected entries, and restores them anytime.
- **Quick Speed Boost & Live Resource Status** — clears temp files and displays CPU/RAM usage plus the top 10 memory-hungry processes.

---

## Getting Started

```bash
git clone https://github.com/AliMalekian/speedtune-tool.git
cd speedtune-tool
```

### Windows
Double-click **`SpeedTune.bat`** (auto-requests Administrator privileges).

### Linux
```bash
chmod +x speedtune.sh
./speedtune.sh
```

---

## License

Released under the [MIT License](LICENSE).

---

## More Zero-Dependency Tools

| Tool | Description |
| :--- | :--- |
| **[NetFix](https://github.com/AliMalekian/netfix-tool)** | Network repair, proxy/DNS reset, captive portal helper & live speed monitor |
| **[PortGuard](https://github.com/AliMalekian/portguard-tool)** | Port inspector, conflict detector, dev-port dashboard & process manager |
| **[DiskRescue](https://github.com/AliMalekian/diskrescue-tool)** | Storage analyzer, large-file finder & safe temp/dev cache cleaner |
| **[PCInspect](https://github.com/AliMalekian/pcinspect-tool)** | Used PC hardware health checker, battery report & CPU/RAM/Disk benchmark |
| **[SpeedTune](https://github.com/AliMalekian/speedtune-tool)** | Low-resource performance tuner, Hibernate/Sleep & startup app manager |
