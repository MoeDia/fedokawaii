//! Find files with identical contents. Standard library only.

use std::collections::HashMap;
use std::fs::{self, File};
use std::hash::Hasher;
use std::io::{self, Read};
use std::path::{Path, PathBuf};

const HEAD: usize = 4096;

fn walk(dir: &Path, out: &mut HashMap<u64, Vec<PathBuf>>) -> io::Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let kind = entry.file_type()?;
        if kind.is_dir() {
            walk(&entry.path(), out)?;
        } else if kind.is_file() {
            out.entry(entry.metadata()?.len()).or_default().push(entry.path());
        }
    }
    Ok(())
}

/// Hash the first `limit` bytes of a file (all of it when `limit` is None).
fn digest(path: &Path, limit: Option<usize>) -> io::Result<u64> {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    let mut f = File::open(path)?;
    let mut buf = vec![0u8; limit.unwrap_or(1 << 20)];
    loop {
        let n = f.read(&mut buf)?;
        if n == 0 || limit.is_some() {
            h.write(&buf[..n]);
            break;
        }
        h.write(&buf[..n]);
    }
    Ok(h.finish())
}

fn same_bytes(a: &Path, b: &Path) -> io::Result<bool> {
    let (mut fa, mut fb) = (File::open(a)?, File::open(b)?);
    let (mut ba, mut bb) = (vec![0u8; 1 << 16], vec![0u8; 1 << 16]);
    loop {
        let n = fa.read(&mut ba)?;
        let mut got = 0;
        while got < n {
            let m = fb.read(&mut bb[got..n])?;
            if m == 0 {
                return Ok(false);
            }
            got += m;
        }
        if n == 0 {
            return Ok(fb.read(&mut bb[..1])? == 0);
        }
        if ba[..n] != bb[..n] {
            return Ok(false);
        }
    }
}

/// Groups of two or more identical files, each group and the list sorted.
/// Equal size, then equal first 4 KiB, then equal full hash, then a byte-for-byte check.
pub fn find(folder: &Path) -> io::Result<Vec<Vec<PathBuf>>> {
    let mut by_size = HashMap::new();
    walk(folder, &mut by_size)?;
    let mut groups = Vec::new();
    for same_size in by_size.into_values().filter(|v| v.len() > 1) {
        let mut by_head: HashMap<u64, Vec<PathBuf>> = HashMap::new();
        for p in same_size {
            by_head.entry(digest(&p, Some(HEAD))?).or_default().push(p);
        }
        for same_head in by_head.into_values().filter(|v| v.len() > 1) {
            let mut by_full: HashMap<u64, Vec<PathBuf>> = HashMap::new();
            for p in same_head {
                by_full.entry(digest(&p, None)?).or_default().push(p);
            }
            for cand in by_full.into_values().filter(|v| v.len() > 1) {
                // A hash collision must never report different files as copies.
                let mut sets: Vec<Vec<PathBuf>> = Vec::new();
                for p in cand {
                    let mut placed = false;
                    for s in sets.iter_mut() {
                        if same_bytes(&s[0], &p)? {
                            s.push(p.clone());
                            placed = true;
                            break;
                        }
                    }
                    if !placed {
                        sets.push(vec![p]);
                    }
                }
                groups.extend(sets.into_iter().filter(|s| s.len() > 1));
            }
        }
    }
    for g in groups.iter_mut() {
        g.sort();
    }
    groups.sort();
    Ok(groups)
}
