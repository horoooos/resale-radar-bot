CREATE TABLE IF NOT EXISTS watches (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  chat_id INTEGER NOT NULL,
  query TEXT NOT NULL,
  category TEXT,
  max_buy_price INTEGER,
  expected_sale_price INTEGER,
  min_profit INTEGER NOT NULL,
  min_roi REAL NOT NULL,
  sale_fee_percent REAL NOT NULL,
  fixed_costs INTEGER NOT NULL,
  enabled INTEGER NOT NULL DEFAULT 1
);

CREATE INDEX IF NOT EXISTS idx_watches_chat ON watches(chat_id, enabled);

CREATE TABLE IF NOT EXISTS watch_options (watch_id INTEGER PRIMARY KEY, options_json TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS assessments (watch_id INTEGER NOT NULL, external_id TEXT NOT NULL, payload TEXT NOT NULL, assessed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY(watch_id, external_id));
CREATE TABLE IF NOT EXISTS market_samples (external_id TEXT PRIMARY KEY, model_key TEXT NOT NULL, payload TEXT NOT NULL, checked_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX IF NOT EXISTS idx_market_model ON market_samples(model_key, checked_at);
CREATE TABLE IF NOT EXISTS market_attempts (model_key TEXT PRIMARY KEY, checked_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS price_history (external_id TEXT NOT NULL, price INTEGER NOT NULL, checked_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX IF NOT EXISTS idx_history_item ON price_history(external_id, checked_at);
CREATE TABLE IF NOT EXISTS listing_states (chat_id INTEGER NOT NULL, external_id TEXT NOT NULL, favorite INTEGER NOT NULL DEFAULT 0, dismissed INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(chat_id, external_id));
CREATE TABLE IF NOT EXISTS trade_book (id INTEGER PRIMARY KEY AUTOINCREMENT, chat_id INTEGER NOT NULL, title TEXT NOT NULL, external_id TEXT, purchase_price INTEGER NOT NULL, sale_price INTEGER, costs_json TEXT NOT NULL, net_profit INTEGER, purchased_at TEXT NOT NULL, sold_at TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);
CREATE INDEX IF NOT EXISTS idx_trade_owner ON trade_book(chat_id,sold_at);
CREATE TABLE IF NOT EXISTS browser_sessions (engine TEXT PRIMARY KEY, payload TEXT NOT NULL, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE IF NOT EXISTS watch_sources (
  watch_id INTEGER PRIMARY KEY,
  source_url TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS scan_status (
  watch_id INTEGER PRIMARY KEY,
  scanned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  item_count INTEGER NOT NULL DEFAULT 0,
  error TEXT
);

CREATE TABLE IF NOT EXISTS scan_success (
  watch_id INTEGER PRIMARY KEY, checked_at TEXT NOT NULL, item_count INTEGER NOT NULL, source TEXT NOT NULL
);
INSERT OR IGNORE INTO scan_success(watch_id,checked_at,item_count,source)
  SELECT watch_id,scanned_at,item_count,'github' FROM scan_status WHERE error IS NULL AND item_count>0;
CREATE TABLE IF NOT EXISTS backup_scan (
  watch_id INTEGER PRIMARY KEY, attempted_at INTEGER NOT NULL, retry_at INTEGER NOT NULL,
  failures INTEGER NOT NULL, status TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS scheduler_health (
  id INTEGER PRIMARY KEY, tick_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS alert_queue (
  watch_id INTEGER NOT NULL, external_id TEXT NOT NULL, price INTEGER NOT NULL,
  created_ms INTEGER NOT NULL, retry_ms INTEGER NOT NULL, attempts INTEGER NOT NULL,
  PRIMARY KEY(watch_id,external_id)
);
CREATE INDEX IF NOT EXISTS idx_alert_retry ON alert_queue(retry_ms);
CREATE TABLE IF NOT EXISTS assistant_usage(day TEXT PRIMARY KEY, calls INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS mobile_keys(watch_id INTEGER PRIMARY KEY, digest TEXT UNIQUE NOT NULL, last_seen TEXT, last_event TEXT, last_sent INTEGER DEFAULT 0);
CREATE TRIGGER IF NOT EXISTS remove_mobile_key AFTER DELETE ON watches BEGIN DELETE FROM mobile_keys WHERE watch_id=OLD.id; END;
CREATE TABLE IF NOT EXISTS assistant_cache(chat_id INTEGER,external_id TEXT,fingerprint TEXT,answer TEXT,PRIMARY KEY(chat_id,external_id));

CREATE TABLE IF NOT EXISTS watch_listings (
  watch_id INTEGER NOT NULL,
  external_id TEXT NOT NULL,
  found_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (watch_id, external_id)
);

CREATE TABLE IF NOT EXISTS listings (
  external_id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  price INTEGER NOT NULL,
  url TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'Другое',
  location TEXT NOT NULL DEFAULT '',
  published_at TEXT NOT NULL,
  raw_json TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_listings_category ON listings(category);

CREATE TABLE IF NOT EXISTS notifications (
  watch_id INTEGER NOT NULL,
  external_id TEXT NOT NULL,
  sent_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (watch_id, external_id)
);

CREATE TABLE IF NOT EXISTS deal_results (
  watch_id INTEGER NOT NULL,
  external_id TEXT NOT NULL,
  expected INTEGER NOT NULL,
  costs INTEGER NOT NULL,
  profit INTEGER NOT NULL,
  roi REAL NOT NULL,
  confidence TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (watch_id, external_id)
);

CREATE TABLE IF NOT EXISTS deal_results_v2 (
  watch_id INTEGER NOT NULL,
  external_id TEXT NOT NULL,
  expected INTEGER NOT NULL,
  costs INTEGER NOT NULL,
  profit INTEGER NOT NULL,
  roi REAL NOT NULL,
  confidence TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (watch_id, external_id)
);

