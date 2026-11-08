use std::path::PathBuf;
use std::process::ExitCode;

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let [folder] = args.as_slice() else {
        eprintln!("usage: dupefind FOLDER");
        return ExitCode::from(2);
    };
    let folder = PathBuf::from(folder);
    if !folder.is_dir() {
        eprintln!("dupefind: {} is not a folder", folder.display());
        return ExitCode::from(2);
    }
    match dupefind::find(&folder) {
        Err(e) => {
            eprintln!("dupefind: {e}");
            ExitCode::from(2)
        }
        Ok(groups) => {
            for g in &groups {
                for p in g {
                    println!("{}", p.strip_prefix(&folder).unwrap_or(p).display());
                }
                println!();
            }
            ExitCode::from(u8::from(!groups.is_empty()))
        }
    }
}
