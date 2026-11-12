-- Extended research reference; not the active MVP runtime schema. See ../PLAN.md.
-- Proposed SQLite MVP schema. Validated for DDL execution, not a production migration.
PRAGMA foreign_keys = ON;

CREATE TABLE investigation (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  family TEXT NOT NULL CHECK (family IN ('droplet','solid','gas_jet','other')),
  doi TEXT,
  landing_url TEXT NOT NULL,
  source_version TEXT,
  verification TEXT NOT NULL CHECK (verification IN ('verified','partially_verified','unverified'))
);

CREATE TABLE source_document (
  id TEXT PRIMARY KEY,
  investigation_id TEXT REFERENCES investigation(id),
  title TEXT NOT NULL,
  source_url TEXT NOT NULL,
  doi TEXT,
  local_path TEXT,
  sha256 TEXT CHECK (sha256 IS NULL OR length(sha256) = 64),
  retrieved_on TEXT NOT NULL,
  source_version TEXT,
  license TEXT,
  access_status TEXT NOT NULL
);

CREATE TABLE source_location (
  id TEXT PRIMARY KEY,
  document_id TEXT NOT NULL REFERENCES source_document(id),
  pdf_page INTEGER CHECK (pdf_page IS NULL OR pdf_page > 0),
  printed_page TEXT,
  section_label TEXT,
  table_label TEXT,
  row_key TEXT,
  column_label TEXT,
  csv_record_index INTEGER CHECK (csv_record_index IS NULL OR csv_record_index > 0),
  bounding_box_json TEXT,
  supporting_text TEXT
);

CREATE TABLE material (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phase TEXT NOT NULL CHECK (phase IN ('liquid','solid','gas','mixture')),
  composition_json TEXT,
  properties_json TEXT,
  source_location_id TEXT REFERENCES source_location(id)
);

CREATE TABLE experiment (
  id TEXT PRIMARY KEY,
  investigation_id TEXT NOT NULL REFERENCES investigation(id),
  material_id TEXT REFERENCES material(id),
  source_test_number TEXT NOT NULL,
  cir_identifier TEXT,
  test_date TEXT,
  test_time_utc TEXT,
  gravity_regime TEXT,
  geometry TEXT,
  flow_configuration TEXT,
  protocol_group TEXT,
  outcome_raw TEXT,
  review_status TEXT NOT NULL CHECK (review_status IN ('candidate','transcription_checked','science_reviewed','quarantined')),
  source_location_id TEXT NOT NULL REFERENCES source_location(id),
  UNIQUE (investigation_id, source_location_id, source_test_number)
);

-- CIR identifiers are indexed but deliberately not unique: 193F001 occurs twice.
CREATE INDEX experiment_cir_index ON experiment(cir_identifier);

CREATE TABLE unit (
  code TEXT PRIMARY KEY,
  dimension TEXT NOT NULL,
  si_code TEXT NOT NULL,
  multiplier_to_si REAL NOT NULL CHECK (multiplier_to_si > 0),
  offset_to_si REAL NOT NULL DEFAULT 0
);

CREATE TABLE quantity_definition (
  code TEXT PRIMARY KEY,
  definition TEXT NOT NULL,
  dimension TEXT NOT NULL,
  measurement_method TEXT
);

-- One row represents one stated condition, including missing or time-varying conditions.
CREATE TABLE condition (
  id TEXT PRIMARY KEY,
  experiment_id TEXT NOT NULL REFERENCES experiment(id),
  quantity_code TEXT NOT NULL REFERENCES quantity_definition(code),
  value_numeric REAL,
  value_text TEXT,
  unit_code TEXT REFERENCES unit(code),
  role TEXT NOT NULL CHECK (role IN ('initial','final','nominal','time_resolved','constant','unknown')),
  species TEXT,
  time_s REAL,
  missing_reason TEXT,
  source_location_id TEXT NOT NULL REFERENCES source_location(id),
  raw_value TEXT NOT NULL,
  CHECK (value_numeric IS NOT NULL OR value_text IS NOT NULL OR missing_reason IS NOT NULL)
);

CREATE TABLE measurement (
  id TEXT PRIMARY KEY,
  experiment_id TEXT NOT NULL REFERENCES experiment(id),
  quantity_code TEXT NOT NULL REFERENCES quantity_definition(code),
  value_numeric REAL,
  unit_code TEXT NOT NULL REFERENCES unit(code),
  raw_value TEXT NOT NULL,
  missing_reason TEXT,
  qualifier TEXT NOT NULL CHECK (qualifier IN ('exact_reported','approximate','below_limit','above_limit','not_reported','not_applicable')),
  time_start_s REAL,
  time_end_s REAL,
  sensor_channel TEXT,
  method TEXT NOT NULL,
  source_location_id TEXT NOT NULL REFERENCES source_location(id),
  verification TEXT NOT NULL CHECK (verification IN ('verified','partially_verified','unverified')),
  CHECK (value_numeric IS NOT NULL OR missing_reason IS NOT NULL),
  CHECK (time_start_s IS NULL OR time_end_s IS NULL OR time_end_s >= time_start_s)
);

CREATE TABLE uncertainty (
  id TEXT PRIMARY KEY,
  measurement_id TEXT REFERENCES measurement(id),
  condition_id TEXT REFERENCES condition(id),
  magnitude REAL CHECK (magnitude IS NULL OR magnitude >= 0),
  unit_code TEXT REFERENCES unit(code),
  kind TEXT NOT NULL CHECK (kind IN ('standard','expanded','interval','resolution','author_estimate','unknown')),
  coverage_factor REAL,
  confidence_level REAL CHECK (confidence_level IS NULL OR confidence_level BETWEEN 0 AND 1),
  definition TEXT NOT NULL,
  source_location_id TEXT REFERENCES source_location(id),
  CHECK ((measurement_id IS NOT NULL) <> (condition_id IS NOT NULL))
);

CREATE TABLE quality_issue (
  id TEXT PRIMARY KEY,
  experiment_id TEXT REFERENCES experiment(id),
  measurement_id TEXT REFERENCES measurement(id),
  document_id TEXT REFERENCES source_document(id),
  code TEXT NOT NULL,
  severity TEXT NOT NULL CHECK (severity IN ('info','warning','blocking')),
  description TEXT NOT NULL,
  resolution TEXT,
  source_location_id TEXT REFERENCES source_location(id)
);

CREATE TABLE experiment_relationship (
  left_id TEXT NOT NULL REFERENCES experiment(id),
  right_id TEXT NOT NULL REFERENCES experiment(id),
  relation TEXT NOT NULL,
  rationale TEXT NOT NULL,
  source_location_id TEXT REFERENCES source_location(id),
  PRIMARY KEY (left_id, right_id, relation),
  CHECK (left_id <> right_id)
);

CREATE TABLE processing_run (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  input_hashes_json TEXT NOT NULL,
  code_version TEXT NOT NULL,
  configuration_json TEXT NOT NULL,
  output_hashes_json TEXT NOT NULL,
  reviewer TEXT,
  validation_status TEXT NOT NULL
);

CREATE TABLE comparison_run (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  question TEXT NOT NULL,
  exposure_quantity TEXT,
  outcome_quantity TEXT NOT NULL REFERENCES quantity_definition(code),
  experiment_ids_json TEXT NOT NULL,
  rules_version TEXT NOT NULL,
  tolerances_json TEXT NOT NULL,
  result_json TEXT NOT NULL,
  processing_run_id TEXT REFERENCES processing_run(id)
);

-- Cross-table dimension checks and mixture-sum validation belong in the importer.
INSERT INTO unit VALUES
 ('mm','L','m',0.001,0),
 ('mm2/s','L2/T','m2/s',0.000001,0),
 ('s','T','s',1,0),
 ('Pa','M/L/T2','Pa',1,0),
 -- Rounded NIST SP 811 conventional mmHg factor; retain source precision in outputs.
 ('mmHg','M/L/T2','Pa',133.3224,0),
 ('mole_fraction','1','1',1,0),
 ('vol_percent','1','1',0.01,0),
 ('cm/s','L/T','m/s',0.01,0),
 ('K','temperature','K',1,0);
