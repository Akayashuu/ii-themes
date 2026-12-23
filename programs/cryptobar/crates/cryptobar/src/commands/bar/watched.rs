use std::fs;
use std::io::{self, ErrorKind, Write};
use std::path::{Path, PathBuf};
use std::time::SystemTime;

use crate::commands::{CommandError, Ongoing, warn};
use crate::output::Output;
use crate::state::Occurrence;

/// A file whose rewrites wake the bar up.
pub(super) struct Watched {
    path: PathBuf,
    stamp: Option<SystemTime>,
    failures: Ongoing<Occurrence>,
}

impl Watched {
    pub(super) fn start<Out: Write, Err: Write>(
        path: PathBuf,
        output: &mut Output<Out, Err>,
    ) -> Result<Self, CommandError> {
        let mut watched = Self {
            path,
            stamp: None,
            failures: Ongoing::default(),
        };
        watched.stamp = watched.sample(output)?;
        Ok(watched)
    }

    pub(super) fn changed<Out: Write, Err: Write>(
        &mut self,
        output: &mut Output<Out, Err>,
    ) -> Result<bool, CommandError> {
        let stamp = self.sample(output)?;
        let changed = stamp != self.stamp;
        self.stamp = stamp;
        Ok(changed)
    }

    pub(super) fn is_present(&self) -> bool {
        self.stamp.is_some()
    }

    fn sample<Out: Write, Err: Write>(
        &mut self,
        output: &mut Output<Out, Err>,
    ) -> Result<Option<SystemTime>, CommandError> {
        match stamp(&self.path) {
            Ok(stamp) => {
                self.failures.settle(&[]);
                Ok(stamp)
            }
            Err(source) => {
                let occurrence = Occurrence {
                    path: self.path.clone(),
                    kind: source.kind(),
                };
                if self.failures.begin(occurrence) {
                    warn(
                        output,
                        &CommandError::Watch {
                            path: self.path.clone(),
                            source,
                        },
                    )?;
                }
                Ok(None)
            }
        }
    }
}

fn stamp(path: &Path) -> io::Result<Option<SystemTime>> {
    match fs::metadata(path).and_then(|meta| meta.modified()) {
        Ok(modified) => Ok(Some(modified)),
        Err(absent) if absent.kind() == ErrorKind::NotFound => Ok(None),
        Err(failure) => Err(failure),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_missing_file_has_no_stamp() {
        let dir = tempfile::tempdir().unwrap();
        assert_eq!(stamp(&dir.path().join("absent")).unwrap(), None);
    }

    #[test]
    fn an_unreadable_path_is_an_error_not_an_absence() {
        let dir = tempfile::tempdir().unwrap();
        let file = dir.path().join("plain");
        fs::write(&file, b"not a directory").unwrap();
        assert!(matches!(
            stamp(&file.join("child")),
            Err(failure) if failure.kind() != ErrorKind::NotFound
        ));
    }
}
