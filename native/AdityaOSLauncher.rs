// Optional Rust launcher; invokes the exact same PowerShell setup engine.
use std::{env, path::PathBuf, process::Command};

fn main() -> std::process::ExitCode {
    let exe = match env::current_exe() { Ok(p) => p, Err(_) => return 2.into() };
    let script: PathBuf = exe.with_file_name("AdityaOS.Setup.ps1");
    let status = Command::new("powershell.exe")
        .args(["-NoProfile", "-ExecutionPolicy", "Bypass", "-File"])
        .arg(script).status();
    match status {
        Ok(s) => std::process::ExitCode::from(s.code().unwrap_or(1) as u8),
        Err(_) => 3.into(),
    }
}
