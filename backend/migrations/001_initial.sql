-- Brewline schema (INSTRUCTIONS.md §5). Money is integer minor units, times are UTC.

CREATE TABLE settings (
  `key` VARCHAR(60) PRIMARY KEY,
  value TEXT NOT NULL
) ENGINE=InnoDB;

CREATE TABLE branches (
  id INT AUTO_INCREMENT PRIMARY KEY,
  area VARCHAR(80) NOT NULL,
  address VARCHAR(200) NOT NULL DEFAULT '',
  phone VARCHAR(30) NOT NULL DEFAULT '',
  timezone VARCHAR(60) NOT NULL DEFAULT 'Asia/Karachi',
  map_url VARCHAR(300) NOT NULL DEFAULT '',
  hours_json JSON NOT NULL,
  is_open TINYINT(1) NOT NULL DEFAULT 1,
  bar_capacity_per_5min INT NOT NULL DEFAULT 600,
  app_ordering_mode ENUM('on','busy','off') NOT NULL DEFAULT 'on',
  last_order_number INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  role ENUM('customer','staff','manager','owner') NOT NULL DEFAULT 'customer',
  name VARCHAR(80) NOT NULL DEFAULT '',
  phone VARCHAR(20) NULL UNIQUE,
  email VARCHAR(160) NULL UNIQUE,
  password_hash VARCHAR(255) NULL,
  pin_hash VARCHAR(255) NULL,
  birthday DATE NULL,
  branch_id INT NULL,
  favourite_branch_id INT NULL,
  referral_code VARCHAR(12) NULL UNIQUE,
  referred_by INT NULL,
  referral_paid TINYINT(1) NOT NULL DEFAULT 0,
  order_notifications TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL,
  deleted_at DATETIME NULL,
  purged_at DATETIME NULL,
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (favourite_branch_id) REFERENCES branches(id),
  FOREIGN KEY (referred_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE auth_tokens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  token_hash CHAR(64) NOT NULL UNIQUE,
  kind ENUM('api','panel') NOT NULL,
  created_at DATETIME NOT NULL,
  expires_at DATETIME NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE otp_codes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  phone VARCHAR(20) NOT NULL,
  code_hash CHAR(64) NOT NULL,
  created_at DATETIME NOT NULL,
  expires_at DATETIME NOT NULL,
  used_at DATETIME NULL,
  KEY (phone, created_at)
) ENGINE=InnoDB;

-- Failed codes, PINs and passwords, to slow down guessing.
CREATE TABLE auth_failures (
  id INT AUTO_INCREMENT PRIMARY KEY,
  subject VARCHAR(180) NOT NULL,
  created_at DATETIME NOT NULL,
  KEY (subject, created_at)
) ENGINE=InnoDB;

CREATE TABLE menu_categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL,
  sort INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE menu_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  name VARCHAR(80) NOT NULL,
  description VARCHAR(160) NOT NULL DEFAULT '',
  long_description VARCHAR(400) NOT NULL DEFAULT '',
  kind ENUM('hot','iced','tea','bakery','beans') NOT NULL DEFAULT 'hot',
  price INT NOT NULL,
  prep_seconds INT NOT NULL DEFAULT 60,
  target_margin_bp INT NOT NULL DEFAULT 7000,
  is_popular TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  on_app TINYINT(1) NOT NULL DEFAULT 1,
  on_web TINYINT(1) NOT NULL DEFAULT 1,
  on_counter TINYINT(1) NOT NULL DEFAULT 1,
  sort INT NOT NULL DEFAULT 0,
  FOREIGN KEY (category_id) REFERENCES menu_categories(id)
) ENGINE=InnoDB;

CREATE TABLE branch_item_availability (
  branch_id INT NOT NULL,
  item_id INT NOT NULL,
  sold_out TINYINT(1) NOT NULL DEFAULT 0,
  reason ENUM('manual','stock') NOT NULL DEFAULT 'manual',
  PRIMARY KEY (branch_id, item_id),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (item_id) REFERENCES menu_items(id)
) ENGINE=InnoDB;

CREATE TABLE suppliers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  whatsapp VARCHAR(30) NOT NULL DEFAULT ''
) ENGINE=InnoDB;

CREATE TABLE ingredients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  unit ENUM('g','ml','pc') NOT NULL,
  cost_per_1000 INT NOT NULL,
  supplier_id INT NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
) ENGINE=InnoDB;

CREATE TABLE recipe_lines (
  item_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  qty INT NOT NULL,
  PRIMARY KEY (item_id, ingredient_id),
  FOREIGN KEY (item_id) REFERENCES menu_items(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;

CREATE TABLE modifier_groups (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL,
  role ENUM('primary','extras') NOT NULL DEFAULT 'primary',
  max_choices INT NOT NULL DEFAULT 1,
  sort INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE modifiers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  group_id INT NOT NULL,
  name VARCHAR(60) NOT NULL,
  detail VARCHAR(60) NOT NULL DEFAULT '',
  price_delta INT NOT NULL DEFAULT 0,
  is_default TINYINT(1) NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  size_multiplier_bp INT NOT NULL DEFAULT 10000,
  ingredient_id INT NULL,
  qty INT NOT NULL DEFAULT 0,
  replaces_ingredient_id INT NULL,
  sort INT NOT NULL DEFAULT 0,
  FOREIGN KEY (group_id) REFERENCES modifier_groups(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
  FOREIGN KEY (replaces_ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;

CREATE TABLE item_modifier_groups (
  item_id INT NOT NULL,
  group_id INT NOT NULL,
  PRIMARY KEY (item_id, group_id),
  FOREIGN KEY (item_id) REFERENCES menu_items(id),
  FOREIGN KEY (group_id) REFERENCES modifier_groups(id)
) ENGINE=InnoDB;

CREATE TABLE stock_levels (
  branch_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  qty INT NOT NULL DEFAULT 0,
  par_level INT NOT NULL DEFAULT 0,
  PRIMARY KEY (branch_id, ingredient_id),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
) ENGINE=InnoDB;

CREATE TABLE rewards (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type ENUM('stamps','birthday','promo') NOT NULL,
  created_at DATETIME NOT NULL,
  expires_at DATETIME NULL,
  used_at DATETIME NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(12) NOT NULL,
  public_token CHAR(32) NOT NULL UNIQUE,
  branch_id INT NOT NULL,
  user_id INT NULL,
  customer_name VARCHAR(80) NOT NULL,
  channel ENUM('app','web','counter','table') NOT NULL,
  table_label VARCHAR(30) NULL,
  status ENUM('new','making','ready','picked_up','cancelled') NOT NULL DEFAULT 'new',
  pickup_at DATETIME NOT NULL,
  late_minutes INT NOT NULL DEFAULT 0,
  shelf_code VARCHAR(6) NULL,
  subtotal INT NOT NULL,
  discount INT NOT NULL DEFAULT 0,
  tax INT NOT NULL,
  tip INT NOT NULL DEFAULT 0,
  total INT NOT NULL,
  reward_id INT NULL,
  idempotency_key VARCHAR(120) NULL UNIQUE,
  cancel_reason VARCHAR(160) NULL,
  is_stock_taken TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL,
  status_changed_at DATETIME NOT NULL,
  picked_up_at DATETIME NULL,
  KEY (branch_id, status),
  KEY (branch_id, created_at),
  KEY (user_id, created_at),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (reward_id) REFERENCES rewards(id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  item_id INT NOT NULL,
  name VARCHAR(80) NOT NULL,
  qty INT NOT NULL,
  unit_price INT NOT NULL,
  unit_cost INT NOT NULL,
  prep_seconds INT NOT NULL,
  is_drink TINYINT(1) NOT NULL,
  modifiers_json JSON NOT NULL,
  KEY (order_id),
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (item_id) REFERENCES menu_items(id)
) ENGINE=InnoDB;

CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL UNIQUE,
  gateway VARCHAR(30) NOT NULL DEFAULT 'counter',
  method ENUM('cash','card','qr','reward') NULL,
  status ENUM('pending','paid','refunded','void') NOT NULL,
  amount INT NOT NULL,
  reference VARCHAR(120) NULL,
  paid_at DATETIME NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB;

CREATE TABLE stock_movements (
  id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  delta INT NOT NULL,
  reason ENUM('sale','delivery','waste','count') NOT NULL,
  ref VARCHAR(120) NULL,
  user_id INT NULL,
  created_at DATETIME NOT NULL,
  KEY (branch_id, reason, created_at),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE stamp_ledger (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  delta INT NOT NULL,
  reason ENUM('order','reward_redeem','referral','birthday','promo') NOT NULL,
  order_id INT NULL,
  created_at DATETIME NOT NULL,
  KEY (user_id),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB;

CREATE TABLE shifts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  user_id INT NOT NULL,
  work_date DATE NOT NULL,
  starts TIME NOT NULL,
  ends TIME NOT NULL,
  is_published TINYINT(1) NOT NULL DEFAULT 0,
  UNIQUE KEY (branch_id, user_id, work_date),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE clock_events (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  branch_id INT NOT NULL,
  type ENUM('in','out') NOT NULL,
  at DATETIME NOT NULL,
  KEY (branch_id, at),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (branch_id) REFERENCES branches(id)
) ENGINE=InnoDB;

CREATE TABLE training_tasks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE training_done (
  task_id INT NOT NULL,
  user_id INT NOT NULL,
  PRIMARY KEY (task_id, user_id),
  FOREIGN KEY (task_id) REFERENCES training_tasks(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE purchase_orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT NOT NULL,
  branch_id INT NOT NULL,
  status ENUM('sent','received','cancelled') NOT NULL DEFAULT 'sent',
  lines_json JSON NOT NULL,
  total INT NOT NULL,
  created_at DATETIME NOT NULL,
  received_at DATETIME NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id),
  FOREIGN KEY (branch_id) REFERENCES branches(id)
) ENGINE=InnoDB;

CREATE TABLE day_closes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  close_date DATE NOT NULL,
  expected_cash INT NOT NULL,
  counted_cash INT NOT NULL,
  note VARCHAR(400) NOT NULL DEFAULT '',
  report_json JSON NOT NULL,
  closed_by INT NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY (branch_id, close_date),
  FOREIGN KEY (branch_id) REFERENCES branches(id),
  FOREIGN KEY (closed_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE campaigns (
  id INT AUTO_INCREMENT PRIMARY KEY,
  segment VARCHAR(30) NOT NULL,
  channel ENUM('push','whatsapp','sms','email') NOT NULL,
  message VARCHAR(300) NOT NULL,
  offer ENUM('none','free_drink','stamps_2') NOT NULL DEFAULT 'none',
  offer_expires DATE NULL,
  send_at DATETIME NOT NULL,
  status ENUM('scheduled','sending','sent','cancelled') NOT NULL DEFAULT 'scheduled',
  sent_count INT NOT NULL DEFAULT 0,
  failed_count INT NOT NULL DEFAULT 0,
  created_by INT NOT NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE campaign_recipients (
  campaign_id INT NOT NULL,
  user_id INT NOT NULL,
  PRIMARY KEY (campaign_id, user_id),
  FOREIGN KEY (campaign_id) REFERENCES campaigns(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type ENUM('order_ready','order_cancelled','reward','campaign') NOT NULL,
  title VARCHAR(120) NOT NULL,
  body VARCHAR(400) NOT NULL,
  order_id INT NULL,
  created_at DATETIME NOT NULL,
  read_at DATETIME NULL,
  KEY (user_id, created_at),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB;

CREATE TABLE support_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  order_id INT NULL,
  message VARCHAR(1000) NOT NULL,
  status ENUM('open','done') NOT NULL DEFAULT 'open',
  created_at DATETIME NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (order_id) REFERENCES orders(id)
) ENGINE=InnoDB;

CREATE TABLE bean_subscriptions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  item_id INT NOT NULL,
  branch_id INT NOT NULL,
  status ENUM('active','cancelled') NOT NULL DEFAULT 'active',
  next_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (item_id) REFERENCES menu_items(id),
  FOREIGN KEY (branch_id) REFERENCES branches(id)
) ENGINE=InnoDB;
