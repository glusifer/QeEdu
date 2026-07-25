package com.qualityedify.qe_edu.widget

import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.layout.wrapContentHeight
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import com.qualityedify.qe_edu.MainActivity

// ── Deep Titanium palette (mirrors qe_theme.dart §8.1.1, plan v1.3.0) ──
// These are hard-coded constants because the widget runs in a separate
// process with no access to Flutter's theme system.
private val QeSurface        = Color(0xFF121417)    // surface
private val QeContainer      = Color(0xFF1B1E23)    // surfaceContainer
private val QePrimary        = Color(0xFF00E5FF)    // primary (Electric Cyan)
private val QeOnPrimary      = Color(0xFF00363D)    // onPrimary
private val QeOnSurface      = Color(0xFFF4F6F8)    // onSurface
private val QeOnSurfaceVar   = Color(0xFF9EA6B4)    // onSurfaceVariant
private val QeStreak         = Color(0xFFFF6D00)    // qeStreak (Flame Amber)

/** Deep-link URI for one-tap Daily Session (registered in M29). */
private const val DEEP_LINK_DAILY = "qeedu://session/daily"

/**
 * F9-12 — Glance home-screen widget.
 *
 * Displays streak flame count + due-count read from the local SQLite DB, and
 * a pill CTA that launches the qeEdu Daily Session via the `qeedu://` deep link.
 *
 * Design: Deep Titanium v2 — #121417 bg, #00E5FF accent, #FF6D00 streak,
 * radius 20dp panel / pill CTA, bold numerics (weight 700 mirrors JetBrains Mono role).
 */
class QeGlanceWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val data = QeWidgetDataHelper.readData(context)
        provideContent { QeWidgetContent(data) }
    }
}

/** BroadcastReceiver that connects the widget to the OS. */
class QeWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = QeGlanceWidget()
}

// ── Callback invoked when user taps "Start Session" ──────────────────────────
/** ActionParameters key for the deep-link URI string. */
private val uriKey = ActionParameters.Key<String>("uri")

/** Glance [ActionCallback] that fires a deep-link Intent into the app. */
class StartSessionCallback : ActionCallback {
    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters,
    ) {
        val uri = parameters[uriKey] ?: DEEP_LINK_DAILY
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uri)).apply {
            setClass(context, MainActivity::class.java)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
        context.startActivity(intent)
    }
}

// ── Composable UI ─────────────────────────────────────────────────────────────

@Composable
private fun QeWidgetContent(data: QeWidgetData) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .background(ColorProvider(QeSurface))
            .padding(12.dp),
        contentAlignment = Alignment.Center,
    ) {
        if (!data.hasData) {
            NoDataState()
        } else {
            DataState(data)
        }
    }
}

@Composable
private fun NoDataState() {
    Text(
        text = "Open qeEdu to start",
        style = TextStyle(
            color = ColorProvider(QeOnSurfaceVar),
            fontSize = 12.sp,
        ),
    )
}

@Composable
private fun DataState(data: QeWidgetData) {
    Column(
        modifier = GlanceModifier.fillMaxSize(),
        horizontalAlignment = Alignment.Horizontal.CenterHorizontally,
        verticalAlignment = Alignment.Vertical.CenterVertically,
    ) {
        // ── Metric chips row ──────────────────────────────────────────────
        Row(
            modifier = GlanceModifier.fillMaxWidth(),
            horizontalAlignment = Alignment.Horizontal.CenterHorizontally,
            verticalAlignment = Alignment.Vertical.CenterVertically,
        ) {
            StreakChip(streak = data.streakCurrent)
            Spacer(modifier = GlanceModifier.width(12.dp))
            DueChip(due = data.dueCount)
        }

        Spacer(modifier = GlanceModifier.height(8.dp))

        // ── "Start Session" pill CTA ──────────────────────────────────────
        Box(
            modifier = GlanceModifier
                .fillMaxWidth()
                .wrapContentHeight()
                .background(ColorProvider(QePrimary))
                .padding(horizontal = 12.dp, vertical = 10.dp)
                .clickable(
                    actionRunCallback<StartSessionCallback>(
                        actionParametersOf(uriKey to DEEP_LINK_DAILY),
                    ),
                ),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = "▶  Start Session",
                style = TextStyle(
                    color = ColorProvider(QeOnPrimary),
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Bold,
                ),
            )
        }
    }
}

@Composable
private fun StreakChip(streak: Int) {
    Box(
        modifier = GlanceModifier
            .background(ColorProvider(QeContainer))
            .padding(horizontal = 10.dp, vertical = 6.dp),
        contentAlignment = Alignment.Center,
    ) {
        Column(horizontalAlignment = Alignment.Horizontal.CenterHorizontally) {
            Row(verticalAlignment = Alignment.Vertical.CenterVertically) {
                Text(
                    text = "🔥",
                    style = TextStyle(fontSize = 14.sp),
                )
                Spacer(modifier = GlanceModifier.width(4.dp))
                Text(
                    text = streak.toString(),
                    style = TextStyle(
                        color = ColorProvider(QeStreak),
                        fontSize = 22.sp,
                        fontWeight = FontWeight.Bold,
                    ),
                )
            }
            Text(
                text = "streak",
                style = TextStyle(
                    color = ColorProvider(QeOnSurfaceVar),
                    fontSize = 10.sp,
                ),
            )
        }
    }
}

@Composable
private fun DueChip(due: Int) {
    Box(
        modifier = GlanceModifier
            .background(ColorProvider(QeContainer))
            .padding(horizontal = 10.dp, vertical = 6.dp),
        contentAlignment = Alignment.Center,
    ) {
        Column(horizontalAlignment = Alignment.Horizontal.CenterHorizontally) {
            Text(
                text = due.toString(),
                style = TextStyle(
                    color = ColorProvider(QePrimary),
                    fontSize = 22.sp,
                    fontWeight = FontWeight.Bold,
                ),
            )
            Text(
                text = "due",
                style = TextStyle(
                    color = ColorProvider(QeOnSurfaceVar),
                    fontSize = 10.sp,
                ),
            )
        }
    }
}
