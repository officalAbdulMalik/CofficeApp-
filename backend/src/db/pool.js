import mysql from 'mysql2/promise';

/** Connection settings from DATABASE_URL, e.g. mysql://user:pass@host:3306/brewline */
export function databaseUrl() {
  return process.env.DATABASE_URL ?? 'mysql://brewline:brewline@127.0.0.1:3306/brewline';
}

/**
 * Thin wrapper over mysql2 so services read `db.all`, `db.one`, `db.run`.
 * `db.tx(fn)` hands `fn` the same interface bound to one transaction.
 */
export function createDb(url = databaseUrl()) {
  // MySQL 8 sends the password over an RSA key unless the link is TLS. That's safe
  // on this machine or a private container network; remote databases need DATABASE_SSL=true.
  const isLocal = ['127.0.0.1', 'localhost', '[::1]'].includes(new URL(url).hostname);
  const pool = mysql.createPool({
    ...(process.env.DATABASE_SSL === 'true' ? { ssl: {} } : { allowPublicKeyRetrieval: isLocal || process.env.DATABASE_PRIVATE_NETWORK === 'true' }),
    uri: url,
    timezone: 'Z',
    dateStrings: ['DATE'],
    connectionLimit: 10,
    charset: 'utf8mb4',
    multipleStatements: false,
  });
  const db = wrap(pool);
  db.tx = async (fn) => {
    // A deadlock victim is rolled back by MySQL and safe to run again.
    for (let attempt = 1; ; attempt++) {
      const connection = await pool.getConnection();
      try {
        await connection.beginTransaction();
        const tx = wrap(connection);
        tx.tx = (inner) => inner(tx);
        const result = await fn(tx);
        await connection.commit();
        return result;
      } catch (error) {
        await connection.rollback();
        if (error.code === 'ER_LOCK_DEADLOCK' && attempt < 4) continue;
        throw error;
      } finally {
        connection.release();
      }
    }
  };
  db.close = () => pool.end();
  return db;
}

function wrap(client) {
  return {
    all: async (sql, params = []) => (await client.query(sql, params))[0],
    one: async (sql, params = []) => (await client.query(sql, params))[0][0] ?? null,
    run: async (sql, params = []) => (await client.query(sql, params))[0],
  };
}
