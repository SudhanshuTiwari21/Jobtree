import db from './connection.js';
import logger from '../utils/logger.js';

/**
 * Wipe ALL rows from every public table. Schema is kept.
 *
 * Usage (from backend/):
 *   CONFIRM=WIPE_ALL_DATA node src/database/wipe_all_data.js
 *
 * Optional:
 *   ALLOW_PRODUCTION=1  - required when NODE_ENV=production
 */

async function countRows(client) {
  const tables = await client.query(`
    SELECT tablename
    FROM pg_tables
    WHERE schemaname = 'public'
    ORDER BY tablename
  `);

  const counts = {};
  let total = 0;
  for (const { tablename } of tables.rows) {
    const r = await client.query(
      `SELECT COUNT(*)::int AS c FROM ${quoteIdent(tablename)}`,
    );
    const c = r.rows[0].c;
    counts[tablename] = c;
    total += c;
  }
  return { counts, total, tables: tables.rows.map((t) => t.tablename) };
}

function quoteIdent(name) {
  return `"${String(name).replace(/"/g, '""')}"`;
}

async function wipeAllData() {
  if (process.env.CONFIRM !== 'WIPE_ALL_DATA') {
    logger.error(
      'Refusing to wipe. Re-run with CONFIRM=WIPE_ALL_DATA',
    );
    process.exit(1);
  }

  if (
    process.env.NODE_ENV === 'production' &&
    process.env.ALLOW_PRODUCTION !== '1'
  ) {
    logger.error(
      'NODE_ENV=production. Re-run with ALLOW_PRODUCTION=1 CONFIRM=WIPE_ALL_DATA',
    );
    process.exit(1);
  }

  logger.warn('⚠️  Wiping ALL database rows (schema kept)...');

  const connected = await db.checkConnection();
  if (!connected) {
    throw new Error('Cannot connect to database');
  }

  const client = await db.getClient();
  try {
    const before = await countRows(client);
    logger.info(`Before wipe: ${before.total} rows across ${before.tables.length} tables`);
    for (const [t, c] of Object.entries(before.counts)) {
      if (c > 0) logger.info(`  ${t}: ${c}`);
    }

    if (before.tables.length === 0) {
      logger.warn('No public tables found.');
      return;
    }

    const list = before.tables.map(quoteIdent).join(', ');
    await client.query(
      `TRUNCATE TABLE ${list} RESTART IDENTITY CASCADE`,
    );

    const after = await countRows(client);
    logger.info(`After wipe: ${after.total} rows remaining`);
    if (after.total !== 0) {
      throw new Error(`Wipe incomplete - ${after.total} rows still present`);
    }
    logger.info('✓ Database wiped clean. Tables and schema preserved.');
  } finally {
    client.release();
    await db.closePool();
  }
}

wipeAllData().catch((error) => {
  console.error('Wipe error:', error);
  process.exit(1);
});
