package com.qualityedify.qe_edu.widget

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import java.io.File
import java.util.Calendar

/**
 * F9-12 — Read streak + due-count from the qeEdu SQLite database.
 *
 * The widget process has no access to the Flutter/Dart engine; it reads the
 * database file directly in read-only mode.  The path follows the convention
 * that Flutter's `path_provider` uses on Android (`getApplicationDocumentsDirectory`
 * → `<data>/data/<pkg>/app_flutter/`).
 *
 * Fail-safe: any IO/SQL error returns [QeWidgetData] with `hasData=false`
 * so the widget shows a neutral placeholder instead of crashing.
 */
object QeWidgetDataHelper {

    // Must match qeDatabaseFileName in lib/core/db/qe_database.dart.
    private const val DB_NAME = "qe_edu.sqlite"

    fun readData(context: Context): QeWidgetData {
        val dbFile = findDatabaseFile(context) ?: return QeWidgetData(0, 0, false)
        return try {
            SQLiteDatabase.openDatabase(
                dbFile.absolutePath,
                null,
                SQLiteDatabase.OPEN_READONLY or SQLiteDatabase.NO_LOCALIZED_COLLATORS,
            ).use { db ->
                val streak = readStreak(db)
                val due = readDueCount(db)
                QeWidgetData(streak, due, true)
            }
        } catch (e: Exception) {
            QeWidgetData(0, 0, false)
        }
    }

    /**
     * Returns the database file, trying canonical Flutter path_provider paths
     * in order of likelihood.
     */
    private fun findDatabaseFile(context: Context): File? {
        val candidates = listOf(
            // Standard path_provider location (Android)
            File(context.filesDir.parentFile, "app_flutter/$DB_NAME"),
            // Fallback: direct files dir
            File(context.filesDir, DB_NAME),
        )
        return candidates.firstOrNull { it.exists() }
    }

    private fun readStreak(db: SQLiteDatabase): Int {
        db.rawQuery(
            "SELECT value FROM app_meta WHERE key='streak_current' LIMIT 1",
            null,
        ).use { cursor ->
            return if (cursor.moveToFirst()) cursor.getString(0)?.toIntOrNull() ?: 0 else 0
        }
    }

    private fun readDueCount(db: SQLiteDatabase): Int {
        val endOfTodayMs = endOfTodayMs()
        // Count learning/relearning due now + review due by end-of-day
        // Mirrors the plan §13.7.1 "due today" definition.
        db.rawQuery(
            """
            SELECT COUNT(*) FROM review_states
            WHERE is_suspended = 0
              AND (
                (srs_state = 'review'     AND due_at <= $endOfTodayMs)
                OR
                (srs_state IN ('learning','relearning') AND due_at <= $endOfTodayMs)
              )
            """.trimIndent(),
            null,
        ).use { cursor ->
            return if (cursor.moveToFirst()) cursor.getInt(0) else 0
        }
    }

    private fun endOfTodayMs(): Long {
        return Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 23)
            set(Calendar.MINUTE, 59)
            set(Calendar.SECOND, 59)
            set(Calendar.MILLISECOND, 999)
        }.timeInMillis
    }
}
