package com.qualityedify.qe_edu.widget

/// Data snapshot read from the qeEdu SQLite database for the home-screen widget.
/// Immutable; constructed by [QeWidgetDataHelper].
data class QeWidgetData(
    val streakCurrent: Int,
    val dueCount: Int,
    /// True when the database file exists and was read successfully.
    val hasData: Boolean,
)
