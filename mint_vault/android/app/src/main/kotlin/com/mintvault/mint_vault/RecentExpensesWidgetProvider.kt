package com.mintvault.mint_vault

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject

class RecentExpensesWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "mintvault_widget_prefs"
        private const val KEY_PAYLOAD = "widget_payload"

        private val rowIds = intArrayOf(
            R.id.row_0, R.id.row_1, R.id.row_2, R.id.row_3, R.id.row_4
        )
        private val dotIds = intArrayOf(
            R.id.row_0_dot, R.id.row_1_dot, R.id.row_2_dot, R.id.row_3_dot, R.id.row_4_dot
        )
        private val titleIds = intArrayOf(
            R.id.row_0_title, R.id.row_1_title, R.id.row_2_title, R.id.row_3_title, R.id.row_4_title
        )
        private val metaIds = intArrayOf(
            R.id.row_0_meta, R.id.row_1_meta, R.id.row_2_meta, R.id.row_3_meta, R.id.row_4_meta
        )
        private val amountIds = intArrayOf(
            R.id.row_0_amount, R.id.row_1_amount, R.id.row_2_amount, R.id.row_3_amount, R.id.row_4_amount
        )

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, RecentExpensesWidgetProvider::class.java)
            )
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.widget_recent_expenses)

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(KEY_PAYLOAD, null)

            var headerTitle = "Recent Expenses"
            var monthlyTotal = "$0.00"
            var emptyTitle = "No expenses logged yet"
            var emptySub = "Tap + to add your first expense"
            var items = JSONArray()

            if (!raw.isNullOrEmpty()) {
                try {
                    val json = JSONObject(raw)
                    headerTitle = json.optString("recentTitle", headerTitle)
                    monthlyTotal = json.optString("monthlyTotal", monthlyTotal)
                    emptyTitle = json.optString("emptyTitle", emptyTitle)
                    emptySub = json.optString("emptySub", emptySub)
                    items = json.optJSONArray("expenses") ?: JSONArray()
                } catch (_: Exception) {
                }
            }

            views.setTextViewText(R.id.widget_header_title, headerTitle)
            views.setTextViewText(R.id.widget_header_total, monthlyTotal)
            views.setTextViewText(R.id.widget_empty_title, emptyTitle)
            views.setTextViewText(R.id.widget_empty_sub, emptySub)

            if (items.length() == 0) {
                views.setViewVisibility(R.id.widget_empty_state, View.VISIBLE)
                views.setViewVisibility(R.id.widget_rows_container, View.GONE)
            } else {
                views.setViewVisibility(R.id.widget_empty_state, View.GONE)
                views.setViewVisibility(R.id.widget_rows_container, View.VISIBLE)

                val count = minOf(items.length(), rowIds.size)
                for (i in rowIds.indices) {
                    if (i < count) {
                        val obj = items.getJSONObject(i)
                        views.setViewVisibility(rowIds[i], View.VISIBLE)
                        views.setTextViewText(titleIds[i], obj.optString("title", ""))
                        views.setTextViewText(metaIds[i], obj.optString("meta", ""))
                        views.setTextViewText(amountIds[i], obj.optString("amount", ""))
                        val colorHex = obj.optString("color", "#3EE6A8")
                        val parsedColor = try {
                            Color.parseColor(colorHex)
                        } catch (_: Exception) {
                            Color.parseColor("#3EE6A8")
                        }
                        views.setInt(dotIds[i], "setColorFilter", parsedColor)
                    } else {
                        views.setViewVisibility(rowIds[i], View.GONE)
                    }
                }
            }

            val openOverviewIntent = Intent(context, MainActivity::class.java).apply {
                action = "com.mintvault.ACTION_OVERVIEW"
                putExtra("widget_action", "overview")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val overviewPending = PendingIntent.getActivity(
                context,
                1002,
                openOverviewIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val openAddIntent = Intent(context, MainActivity::class.java).apply {
                action = "com.mintvault.ACTION_ADD_EXPENSE_LARGE"
                putExtra("widget_action", "add_expense")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val addPending = PendingIntent.getActivity(
                context,
                1003,
                openAddIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            views.setOnClickPendingIntent(R.id.widget_large_card, overviewPending)
            views.setOnClickPendingIntent(R.id.widget_header_add_btn, addPending)
            views.setOnClickPendingIntent(R.id.widget_empty_state, addPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
