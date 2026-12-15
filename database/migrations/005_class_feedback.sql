CREATE TABLE IF NOT EXISTS class_feedback_records (
  id TEXT PRIMARY KEY,
  class_session_id TEXT NOT NULL UNIQUE REFERENCES class_sessions(id) ON DELETE RESTRICT,
  status TEXT NOT NULL CHECK (status IN ('draft', 'approved')),
  current_version INTEGER NOT NULL DEFAULT 1 CHECK (current_version > 0),
  approved_at TEXT,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
);

CREATE TABLE IF NOT EXISTS class_feedback_versions (
  id TEXT PRIMARY KEY,
  class_feedback_record_id TEXT NOT NULL REFERENCES class_feedback_records(id) ON DELETE RESTRICT,
  version INTEGER NOT NULL CHECK (version > 0),
  content TEXT NOT NULL,
  source_snapshot TEXT NOT NULL DEFAULT '{}',
  origin TEXT NOT NULL CHECK (origin IN ('ai', 'teacher')),
  model_name TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  UNIQUE(class_feedback_record_id, version)
);
