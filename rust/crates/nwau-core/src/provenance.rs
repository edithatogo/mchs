//! Provenance metadata types for tracking calculation context.
//!
//! Provenance records the source and configuration context for a batch of
//! calculations, enabling audit trails and reproducibility.

use jiff::Timestamp;
use serde::{Deserialize, Serialize, Serializer};
use uuid::Uuid;

/// Top-level provenance metadata attached to a calculation batch.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Provenance {
    /// Unique batch identifier.
    pub batch_id: Uuid,
    /// UTC timestamp when the batch was created, serialized in RFC3339 format.
    #[serde(serialize_with = "serialize_created_at")]
    pub created_at: Timestamp,
    /// Kernel label used for this batch.
    pub kernel_label: String,
    /// Pricing year.
    pub pricing_year: u16,
    /// Source description (e.g. "synthetic fixture data").
    pub source: String,
    /// Optional version tag.
    pub version: Option<String>,
    /// Optional user or process identifier.
    pub run_by: Option<String>,
    /// Optional free-form notes.
    pub notes: Option<String>,
}

fn serialize_created_at<S>(timestamp: &Timestamp, serializer: S) -> Result<S::Ok, S::Error>
where
    S: Serializer,
{
    // Preserve Chrono's 0/3/6/9 fractional digits in existing provenance JSON.
    let nanoseconds = timestamp.subsec_nanosecond();
    let precision = if nanoseconds == 0 {
        0
    } else if nanoseconds % 1_000_000 == 0 {
        3
    } else if nanoseconds % 1_000 == 0 {
        6
    } else {
        9
    };
    serializer.collect_str(&format_args!("{timestamp:.precision$}"))
}

impl Provenance {
    /// Create a new provenance record with the current timestamp.
    pub fn new(
        kernel_label: impl Into<String>,
        pricing_year: u16,
        source: impl Into<String>,
    ) -> Self {
        Self {
            batch_id: Uuid::new_v4(),
            created_at: Timestamp::now(),
            kernel_label: kernel_label.into(),
            pricing_year,
            source: source.into(),
            version: None,
            run_by: None,
            notes: None,
        }
    }

    /// Attach a version string.
    pub fn with_version(mut self, version: impl Into<String>) -> Self {
        self.version = Some(version.into());
        self
    }

    /// Attach a run-by identifier.
    pub fn with_run_by(mut self, run_by: impl Into<String>) -> Self {
        self.run_by = Some(run_by.into());
        self
    }
}

/// Provenance recorded for a single episode result.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EpisodeProvenance {
    /// Reference to the batch provenance batch_id.
    pub batch_id: Uuid,
    /// Episode identifier (if available).
    pub episode_id: Option<String>,
    /// DRG code.
    pub drg: String,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn provenance_creation() {
        let prov = Provenance::new("acute-2025", 2025, "synthetic fixture");
        assert_eq!(prov.kernel_label, "acute-2025");
        assert_eq!(prov.pricing_year, 2025);
        assert!(prov.batch_id != Uuid::nil());
    }

    #[test]
    fn provenance_with_optional_fields() {
        let prov = Provenance::new("acute-2025", 2025, "test")
            .with_version("0.1.0")
            .with_run_by("ci");
        assert_eq!(prov.version.unwrap(), "0.1.0");
        assert_eq!(prov.run_by.unwrap(), "ci");
    }

    #[test]
    fn provenance_json_preserves_legacy_utc_timestamps() {
        for timestamp in [
            "2026-12-12T04:30:57Z",
            "2026-12-12T04:30:57.120Z",
            "2026-12-12T04:30:57.123400Z",
            "2026-12-12T04:30:57.123456700Z",
            "1969-12-31T23:59:59.120Z",
        ] {
            let value = serde_json::json!({
                "batch_id": "00000000-0000-4000-8000-000000000001",
                "created_at": timestamp,
                "kernel_label": "acute-2025",
                "pricing_year": 2025,
                "source": "synthetic fixture",
                "version": "0.1.0",
                "run_by": "ci",
                "notes": "legacy provenance round trip",
            });
            let provenance: Provenance = serde_json::from_value(value.clone()).unwrap();
            assert_eq!(serde_json::to_value(provenance).unwrap(), value);
        }
    }

    #[test]
    fn provenance_json_normalizes_offsets_and_rejects_invalid_timestamps() {
        let mut value = serde_json::to_value(Provenance::new("acute-2025", 2025, "test")).unwrap();
        value["created_at"] = serde_json::json!("2026-12-12T14:30:57.123456789+10:00");
        let provenance: Provenance = serde_json::from_value(value.clone()).unwrap();
        assert_eq!(
            serde_json::to_value(provenance).unwrap()["created_at"],
            "2026-12-12T04:30:57.123456789Z"
        );
        for timestamp in [
            "not-a-timestamp",
            "2026-12-12T04:30:57",
            "2026-13-12T04:30:57Z",
        ] {
            value["created_at"] = serde_json::json!(timestamp);
            assert!(serde_json::from_value::<Provenance>(value.clone()).is_err());
        }
    }
}
