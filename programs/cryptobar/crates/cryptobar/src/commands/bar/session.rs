use std::collections::BTreeSet;
use std::io::Write;
use std::mem::{self, Discriminant};

use crate::commands::{CommandError, Ongoing, warn};
use crate::output::Output;
use crate::report::Report;
use crate::source::SourceError;
use crate::state::{LoadedState, Occurrence, StateError};

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
struct SourceOccurrence {
    kind: Discriminant<SourceError>,
    chain: String,
}

/// What a bar has already reported since it started.
#[derive(Debug, Default)]
pub(super) struct Session {
    state_reads: Ongoing<Occurrence>,
    state_writes: Ongoing<Occurrence>,
    source: Ongoing<SourceOccurrence>,
    fired: Option<BTreeSet<String>>,
}

impl Session {
    pub(super) fn source_recovered(&mut self) {
        self.source.settle(&[]);
    }

    pub(super) fn state_rewritten(&mut self) {
        self.state_writes.settle(&[]);
    }

    pub(super) fn fired(&mut self, stored: &BTreeSet<String>) -> &mut BTreeSet<String> {
        self.fired.get_or_insert_with(|| stored.clone())
    }

    pub(super) fn report_source<Out: Write, Err: Write>(
        &mut self,
        failure: &SourceError,
        output: &mut Output<Out, Err>,
    ) -> Result<(), CommandError> {
        if self.source_failed(failure) {
            warn(output, failure)?;
        }
        Ok(())
    }

    /// Reports the notices of the state that are new. Returns whether there was
    /// any.
    pub(super) fn report_state<Out: Write, Err: Write>(
        &mut self,
        loaded: &LoadedState,
        output: &mut Output<Out, Err>,
    ) -> Result<bool, CommandError> {
        let reads: Vec<Occurrence> = loaded
            .notices
            .iter()
            .filter(|notice| !notice.is_write())
            .filter_map(StateError::occurrence)
            .collect();
        self.state_reads.settle(&reads);
        if repaired_cleanly(loaded) {
            self.state_rewritten();
        }
        let mut fresh = false;
        for notice in &loaded.notices {
            if self.state_failed(notice) {
                fresh = true;
                warn(output, notice)?;
            }
        }
        Ok(fresh)
    }

    fn state_failed(&mut self, notice: &StateError) -> bool {
        let failures = if notice.is_write() {
            &mut self.state_writes
        } else {
            &mut self.state_reads
        };
        notice
            .occurrence()
            .is_none_or(|occurrence| failures.begin(occurrence))
    }

    fn source_failed(&mut self, failure: &SourceError) -> bool {
        self.source.begin(SourceOccurrence {
            kind: mem::discriminant(failure),
            chain: Report(failure).to_string(),
        })
    }
}

fn repaired_cleanly(loaded: &LoadedState) -> bool {
    let repaired = loaded
        .notices
        .iter()
        .any(|notice| matches!(notice, StateError::Corrupt { .. }));
    repaired && !loaded.notices.iter().any(StateError::is_write)
}

#[cfg(test)]
mod tests {
    use std::io::{self, ErrorKind};
    use std::path::PathBuf;

    use super::*;
    use crate::model::CoinId;

    fn transport(cause: &str) -> SourceError {
        SourceError::Transport(ureq::Error::Io(io::Error::other(cause.to_owned())))
    }

    #[test]
    fn a_source_failure_is_new_until_a_success_settles_it() {
        let mut session = Session::default();
        assert!(session.source_failed(&SourceError::Backoff));
        assert!(!session.source_failed(&SourceError::Backoff));
        assert!(
            session.source_failed(&SourceError::EmptySeries(CoinId::parse("bitcoin").unwrap()))
        );
        session.source_recovered();
        assert!(session.source_failed(&SourceError::Backoff));
    }

    #[test]
    fn a_source_failure_of_the_same_kind_but_another_message_is_new() {
        let mut session = Session::default();
        assert!(session.source_failed(&SourceError::Status(500)));
        assert!(session.source_failed(&SourceError::Status(502)));
        assert!(!session.source_failed(&SourceError::Status(502)));
    }

    #[test]
    fn transport_failures_with_different_causes_are_distinct_occurrences() {
        let mut session = Session::default();
        assert!(session.source_failed(&transport("dns lookup failed")));
        assert!(session.source_failed(&transport("connection refused")));
        assert!(!session.source_failed(&transport("connection refused")));
    }

    #[test]
    fn a_transport_failure_with_the_same_cause_twice_is_one_occurrence() {
        let mut session = Session::default();
        assert!(session.source_failed(&transport("dns lookup failed")));
        assert!(!session.source_failed(&transport("dns lookup failed")));
    }

    #[test]
    fn a_rate_limit_is_one_occurrence_whatever_its_retry_hint() {
        let mut session = Session::default();
        assert!(session.source_failed(&SourceError::RateLimited {
            retry_after: Some(30),
        }));
        assert!(!session.source_failed(&SourceError::RateLimited {
            retry_after: Some(12),
        }));
    }

    #[test]
    fn a_state_rewrite_settles_a_failed_write() {
        let mut session = Session::default();
        let occurrence = Occurrence {
            path: PathBuf::from("state.json.tmp"),
            kind: ErrorKind::IsADirectory,
        };
        assert!(session.state_writes.begin(occurrence.clone()));
        session.state_rewritten();
        assert!(session.state_writes.begin(occurrence));
    }
}
