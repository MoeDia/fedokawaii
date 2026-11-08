use std::fs;
use std::path::{Path, PathBuf};

fn tmp(name: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("dupefind-{name}-{}", std::process::id()));
    let _ = fs::remove_dir_all(&d);
    fs::create_dir_all(&d).unwrap();
    d
}

fn names(g: &[PathBuf], base: &Path) -> Vec<String> {
    g.iter().map(|p| p.strip_prefix(base).unwrap().display().to_string()).collect()
}

#[test]
fn finds_copies_across_folders() {
    let d = tmp("copies");
    fs::create_dir(d.join("sub")).unwrap();
    fs::write(d.join("a.png"), b"same").unwrap();
    fs::write(d.join("sub/b.png"), b"same").unwrap();
    fs::write(d.join("c.png"), b"other").unwrap();
    let g = dupefind::find(&d).unwrap();
    assert_eq!(g.len(), 1);
    assert_eq!(names(&g[0], &d), ["a.png", "sub/b.png"]);
}

#[test]
fn same_size_different_content_is_not_a_copy() {
    let d = tmp("size");
    fs::write(d.join("a"), b"abcd").unwrap();
    fs::write(d.join("b"), b"abce").unwrap();
    assert!(dupefind::find(&d).unwrap().is_empty());
}

#[test]
fn differs_only_after_the_first_block() {
    let d = tmp("tail");
    let mut a = vec![7u8; 10_000];
    let b = a.clone();
    a[9_999] = 8;
    fs::write(d.join("a"), &a).unwrap();
    fs::write(d.join("b"), &b).unwrap();
    fs::write(d.join("c"), &b).unwrap();
    let g = dupefind::find(&d).unwrap();
    assert_eq!(g.len(), 1);
    assert_eq!(names(&g[0], &d), ["b", "c"]);
}

#[test]
fn large_files_and_empty_files() {
    let d = tmp("large");
    let big = vec![1u8; 3 << 20];
    fs::write(d.join("x"), &big).unwrap();
    fs::write(d.join("y"), &big).unwrap();
    fs::write(d.join("e1"), b"").unwrap();
    fs::write(d.join("e2"), b"").unwrap();
    assert_eq!(dupefind::find(&d).unwrap().len(), 2);
}

#[test]
fn missing_folder_is_an_error() {
    assert!(dupefind::find(Path::new("/nonexistent-dupefind")).is_err());
}
