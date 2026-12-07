package com.example.pg_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class PGHomeWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.pg_home_widget).apply {
                val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)

                val quoteText = widgetData.getString(
                    "quote_text",
                    "\"Success is the sum of small efforts, repeated day in and day out.\"",
                ) ?: ""
                val quoteAuthor = widgetData.getString(
                    "quote_author",
                    "- Robert Collier",
                ) ?: ""
                val latestPgTitle = widgetData.getString("latest_pg_title", null)
                val latestPgSubtitle = widgetData.getString("latest_pg_subtitle", null)

                setTextViewText(R.id.widget_quote, quoteText)
                setTextViewText(R.id.widget_author, quoteAuthor)

                if (!latestPgTitle.isNullOrBlank()) {
                    setViewVisibility(R.id.widget_latest_pg_container, View.VISIBLE)
                    setTextViewText(R.id.widget_latest_pg_title, latestPgTitle)
                    setTextViewText(
                        R.id.widget_latest_pg_subtitle,
                        latestPgSubtitle ?: "",
                    )
                } else {
                    setViewVisibility(R.id.widget_latest_pg_container, View.GONE)
                }
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
