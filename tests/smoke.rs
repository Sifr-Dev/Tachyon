use std::process::Command;

#[test]
fn version_flag_prints() {
    let out = Command::new(env!("CARGO_BIN_EXE_Tachyon")).arg("--version").output().unwrap();