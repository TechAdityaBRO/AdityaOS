# Safe gaming setup

AdityaOS provides a small guided entry point to Windows' own gaming controls. It deliberately does not apply undocumented registry tweaks, disable services, change driver settings, or turn off Windows security features.

## Guided settings

From **AdityaOS Setup → Open gaming setup**:

- **Game Mode** opens Windows Gaming settings. Keep Game Mode enabled.
- **Graphics** opens Windows Graphics settings. On a system with both integrated and discrete GPUs, you can select **High performance** for an individual game. Enable **Optimizations for windowed games** when the game and hardware support it.
- **Power mode** opens Windows power settings. **Best performance** can increase power use and heat; use it when plugged in and when the system's cooling is working normally. Balanced is a sensible default.

These buttons only open Windows Settings. They do not change settings automatically, and they do not promise a particular FPS gain. Actual performance depends on the game, CPU, GPU, memory, drivers, cooling, and display.

## Protections kept intact

The gaming profile must keep Game Mode available and must not disable VBS, Memory Integrity (HVCI), Exploit Protection, graphics-driver services, Defender, Firewall, SmartScreen, UAC, Windows Update, Secure Boot compatibility, or TPM requirements.

AdityaOS does not remove Xbox components, background services, drivers, scheduled tasks, or Windows components as a gaming tweak. Any future automated optimization must be measured, hardware-aware, reversible, and separately tested before being enabled by default.

## References

- [Microsoft: Windows 11 PC gaming](https://www.microsoft.com/en-in/windows/windows-11-pc-gaming)
- [Microsoft: Optimizations for windowed games](https://support.microsoft.com/en-us/windows/hardware/display-graphics/optimizations-for-windowed-games-in-windows-11)
- [Microsoft: Change the power mode](https://support.microsoft.com/en-us/windows/experience/change-the-power-mode-for-your-windows-pc)
